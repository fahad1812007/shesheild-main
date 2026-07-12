import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── START TRIP ───
  static Future<String> startTrip({
    required String destination,
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required String routeType,
    required Map<String, dynamic> routeData,
    List<String> guardians = const [],
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final docRef = await _firestore.collection('active_trips').add({
        'userId': user.uid,
        'userName': user.displayName ?? 'User',
        'destination': destination,
        'startLat': startLat,
        'startLng': startLng,
        'endLat': endLat,
        'endLng': endLng,
        'currentLat': startLat,
        'currentLng': startLng,
        'status': 'active',
        'guardians': guardians,
        'routeType': routeType,
        'routeData': routeData,
        'startedAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      print('✅ Trip started: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Start trip error: $e');
      rethrow;
    }
  }

  // ─── UPDATE LOCATION ───
  static Future<void> updateLocation(String tripId, double lat, double lng) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'currentLat': lat,
        'currentLng': lng,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Update location error: $e');
      rethrow;
    }
  }

  // ─── END TRIP ───
  static Future<void> endTrip(String tripId) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'status': 'completed',
        'endedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Trip ended: $tripId');
    } catch (e) {
      print('❌ End trip error: $e');
      rethrow;
    }
  }

  // ─── GET USER'S ACTIVE TRIPS ───
  static Stream<List<Map<String, dynamic>>> getUserActiveTrips() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('active_trips')
        .where('userId', isEqualTo: user.uid)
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

  // ─── ADD GUARDIAN ───
  static Future<void> addGuardian(String tripId, String guardianEmail) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'guardians': FieldValue.arrayUnion([guardianEmail.trim()]),
      });
    } catch (e) {
      print('❌ Add guardian error: $e');
      rethrow;
    }
  }

  // ─── REMOVE GUARDIAN ───
  static Future<void> removeGuardian(String tripId, String guardianEmail) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'guardians': FieldValue.arrayRemove([guardianEmail.trim()]),
      });
    } catch (e) {
      print('❌ Remove guardian error: $e');
      rethrow;
    }
  }
}