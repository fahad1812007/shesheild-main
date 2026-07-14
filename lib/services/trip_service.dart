<<<<<<< HEAD
import 'dart:math';

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

<<<<<<< HEAD
  // 🆕 Generate Journey OTP
  static String generateJourneyOTP() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();

    String otp = '';

    for (int i = 0; i < 6; i++) {
      otp += chars[random.nextInt(chars.length)];
    }

    return otp;
  }

  // ─── START TRIP ───
  static Future<Map<String, String>> startTrip({
=======
  // ─── START TRIP ───
  static Future<String> startTrip({
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    required String destination,
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required String routeType,
    required Map<String, dynamic> routeData,
    List<String> guardians = const [],
<<<<<<< HEAD
    int estimatedDurationMinutes = 20, // 🆕 for Late Arrival detection
    List<Map<String, double>> plannedRoutePoints =
        const [], // 🆕 for Wrong Route detection
  }) async {
    try {
      final user = _auth.currentUser;
      final journeyOTP = generateJourneyOTP();
=======
  }) async {
    try {
      final user = _auth.currentUser;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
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
<<<<<<< HEAD
        // 🆕 Journey Sharing
'journeyOTP': journeyOTP,
'trackingEnabled': true,
        'guardians': guardians,
        'routeType': routeType,
        'routeData': routeData,
        'estimatedDurationMinutes': estimatedDurationMinutes, // 🆕
        'plannedRoutePoints': plannedRoutePoints, // 🆕
        'locationHistory': [
          // 🆕 last few points with timestamp (for stop detection)
          {
            'lat': startLat,
            'lng': startLng,
            'time': Timestamp.now(),
          }
        ],
        'timeline': [
          // 🆕 for Journey Timeline screen
          {
            'label': 'Started',
            'time': Timestamp.now(),
          }
        ],
        'offRoute': false, // 🆕 flag, dashboard/timeline isko read karega
=======
        'guardians': guardians,
        'routeType': routeType,
        'routeData': routeData,
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        'startedAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

<<<<<<< HEAD



      // 🆕 Save OTP for Guardian Tracking
await _firestore.collection('journey_otps').doc(journeyOTP).set({
  'otp': journeyOTP,
  'tripId': docRef.id,
  'userId': user.uid,
  'destination': destination,
  'active': true,
  'createdAt': FieldValue.serverTimestamp(),
});

      print('✅ Trip started: ${docRef.id}');
      return {'tripId': docRef.id, 'journeyOTP': journeyOTP};
=======
      print('✅ Trip started: ${docRef.id}');
      return docRef.id;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    } catch (e) {
      print('❌ Start trip error: $e');
      rethrow;
    }
  }

  // ─── UPDATE LOCATION ───
<<<<<<< HEAD
  static Future<void> updateLocation(
      String tripId, double lat, double lng) async {
    try {
      final tripRef = _firestore.collection('active_trips').doc(tripId);

      await tripRef.update({
        'currentLat': lat,
        'currentLng': lng,
        'lastUpdated': FieldValue.serverTimestamp(),
        // 🆕 keep rolling history — analyzer isko read karke stop/route detect karega
        'locationHistory': FieldValue.arrayUnion([
          {'lat': lat, 'lng': lng, 'time': Timestamp.now()}
        ]),
=======
  static Future<void> updateLocation(String tripId, double lat, double lng) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'currentLat': lat,
        'currentLng': lng,
        'lastUpdated': FieldValue.serverTimestamp(),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
      });
    } catch (e) {
      print('❌ Update location error: $e');
      rethrow;
    }
  }

<<<<<<< HEAD
  // 🆕 ─── ADD TIMELINE EVENT ─── (Stop detected / Route changed / etc.)
  static Future<void> addTimelineEvent(String tripId, String label) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'timeline': FieldValue.arrayUnion([
          {'label': label, 'time': Timestamp.now()}
        ]),
      });
    } catch (e) {
      print('❌ Add timeline event error: $e');
    }
  }

  // 🆕 ─── SET OFF-ROUTE FLAG ───
  static Future<void> setOffRoute(String tripId, bool value) async {
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'offRoute': value,
      });
    } catch (e) {
      print('❌ Set off-route error: $e');
    }
  }

  // 🆕 ─── SAVE SAFETY SCORE (trip end pe history me save hoga) ───
  static Future<void> saveSafetyReport(
      String tripId, Map<String, dynamic> report) async {
    try {
      final user = _auth.currentUser;
      

      if (user == null) return;

      await _firestore.collection('safety_reports').add({
        'userId': user.uid,
        'tripId': tripId,
        ...report,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Save safety report error: $e');
    }
  }

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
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
<<<<<<< HEAD
  static Future<void> removeGuardian(
      String tripId, String guardianEmail) async {
=======
  static Future<void> removeGuardian(String tripId, String guardianEmail) async {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    try {
      await _firestore.collection('active_trips').doc(tripId).update({
        'guardians': FieldValue.arrayRemove([guardianEmail.trim()]),
      });
    } catch (e) {
      print('❌ Remove guardian error: $e');
      rethrow;
    }
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
