import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── SEND NOTIFICATION ───
  static Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    String? data,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type ?? 'general',
        'data': data ?? '',
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Notification sent to $userId');
    } catch (e) {
      print('❌ Send notification error: $e');
    }
  }

  // ─── SEND NOTIFICATION TO ALL USERS ───
  static Future<void> sendNotificationToAll({
    required String title,
    required String body,
    String? type,
  }) async {
    try {
      final users = await _firestore.collection('users').get();
      for (var doc in users.docs) {
        await sendNotification(
          userId: doc.id,
          title: title,
          body: body,
          type: type,
        );
      }
    } catch (e) {
      print('❌ Send notification to all error: $e');
    }
  }

  // ─── GET USER NOTIFICATIONS ───
  static Stream<List<Map<String, dynamic>>> getUserNotifications() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // ─── MARK NOTIFICATION AS READ ───
  static Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('❌ Mark as read error: $e');
    }
  }

  // ─── MARK ALL AS READ ───
  static Future<void> markAllAsRead() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: user.uid)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      print('❌ Mark all as read error: $e');
    }
  }

  // ─── GET UNREAD COUNT ───
  static Stream<int> getUnreadCount() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(0);

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: user.uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ─── TRIGGER EMERGENCY NOTIFICATION ───
  static Future<void> triggerEmergencyNotification({
    required String userId,
    required String message,
    required double lat,
    required double lng,
  }) async {
    await sendNotification(
      userId: userId,
      title: '🚨 EMERGENCY ALERT',
      body: message,
      type: 'emergency',
      data: 'lat=$lat,lng=$lng',
    );
  }

  // ─── TRIP START NOTIFICATION ───
  static Future<void> tripStartedNotification({
    required String userId,
    required String destination,
    required String eta,
  }) async {
    await sendNotification(
      userId: userId,
      title: '🟢 Trip Started',
      body: 'Your trip to $destination has started. ETA: $eta',
      type: 'trip',
    );
  }

  // ─── TRIP COMPLETED NOTIFICATION ───
  static Future<void> tripCompletedNotification({
    required String userId,
    required String destination,
  }) async {
    await sendNotification(
      userId: userId,
      title: '✅ Trip Completed',
      body: 'You have arrived at $destination safely!',
      type: 'trip',
    );
  }

  // ─── SAFETY ALERT NOTIFICATION ───
  static Future<void> safetyAlertNotification({
    required String userId,
    required String message,
  }) async {
    await sendNotification(
      userId: userId,
      title: '⚠️ Safety Alert',
      body: message,
      type: 'safety',
    );
  }
}