import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class FCMService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: onNotificationTap,
      );
      
      print('✅ Local notifications initialized');
    } catch (e) {
      print('❌ Notification initialization error: $e');
    }
  }

  static void _showLocalNotification(String title, String body) {
    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'she_shield_channel',
        'She Shield Notifications',
        channelDescription: 'Notifications from She Shield',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFFFF4A73),
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

     late FlutterLocalNotificationsPlugin localNotifications;(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );
    } catch (e) {
      print('❌ Local notification error: $e');
    }
  }

  static void onNotificationTap(NotificationResponse response) {
    print('📩 Notification tapped: ${response.payload}');
  }

  static Future<void> sendEmergencyPush({
    required String title,
    required String body,
    String? deviceToken,
  }) async {
    // Just show local notification
    _showLocalNotification(title, body);
    print('📤 Emergency push: $title - $body');
  }
}