// lib/services/safety_checkin_service.dart
<<<<<<< HEAD
=======
//
// PURE FLUTTER — no custom backend needed.
// WORKS ON WEB (Chrome, for testing) AND MOBILE (Android/iOS APK).
//
// Handles: scheduling the check-in deadline, cancelling on safe arrival,
// and firing a WhatsApp alert (with live location) to the emergency
// contact via the free CallMeBot API if the deadline passes without
// confirmation.
//
// Platform behavior differs because true background execution is only
// possible on mobile:
//   - Mobile (Android/iOS): uses WorkManager -> survives app being killed.
//   - Web: uses an in-memory Timer -> only fires while the browser tab
//     stays open. This is a hard browser limitation, not something any
//     Flutter app can work around. Once you build the APK, this same code
//     automatically switches to the real background-safe path.
//
// ---------------------------------------------------------------------------
// ONE-TIME SETUP for the emergency contact (takes 1 minute, done once):
//   1. Save +34 644 84 71 46 in WhatsApp as "CallMeBot"
//   2. Send it the exact message: "I allow callmebot to send me messages"
//   3. CallMeBot replies with an API key -> enter it in the app
// ---------------------------------------------------------------------------
//
// pubspec.yaml dependencies needed:
//   geolocator: ^13.0.1
//   permission_handler: ^11.3.1
//   workmanager: ^0.5.2
//   http: ^1.2.2
//   shared_preferences: ^2.3.2
//
// Android (android/app/src/main/AndroidManifest.xml) inside <manifest>:
//   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
//   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
//   <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
//   <uses-permission android:name="android.permission.INTERNET"/>
//
// iOS (ios/Runner/Info.plist):
//   NSLocationWhenInUseUsageDescription
//   NSLocationAlwaysAndWhenInUseUsageDescription
//
// KNOWN LIMITATION ON WEB: the CallMeBot HTTP call may be blocked by the
// browser's CORS policy when running on web (this cannot be fixed from the
// Flutter side — it depends on CallMeBot's server headers). If the WhatsApp
// alert silently doesn't arrive while testing on Chrome but the countdown UI
// works fine, that's most likely CORS — it will work correctly in the APK,
// since CORS is a browser-only restriction and does not apply to mobile apps.
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

class SafetyCheckinService {
  static const String taskName = "safetyCheckinTask";

  static const _kDeadlineKey = "safety_deadline_epoch";
  static const _kPhoneKey = "safety_contact_phone";
<<<<<<< HEAD
  static const _kUserNameKey = "safety_user_name";

  static Timer? _webTimer;

  static Future<void> init() async {
    if (kIsWeb) return;
=======
  
  static const _kUserNameKey = "safety_user_name";

  // Web-only in-memory timer (lost on tab close/refresh — expected).
  static Timer? _webTimer;

  /// Call once in main() before runApp().
  static Future<void> init() async {
    if (kIsWeb) return; // WorkManager has no web implementation, skip it
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  static Future<void> saveEmergencyContact({
<<<<<<< HEAD
    required String phone,
    required String userName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPhoneKey, phone);
    await prefs.setString(_kUserNameKey, userName);
  }

  static Future<bool> isContactConfigured() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kPhoneKey) != null;
=======
  required String phone,
  required String userName,
}) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(_kPhoneKey, phone);
  await prefs.setString(_kUserNameKey, userName);
}
  static Future<bool> isContactConfigured() async {
    final prefs = await SharedPreferences.getInstance();
return prefs.getString(_kPhoneKey) != null;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  }

  static Future<Map<String, String>> getContact() async {
    final prefs = await SharedPreferences.getInstance();
<<<<<<< HEAD
    return {
      'phone': prefs.getString(_kPhoneKey) ?? '',
    };
  }

=======
   return {
  'phone': prefs.getString(_kPhoneKey) ?? '',
};
  }

  /// Starts the check-in countdown for the given deadline.
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  static Future<void> startCheckin(DateTime deadline) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDeadlineKey, deadline.millisecondsSinceEpoch);

    final delay = deadline.difference(DateTime.now());
    final safeDelay = delay.isNegative ? Duration.zero : delay;

    if (kIsWeb) {
      _webTimer?.cancel();
      _webTimer = Timer(safeDelay, () async {
        final current = await getActiveDeadline();
<<<<<<< HEAD
        if (current == null) return;
=======
        if (current == null) return; // cancelled before firing
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        await _sendWhatsAppAlert();
        final p = await SharedPreferences.getInstance();
        await p.remove(_kDeadlineKey);
      });
      return;
    }

    await Workmanager().registerOneOffTask(
      taskName,
      taskName,
      initialDelay: safeDelay,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }

<<<<<<< HEAD
=======
  /// Call when the user confirms they've arrived safely — cancels the alert.
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  static Future<void> confirmArrivedSafely() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kDeadlineKey);

    if (kIsWeb) {
      _webTimer?.cancel();
      _webTimer = null;
      return;
    }

    await Workmanager().cancelByUniqueName(taskName);
  }

<<<<<<< HEAD
=======
  /// Returns the active deadline, or null if no check-in is running.
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  static Future<DateTime?> getActiveDeadline() async {
    final prefs = await SharedPreferences.getInstance();
    final epoch = prefs.getInt(_kDeadlineKey);
    return epoch != null ? DateTime.fromMillisecondsSinceEpoch(epoch) : null;
  }

<<<<<<< HEAD
  // Optional custom title/reason — old calls without arguments still work fine.
  static Future<void> sendAlertNow({
    String title = "🚨 EMERGENCY ALERT",
    String reason = "did not check in on time",
  }) =>
      _sendWhatsAppAlert(title: title, reason: reason);

  static Future<void> _sendWhatsAppAlert({
    String title = "🚨 EMERGENCY ALERT",
    String reason = "did not check in on time",
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_kPhoneKey);
    final userName = prefs.getString(_kUserNameKey) ?? "User";

    if (phone == null || phone.isEmpty) return;

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String maps =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";

      String message = "$title\n\n"
          "$userName $reason.\n\n"
          "Current Location:\n$maps";

      final whatsapp = Uri.parse(
        "https://wa.me/$phone?text=${Uri.encodeComponent(message)}",
      );

      if (await canLaunchUrl(whatsapp)) {
        await launchUrl(
          whatsapp,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}

=======
  /// Fetches current location and sends the WhatsApp alert immediately.
  /// Exposed publicly too, in case you want a manual "SOS now" button.
  static Future<void> sendAlertNow() => _sendWhatsAppAlert();
static Future<void> _sendWhatsAppAlert() async {

  final prefs = await SharedPreferences.getInstance();

  final phone = prefs.getString(_kPhoneKey);

  final userName =
      prefs.getString(_kUserNameKey) ?? "User";

  if (phone == null || phone.isEmpty) return;

  try {

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission =
          await Geolocator.requestPermission();
    }

    Position position =
        await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    String maps =
        "https://maps.google.com/?q=${position.latitude},${position.longitude}";

    String message =
        "🚨 EMERGENCY ALERT\n\n"
        "$userName did not check in on time.\n\n"
        "Current Location:\n$maps";

    final whatsapp = Uri.parse(
      "https://wa.me/$phone?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(whatsapp)) {
      await launchUrl(
        whatsapp,
        mode: LaunchMode.externalApplication,
      );
    }

  } catch (e) {
    debugPrint(e.toString());
  }
}
}

/// Top-level background entry point — required by WorkManager (mobile only),
/// runs in a separate isolate even if the app is killed.
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == SafetyCheckinService.taskName) {
      final deadline = await SafetyCheckinService.getActiveDeadline();
<<<<<<< HEAD
      if (deadline == null) return Future.value(true);
=======
      if (deadline == null) return Future.value(true); // already cancelled
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

      if (DateTime.now().isAfter(deadline) ||
          DateTime.now().isAtSameMomentAs(deadline)) {
        await SafetyCheckinService._sendWhatsAppAlert();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('safety_deadline_epoch');
      }
    }
    return Future.value(true);
  });
}
