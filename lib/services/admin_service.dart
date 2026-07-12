import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';  

class AdminService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ============================================================
  // 🔐 ADMIN AUTH METHODS
  // ============================================================

  // ✅ 1. Verify admin login
  static Future<bool> verifyAdminLogin(String email, String password) async {
    try {
      print('🔍 Checking admin: $email');
      
      final doc = await _firestore.collection('admins').doc(email).get();
      
      if (!doc.exists) {
        print('❌ Admin not found: $email');
        return false;
      }
      
      final data = doc.data();
      if (data == null) {
        print('❌ Data is null for: $email');
        return false;
      }
      
      final savedPassword = data['password'] ?? '';
      final isAdmin = data['isAdmin'] ?? false;
      
      print('📝 Saved password: $savedPassword');
      print('📝 Entered password: $password');
      print('📝 isAdmin: $isAdmin');
      
      final isValid = isAdmin && savedPassword == password;
      print('✅ Is valid admin: $isValid');
      
      return isValid;
    } catch (e) {
      print('❌ Error verifying admin: $e');
      return false;
    }
  }

  // ✅ 2. Check if email is admin (dono collections check karega)
  static Future<bool> isAdmin(String email) async {
    try {
      // Pehle admins collection check karein
      final doc = await _firestore.collection('admins').doc(email).get();
      if (doc.exists) {
        final data = doc.data();
        if (data?['isAdmin'] == true) {
          print('✅ Admin found in admins collection');
          return true;
        }
      }
      
      // Users collection mein role check karein
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        final role = data['role'] ?? '';
        if (role == 'admin') {
          print('✅ Admin found in users collection');
          return true;
        }
      }
      
      print('❌ User is not admin');
      return false;
    } catch (e) {
      print('❌ Error checking admin: $e');
      return false;
    }
  }

  // ✅ 3. Check if current user is admin
  static Future<bool> isCurrentUserAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) {
        print('❌ No user logged in');
        return false;
      }
      
      return await isAdmin(user.email!);
    } catch (e) {
      print('❌ Error checking current user admin: $e');
      return false;
    }
  }

  // ✅ 4. Set admin manually
  static Future<void> setAdminByEmail(String email, String password) async {
    try {
      await _firestore.collection('admins').doc(email).set({
        'email': email,
        'password': password,
        'isAdmin': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      print('✅ Admin set: $email');
    } catch (e) {
      print('❌ Error setting admin: $e');
      throw Exception('Failed to set admin: $e');
    }
  }

  // ============================================================
  // 📊 DASHBOARD STATS
  // ============================================================

  // ✅ 5. Get dashboard stats
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final totalUsers = usersSnapshot.docs.length;
      
      final reportsSnapshot = await _firestore.collection('reports').get();
      final totalReports = reportsSnapshot.docs.length;
      
      final emergencySnapshot = await _firestore.collection('emergency_events').get();
      final totalEmergency = emergencySnapshot.docs.length;
      
      final verifiedReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'verified')
          .length;
      
      final unverifiedReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] != 'verified')
          .length;
      
      final tripsSnapshot = await _firestore.collection('trips')
          .where('status', isEqualTo: 'active')
          .get();
      final activeTrips = tripsSnapshot.docs.length;
      
      // Issues count
      final issuesSnapshot = await _firestore.collection('issues').get();
      final totalIssues = issuesSnapshot.docs.length;
      
      // Files count
      final filesSnapshot = await _firestore.collection('files').get();
      final totalFiles = filesSnapshot.docs.length;
      
      // Threats count
      final threatsSnapshot = await _firestore.collection('threats').get();
      final totalThreats = threatsSnapshot.docs.length;
      
      return {
        'totalUsers': totalUsers,
        'totalReports': totalReports,
        'totalEmergencyEvents': totalEmergency,
        'verifiedReports': verifiedReports,
        'unverifiedReports': unverifiedReports,
        'activeTrips': activeTrips,
        'totalIssues': totalIssues,
        'totalFiles': totalFiles,
        'totalThreats': totalThreats,
      };
    } catch (e) {
      print('❌ Error getting stats: $e');
      return {
        'totalUsers': 0,
        'totalReports': 0,
        'totalEmergencyEvents': 0,
        'verifiedReports': 0,
        'unverifiedReports': 0,
        'activeTrips': 0,
        'totalIssues': 0,
        'totalFiles': 0,
        'totalThreats': 0,
      };
    }
  }

  // ============================================================
  // 📋 REPORTS METHODS
  // ============================================================

  // ✅ 6. Get all reports
  static Stream<List<Map<String, dynamic>>> getReports() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 7. Get verified reports
  static Stream<List<Map<String, dynamic>>> getVerifiedReports() {
    return _firestore
        .collection('reports')
        .where('status', isEqualTo: 'verified')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 8. Get unverified reports
  static Stream<List<Map<String, dynamic>>> getUnverifiedReports() {
    return _firestore
        .collection('reports')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 9. Verify a report
  static Future<void> verifyReport(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'status': 'verified',
        'verifiedAt': FieldValue.serverTimestamp(),
        'verifiedBy': _auth.currentUser?.email ?? 'admin',
      });
      print('✅ Report verified: $reportId');
    } catch (e) {
      print('❌ Error verifying report: $e');
      throw Exception('Failed to verify report: $e');
    }
  }

  // ✅ 10. Delete a report
  static Future<void> deleteReport(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).delete();
      print('✅ Report deleted: $reportId');
    } catch (e) {
      print('❌ Error deleting report: $e');
      throw Exception('Failed to delete report: $e');
    }
  }

  // ✅ 11. Get report types distribution
  static Future<Map<String, int>> getReportTypes() async {
    try {
      final snapshot = await _firestore.collection('reports').get();
      final types = <String, int>{};
      
      for (var doc in snapshot.docs) {
        final type = doc.data()['type'] ?? 'Other';
        types[type] = (types[type] ?? 0) + 1;
      }
      
      return types;
    } catch (e) {
      print('❌ Error getting report types: $e');
      return {};
    }
  }

  // ✅ 12. Get monthly reports
  static Future<List<Map<String, dynamic>>> getMonthlyReports() async {
    try {
      final snapshot = await _firestore.collection('reports').get();
      final months = <String, int>{};
      final now = DateTime.now();

      for (int i = 0; i < 6; i++) {
        final date = DateTime(now.year, now.month - i, 1);
        final key = DateFormat('MMM yyyy').format(date);
        months[key] = 0;
      }

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] as Timestamp?;
        if (createdAt != null) {
          final date = createdAt.toDate();
          final key = DateFormat('MMM yyyy').format(date);
          if (months.containsKey(key)) {
            months[key] = (months[key] ?? 0) + 1;
          }
        }
      }

      var result = months.entries.map((e) => {
        'month': e.key,
        'count': e.value,
      }).toList();
      result = result.reversed.toList();
      return result;
    } catch (e) {
      print('❌ Error getting monthly reports: $e');
      return [];
    }
  }

  // ============================================================
  // 👥 USERS METHODS
  // ============================================================

  // ✅ 13. Get all users
  static Stream<List<Map<String, dynamic>>> getUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 14. Get recent users (limit 5)
  static Future<List<Map<String, dynamic>>> getRecentUsers() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent users: $e');
      return [];
    }
  }

  // ✅ 15. Delete user
  static Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      print('✅ User deleted: $userId');
    } catch (e) {
      print('❌ Error deleting user: $e');
      throw Exception('Failed to delete user: $e');
    }
  }

  // ✅ 16. Block/Unblock user
  static Future<void> toggleUserBlock(String userId, bool isBlocked) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isBlocked': isBlocked,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ User ${isBlocked ? 'blocked' : 'unblocked'}: $userId');
    } catch (e) {
      print('❌ Error toggling user block: $e');
      throw Exception('Failed to toggle user block: $e');
    }
  }

  // ✅ 17. Get user by email
  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        data['id'] = querySnapshot.docs.first.id;
        return data;
      }
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  // ============================================================
  // 🚨 EMERGENCY METHODS
  // ============================================================

  // ✅ 18. Get emergency events
  static Stream<List<Map<String, dynamic>>> getEmergencyEvents() {
    return _firestore
        .collection('emergency_events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 19. Get recent emergencies (limit 5)
  static Future<List<Map<String, dynamic>>> getRecentEmergencies() async {
    try {
      final snapshot = await _firestore
          .collection('emergency_events')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent emergencies: $e');
      return [];
    }
  }

  // ✅ 20. Resolve emergency
  static Future<void> resolveEmergency(String eventId) async {
    try {
      await _firestore.collection('emergency_events').doc(eventId).update({
        'status': 'resolved',
        'resolvedAt': FieldValue.serverTimestamp(),
        'resolvedBy': _auth.currentUser?.email ?? 'admin',
      });
      print('✅ Emergency resolved: $eventId');
    } catch (e) {
      print('❌ Error resolving emergency: $e');
      throw Exception('Failed to resolve emergency: $e');
    }
  }

  // ✅ 21. Delete emergency
  static Future<void> deleteEmergency(String eventId) async {
    try {
      await _firestore.collection('emergency_events').doc(eventId).delete();
      print('✅ Emergency deleted: $eventId');
    } catch (e) {
      print('❌ Error deleting emergency: $e');
      throw Exception('Failed to delete emergency: $e');
    }
  }

  // ============================================================
  // 🚗 TRIPS METHODS
  // ============================================================

  // ✅ 22. Get active trips
  static Stream<List<Map<String, dynamic>>> getActiveTrips() {
    return _firestore
        .collection('trips')
        .where('status', isEqualTo: 'active')
        .orderBy('startedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 23. Get recent reports (limit 5)
  static Future<List<Map<String, dynamic>>> getRecentReports() async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent reports: $e');
      return [];
    }
  }

  // ✅ 24. End trip
  static Future<void> endTrip(String tripId) async {
    try {
      await _firestore.collection('trips').doc(tripId).update({
        'status': 'completed',
        'endedAt': FieldValue.serverTimestamp(),
        'endedBy': _auth.currentUser?.email ?? 'admin',
      });
      print('✅ Trip ended: $tripId');
    } catch (e) {
      print('❌ Error ending trip: $e');
      throw Exception('Failed to end trip: $e');
    }
  }

  // ============================================================
  // 📁 FILES METHODS (NEW)
  // ============================================================

  // ✅ 25. Get all files
  static Stream<List<Map<String, dynamic>>> getFiles() {
    return _firestore
        .collection('files')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 26. Delete file
  static Future<void> deleteFile(String fileId) async {
    try {
      await _firestore.collection('files').doc(fileId).delete();
      print('✅ File deleted: $fileId');
    } catch (e) {
      print('❌ Error deleting file: $e');
      throw Exception('Failed to delete file: $e');
    }
  }

  // ============================================================
  // ⚠️ ISSUES METHODS (NEW)
  // ============================================================

  // ✅ 27. Get all issues
  static Stream<List<Map<String, dynamic>>> getIssues() {
    return _firestore
        .collection('issues')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 28. Resolve issue
  static Future<void> resolveIssue(String issueId) async {
    try {
      await _firestore.collection('issues').doc(issueId).update({
        'status': 'resolved',
        'resolvedAt': FieldValue.serverTimestamp(),
        'resolvedBy': _auth.currentUser?.email ?? 'admin',
      });
      print('✅ Issue resolved: $issueId');
    } catch (e) {
      print('❌ Error resolving issue: $e');
      throw Exception('Failed to resolve issue: $e');
    }
  }

  // ✅ 29. Delete issue
  static Future<void> deleteIssue(String issueId) async {
    try {
      await _firestore.collection('issues').doc(issueId).delete();
      print('✅ Issue deleted: $issueId');
    } catch (e) {
      print('❌ Error deleting issue: $e');
      throw Exception('Failed to delete issue: $e');
    }
  }

  // ============================================================
  // ⚠️ THREATS METHODS (NEW)
  // ============================================================

  // ✅ 30. Get all threats
  static Stream<List<Map<String, dynamic>>> getThreats() {
    return _firestore
        .collection('threats')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  // ✅ 31. Delete threat
  static Future<void> deleteThreat(String threatId) async {
    try {
      await _firestore.collection('threats').doc(threatId).delete();
      print('✅ Threat deleted: $threatId');
    } catch (e) {
      print('❌ Error deleting threat: $e');
      throw Exception('Failed to delete threat: $e');
    }
  }

  // ============================================================
  // 📊 SETTINGS METHODS (NEW)
  // ============================================================

  // ✅ 32. Get app settings
  static Future<Map<String, dynamic>> getSettings() async {
    try {
      final doc = await _firestore.collection('settings').doc('app_settings').get();
      if (doc.exists) {
        return doc.data() ?? {};
      }
      return {};
    } catch (e) {
      print('❌ Error getting settings: $e');
      return {};
    }
  }

  // ✅ 33. Update settings
  static Future<void> updateSettings(Map<String, dynamic> settings) async {
    try {
      await _firestore.collection('settings').doc('app_settings').set(
        settings,
        SetOptions(merge: true),
      );
      print('✅ Settings updated');
    } catch (e) {
      print('❌ Error updating settings: $e');
      throw Exception('Failed to update settings: $e');
    }
  }

  static Future<Object?> getAllAdmins() async {
    return null;
  }
}