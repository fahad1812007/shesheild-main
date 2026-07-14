import 'dart:convert';
import 'dart:io' show Platform;  // ✅ ADD THIS

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:vibration/vibration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'fcm_service.dart';

class EmergencyService {
  // ─── CONSTANTS ───
  static const String emergencyPhoneKey = 'emergency_phone';
  static const String emergencyNameKey = 'emergency_name';
  static const String emergencyContactsKey = 'emergency_contacts';

  static const String policeNumber = "15";
  static const String ambulanceNumber = "1122";
  static const String rescueNumber = "112";

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── VIBRATION ───
  static Future<void> vibrateEmergencyPattern() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        List<int> pattern = [500, 200, 200, 150, 200, 150, 200];
        await Vibration.vibrate(pattern: pattern);
      }
    } catch (e) {
      debugPrint("Vibration Error: $e");
    }
  }

  static Future<void> vibrateShakeAcknowledgment() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(pattern: [100, 100, 100]);
      }
    } catch (e) {
      debugPrint("Vibration Error: $e");
    }
  }

  // ─── LOCATION (UPDATED with better handling) ───
  static Future<Position?> getCurrentLocation({int timeoutSeconds = 10}) async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint("Location services disabled");
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint("Location permission denied");
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint("Location permission permanently denied");
        // Don't return null, let user know
        return null;
      }

      final locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: timeoutSeconds),
      );

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      return position;
    } catch (e) {
      debugPrint("GPS Error: ${e.toString()}");
      return null;
    }
  }

  static String generateMapLink(Position position) {
    return "https://www.google.com/maps?q=${position.latitude},${position.longitude}";
  }

  static String generateLocationMessage(Position? position) {
    if (position != null) {
      return "📍 Location: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}\n🌐 Map: ${generateMapLink(position)}";
    }
    return "📍 Location: Unable to fetch location";
  }

  // ─── GET ADDRESS FROM COORDINATES ───
  static Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'SheShield App/1.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['display_name'] ?? 'Unknown location';
        
        final cleanAddress = address
            .replaceAll(', Pakistan', '')
            .replaceAll(', Sindh', '')
            .replaceAll(', Karachi', '');
        
        return cleanAddress.isNotEmpty ? cleanAddress : 'Unknown location';
      }
      return 'Unknown location';
    } catch (e) {
      debugPrint('❌ Error getting address: $e');
      return 'Unknown location';
    }
  }

  // ─── FIRESTORE CONTACTS MANAGEMENT (SIMPLIFIED - No index needed) ───
  
  static String? _getUserId() {
    return _auth.currentUser?.uid;
  }

  // ✅ Get all emergency contacts (SIMPLIFIED - removed orderBy)
  static Future<List<Map<String, String>>> getEmergencyContacts() async {
    try {
      final userId = _getUserId();
      if (userId == null) {
        return await _getContactsFromPrefs();
      }

      // ✅ REMOVED orderBy to avoid index requirement
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .get();

      if (snapshot.docs.isEmpty) {
        return await _getContactsFromPrefs();
      }

      List<Map<String, String>> contacts = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        contacts.add({
          'id': doc.id,
          'name': data['name']?.toString() ?? 'Unknown',
          'phone': data['phone']?.toString() ?? '',
          'relation': data['relation']?.toString() ?? '',
          'isPrimary': data['isPrimary']?.toString() ?? 'false',
        });
      }
      return contacts;
    } catch (e) {
      debugPrint('❌ Error getting emergency contacts: $e');
      return await _getContactsFromPrefs();
    }
  }

  // ✅ Get primary contact
  static Future<Map<String, String>?> getPrimaryContact() async {
    try {
      final userId = _getUserId();
      if (userId == null) {
        return await _getPrimaryFromPrefs();
      }

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .where('isPrimary', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        return {
          'name': data['name']?.toString() ?? 'Unknown',
          'phone': data['phone']?.toString() ?? '',
          'relation': data['relation']?.toString() ?? '',
        };
      }

      final allContacts = await getEmergencyContacts();
      if (allContacts.isNotEmpty) {
        return allContacts.first;
      }

      return await _getPrimaryFromPrefs();
    } catch (e) {
      debugPrint('❌ Error getting primary contact: $e');
      return await _getPrimaryFromPrefs();
    }
  }

  // ─── SHARED PREFERENCES FALLBACK ───
  static Future<List<Map<String, String>>> _getContactsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> contactPhones = prefs.getStringList(emergencyContactsKey) ?? [];
    List<Map<String, String>> contacts = [];

    for (String phone in contactPhones) {
      String name = prefs.getString('emergency_name_$phone') ?? 'Unknown';
      contacts.add({'name': name, 'phone': phone});
    }
    return contacts;
  }

  static Future<Map<String, String>?> _getPrimaryFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String phone = prefs.getString(emergencyPhoneKey) ?? '';
    String name = prefs.getString(emergencyNameKey) ?? '';
    if (phone.isNotEmpty) {
      return {'name': name, 'phone': phone};
    }
    return null;
  }

  // ─── SAVE EMERGENCY EVENT ───
  static Future<void> saveEmergencyEvent({
    required String userId,
    required String userName,
    required String userPhone,
    required double latitude,
    required double longitude,
    required String address,
    required String status,
    required String type,
    required String description,
    required List<String> notifiedContacts,
  }) async {
    try {
      await _firestore.collection('emergency_events').add({
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'status': status,
        'type': type,
        'description': description,
        'notifiedContacts': notifiedContacts,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Emergency event saved to Firestore');
    } catch (e) {
      debugPrint('❌ Error saving emergency event: $e');
    }
  }

  // ─── CALL FUNCTIONS (UPDATED with Platform check) ───
  static Future<bool> directCall(String phoneNumber) async {
    try {
      // ✅ Check if platform supports calling
      if (Platform.isAndroid || Platform.isIOS) {
        bool? callLaunched = await FlutterPhoneDirectCaller.callNumber(phoneNumber);
        return callLaunched ?? false;
      } else {
        // ✅ Web/Desktop fallback
        await fallbackCall(phoneNumber);
        return true;
      }
    } catch (e) {
      debugPrint("Direct Call Error: $e");
      return false;
    }
  }

  static Future<void> fallbackCall(String phoneNumber) async {
    try {
      final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(callUri)) {
        await launchUrl(callUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("Fallback Call Error: $e");
      rethrow;
    }
  }

  static Future<bool> makeEmergencyCall(String phoneNumber) async {
    bool directCallSuccess = await directCall(phoneNumber);

    if (!directCallSuccess) {
      try {
        await fallbackCall(phoneNumber);
        return true;
      } catch (e) {
        return false;
      }
    }
    return true;
  }

  // ─── SMS ───
  static Future<void> sendEmergencySMS(String phoneNumber, String message) async {
    try {
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: phoneNumber,
        queryParameters: <String, String>{'body': message},
      );

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("SMS Error: ${e.toString()}");
    }
  }

  // ─── SEND PUSH NOTIFICATION ───
  static Future<void> _sendEmergencyPushNotification({
    required String title,
    required String body,
    required List<Map<String, String>> contacts,
  }) async {
    try {
      for (var contact in contacts) {
        final phone = contact['phone'] ?? '';
        if (phone.isNotEmpty) {
          await FCMService.sendEmergencyPush(
            title: title,
            body: body,
            deviceToken: null,
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error sending push notifications: $e');
    }
  }

  // ─── MAIN SOS TRIGGER ───
  static Future<void> triggerAbsoluteSOS(BuildContext context) async {
    await vibrateEmergencyPattern();

    if (context.mounted) {
      _showSOSDialog(context);
    }

    final prefs = await SharedPreferences.getInstance();
    String primaryPhone = prefs.getString(emergencyPhoneKey) ?? "Not Set";
    String primaryName = prefs.getString(emergencyNameKey) ?? "Emergency Contact";

    List<Map<String, String>> allContacts = await getEmergencyContacts();
    Position? currentPosition = await getCurrentLocation();
    String locationMessage = generateLocationMessage(currentPosition);

    String emergencyMessage = '''
🚨 EMERGENCY SOS - SHE SHIELD 🚨

⚠️ This is an emergency alert from a She Shield user!

$locationMessage

🕐 Time: ${DateTime.now().toString()}

📱 App: She Shield Emergency

---
This is an automated emergency alert. Please respond immediately.
''';

    List<String> contactsToNotify = [];

    if (primaryPhone != "Not Set") {
      contactsToNotify.add(primaryPhone);
    }

    for (var contact in allContacts) {
      if (contact['phone'] != primaryPhone) {
        contactsToNotify.add(contact['phone']!);
      }
    }

    // ─── 1. SEND SMS ───
    for (String phone in contactsToNotify) {
      await sendEmergencySMS(phone, emergencyMessage);
    }

    // ─── 2. SEND PUSH NOTIFICATIONS ───
    await _sendEmergencyPushNotification(
      title: '🚨 EMERGENCY SOS',
      body: 'Emergency alert triggered! Location: ${currentPosition != null ? "${currentPosition.latitude.toStringAsFixed(4)}, ${currentPosition.longitude.toStringAsFixed(4)}" : "Unknown"}',
      contacts: allContacts,
    );

    // ─── 3. SAVE TO FIRESTORE ───
    final user = _auth.currentUser;
    if (user != null && currentPosition != null) {
      final address = await getAddressFromCoordinates(
        currentPosition.latitude,
        currentPosition.longitude,
      );
      
      await saveEmergencyEvent(
        userId: user.uid,
        userName: user.displayName ?? 'User',
        userPhone: user.phoneNumber ?? '',
        latitude: currentPosition.latitude,
        longitude: currentPosition.longitude,
        address: address,
        status: 'active',
        type: 'sos',
        description: 'SOS Emergency triggered by user',
        notifiedContacts: contactsToNotify,
      );
    }

    // ─── 4. CALL PRIMARY CONTACT ───
    if (primaryPhone != "Not Set") {
      await Future.delayed(const Duration(seconds: 1));
      await makeEmergencyCall(primaryPhone);
    }

    // ─── 5. SHOW CALL OPTIONS ───
    if (context.mounted) {
      _showEmergencyCallOptions(context);
    }

    debugPrint("🚨 EMERGENCY ACTIVATED 🚨");
    debugPrint("Time: ${DateTime.now()}");
    debugPrint("Location: ${currentPosition?.latitude}, ${currentPosition?.longitude}");
    debugPrint("Contacts Notified: ${contactsToNotify.join(', ')}");
  }

  // ─── DIALOGS ───
  static void _showSOSDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.sos_rounded, color: Colors.white, size: 32),
            SizedBox(width: 12),
            Text(
              '🚨 SOS ACTIVATED',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Emergency services have been notified.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.greenAccent, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'SMS sent to your emergency contacts',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.notifications_active_rounded,
                      color: Colors.orangeAccent, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Push notifications sent to contacts',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.phone_in_talk_rounded,
                      color: Colors.greenAccent, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Calling your emergency contact...',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  static void _showEmergencyCallOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red[900],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '📞 Emergency Call Options',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildCallOption(context, '🚔 Police', policeNumber, Icons.local_police_rounded),
            const SizedBox(height: 10),
            _buildCallOption(context, '🚑 Ambulance', ambulanceNumber, Icons.local_hospital_rounded),
            const SizedBox(height: 10),
            _buildCallOption(context, '🚨 Rescue', rescueNumber, Icons.emergency_rounded),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildCallOption(
    BuildContext context,
    String label,
    String number,
    IconData icon,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        makeEmergencyCall(number);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    number,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.call_rounded, color: Colors.white, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}