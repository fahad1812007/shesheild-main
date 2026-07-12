import 'package:shake/shake.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:url_launcher/url_launcher.dart';

class ShakeEmergencyService {
  // ---- SETTINGS: apni zaroorat ke hisaab se badlein ----
  final String emergencyNumber =
      "+923001234567"; // <-- apna emergency number yahan dalein
  final double shakeThresholdGravity = 2.7; // kam value = zyada sensitive shake

  ShakeDetector? _detector;
  DateTime _lastTrigger = DateTime.now().subtract(const Duration(minutes: 1));
  final Duration cooldown = const Duration(
    seconds: 5,
  ); // baar baar trigger na ho isliye

  // Shake sunna shuru karo
  void startListening() {
    _detector = ShakeDetector.autoStart(
      shakeThresholdGravity: shakeThresholdGravity,
      onPhoneShake: (ShakeEvent event) {
        final now = DateTime.now();
        if (now.difference(_lastTrigger) > cooldown) {
          _lastTrigger = now;
          _onShakeDetected();
        }
      },
    );
  }

  void stopListening() {
    _detector?.stopListening();
  }

  // ✅ Testing ke liye: isko kisi bhi button ke onPressed mein call karein
  // taake bina asli shake ke poora flow (location + SMS + call) test ho sake
  Future<void> testTrigger() async {
    await _onShakeDetected();
  }

  // Jab shake detect ho jaye
  Future<void> _onShakeDetected() async {
    print("⚠️ Shake detected! Emergency alert trigger ho raha hai...");

    // 1. Permissions maango
    await _requestPermissions();

    // 2. Current location lo
    final Position? position = await _getCurrentLocation();

    // 3. SMS bhejo location ke sath
    await _sendEmergencySms(position);

    // 4. Call lagao (ya dialer open karo)
    await _triggerEmergencyCall();
  }

  Future<void> _requestPermissions() async {
    await [Permission.location, Permission.sms, Permission.phone].request();
  }

  Future<Position?> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print("Location error: $e");
      return null;
    }
  }

  Future<void> _sendEmergencySms(Position? position) async {
    String message = "🚨 EMERGENCY ALERT 🚨\nMujhe madad chahiye!";

    if (position != null) {
      final mapsLink =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";
      message += "\nMeri location: $mapsLink";
    } else {
      message += "\n(Location fetch nahi ho saki)";
    }

    try {
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: emergencyNumber,
        queryParameters: {'body': message},
      );

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
        print("✅ SMS app khul gaya, message ready hai");
      }
    } catch (e) {
      print("SMS error: $e");
    }
  }

  Future<void> _triggerEmergencyCall() async {
    try {
      // Android: seedha call lagane ki koshish (CALL_PHONE permission chahiye)
      bool? res = await FlutterPhoneDirectCaller.callNumber(emergencyNumber);
      if (res == true) {
        print("✅ Call auto-lag gayi");
        return;
      }
    } catch (e) {
      print("Direct call failed, fallback pe ja rahe hain: $e");
    }

    // Fallback: iOS ya jab direct call fail ho -> dialer open karo
    final Uri callUri = Uri(scheme: 'tel', path: emergencyNumber);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    }
  }
}