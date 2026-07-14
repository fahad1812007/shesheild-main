import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

// ============================================================
// 📊 USER MODEL
// ============================================================

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final String bloodGroup;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String emergencyNote;
  final String avatar;
  final File? profileImageFile;
  final String? profileImageUrl;
  final List<EmergencyContact> emergencyContacts;
  final bool isLoggedIn;
  final String role;
  final bool isBlocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    this.id = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.status = 'Active',
    this.bloodGroup = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.address = '',
    this.emergencyNote = '',
    this.avatar = '👩',
    this.profileImageFile,
    this.profileImageUrl,
    this.emergencyContacts = const [],
    this.isLoggedIn = false,
    this.role = 'user',
    this.isBlocked = false,
    this.createdAt,
    this.updatedAt,
  });

  // ✅ Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'status': status,
      'bloodGroup': bloodGroup,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'address': address,
      'emergencyNote': emergencyNote,
      'avatar': avatar,
      'profileImageUrl': profileImageUrl ?? '',
      'emergencyContacts': emergencyContacts.map((c) => c.toMap()).toList(),
      'isLoggedIn': isLoggedIn,
      'role': role,
      'isBlocked': isBlocked,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // ✅ Create from Firestore
  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    final contacts = (data['emergencyContacts'] as List? ?? [])
        .map((c) => EmergencyContact.fromMap(c))
        .toList();

    return UserProfile(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      status: data['status'] ?? 'Active',
      bloodGroup: data['bloodGroup'] ?? '',
      dateOfBirth: data['dateOfBirth'] ?? '',
      gender: data['gender'] ?? '',
      address: data['address'] ?? '',
      emergencyNote: data['emergencyNote'] ?? '',
      avatar: data['avatar'] ?? '👩',
      profileImageUrl: data['profileImageUrl'] ?? '',
      emergencyContacts: contacts,
      isLoggedIn: data['isLoggedIn'] ?? false,
      role: data['role'] ?? 'user',
      isBlocked: data['isBlocked'] ?? false,
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  // ✅ Copy with changes
  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? status,
    String? bloodGroup,
    String? dateOfBirth,
    String? gender,
    String? address,
    String? emergencyNote,
    String? avatar,
    File? profileImageFile,
    String? profileImageUrl,
    List<EmergencyContact>? emergencyContacts,
    bool? isLoggedIn,
    String? role,
    bool? isBlocked,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      emergencyNote: emergencyNote ?? this.emergencyNote,
      avatar: avatar ?? this.avatar,
      profileImageFile: profileImageFile ?? this.profileImageFile,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      role: role ?? this.role,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// ============================================================
// 📞 EMERGENCY CONTACT MODEL
// ============================================================

class EmergencyContact {
  final String name;
  final String phone;
  final String relation;

  EmergencyContact({
    required this.name,
    required this.phone,
    required this.relation,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'relation': relation,
    };
  }

  factory EmergencyContact.fromMap(Map<String, dynamic> data) {
    return EmergencyContact(
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      relation: data['relation'] ?? '',
    );
  }
}

// ============================================================
// 🔄 USER SERVICE
// ============================================================

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ✅ Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // ✅ Get current user email
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  // ✅ Save user profile to Firestore
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final userData = profile.toMap();
      
      // Add createdAt if new user
      final docRef = _firestore.collection('users').doc(userId);
      final doc = await docRef.get();
      if (!doc.exists) {
        userData['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(userData, SetOptions(merge: true));
      
      print('✅ User profile saved for: ${profile.email}');
    } catch (e) {
      print('❌ Error saving user profile: $e');
      throw Exception('Failed to save profile: $e');
    }
  }

  // ✅ Load user profile from Firestore
  Future<UserProfile> loadUserProfile() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final doc = await _firestore.collection('users').doc(userId).get();
      
      if (doc.exists) {
        return UserProfile.fromMap(doc.id, doc.data()!);
      } else {
        // Return default profile if not exists
        return UserProfile(
          id: userId,
          email: getCurrentUserEmail() ?? '',
        );
      }
    } catch (e) {
      print('❌ Error loading user profile: $e');
      return UserProfile();
    }
  }

  // ✅ Set user as logged in
  UserProfile setLoggedIn(UserProfile profile, String name, String email, String phone) {
    return profile.copyWith(
      name: name.isNotEmpty ? name : profile.name,
      email: email.isNotEmpty ? email : profile.email,
      phone: phone.isNotEmpty ? phone : profile.phone,
      isLoggedIn: true,
    );
  }

  // ✅ Get emergency info for sharing
  Map<String, dynamic> getEmergencyInfo(UserProfile profile) {
    return {
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'gender': profile.gender,
      'dateOfBirth': profile.dateOfBirth,
      'bloodGroup': profile.bloodGroup,
      'address': profile.address,
      'emergencyNote': profile.emergencyNote,
      'emergencyContacts': profile.emergencyContacts.map((c) => 
        '${c.name} (${c.relation}): ${c.phone}'
      ).toList(),
      'lastUpdated': DateTime.now().toString(),
    };
  }

  // ✅ Update user role (for admin)
  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ User role updated: $userId -> $role');
    } catch (e) {
      print('❌ Error updating user role: $e');
      throw Exception('Failed to update role: $e');
    }
  }

  // ✅ Block/Unblock user
  Future<void> toggleBlockUser(String userId, bool isBlocked) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isBlocked': isBlocked,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ User ${isBlocked ? 'blocked' : 'unblocked'}: $userId');
    } catch (e) {
      print('❌ Error toggling user block: $e');
      throw Exception('Failed to toggle block: $e');
    }
  }

  // ✅ Get user by ID
  Future<UserProfile?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserProfile.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  // ✅ Get user by email
  Future<UserProfile?> getUserByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return UserProfile.fromMap(doc.id, doc.data());
      }
      return null;
    } catch (e) {
      print('❌ Error getting user by email: $e');
      return null;
    }
  }

  // ✅ Get all users (for admin)
  Stream<List<UserProfile>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return UserProfile.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // ✅ Get recent users (limit)
  Future<List<UserProfile>> getRecentUsers({int limit = 5}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return UserProfile.fromMap(doc.id, doc.data());
      }).toList();
    } catch (e) {
      print('❌ Error getting recent users: $e');
      return [];
    }
  }

  // ✅ Delete user account (admin only)
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      print('✅ User deleted: $userId');
    } catch (e) {
      print('❌ Error deleting user: $e');
      throw Exception('Failed to delete user: $e');
    }
  }
}

// ============================================================
// 📦 RIVERPOD PROVIDERS
// ============================================================

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

final userProfileProvider = StateProvider<UserProfile>((ref) {
  return UserProfile();
});

final userListProvider = StreamProvider<List<UserProfile>>((ref) {
  final userService = ref.read(userServiceProvider);
  return userService.getAllUsers();
});