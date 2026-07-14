// lib/services/safety_checkin_service.dart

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
  static const _kUserNameKey = "safety_user_name";

  static Timer? _webTimer;

  static Future<void> init() async {
    if (kIsWeb) return;
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  static Future<void> saveEmergencyContact({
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
  }

  static Future<Map<String, String>> getContact() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'phone': prefs.getString(_kPhoneKey) ?? '',
    };
  }

  static Future<void> startCheckin(DateTime deadline) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDeadlineKey, deadline.millisecondsSinceEpoch);

    final delay = deadline.difference(DateTime.now());
    final safeDelay = delay.isNegative ? Duration.zero : delay;

    if (kIsWeb) {
      _webTimer?.cancel();
      _webTimer = Timer(safeDelay, () async {
        final current = await getActiveDeadline();
        if (current == null) return;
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

  static Future<DateTime?> getActiveDeadline() async {
    final prefs = await SharedPreferences.getInstance();
    final epoch = prefs.getInt(_kDeadlineKey);
    return epoch != null ? DateTime.fromMillisecondsSinceEpoch(epoch) : null;
  }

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

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == SafetyCheckinService.taskName) {
      final deadline = await SafetyCheckinService.getActiveDeadline();
      if (deadline == null) return Future.value(true);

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
