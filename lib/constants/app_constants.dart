import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Safira Guardian';
  static const String appVersion = '1.0.0';
  
  // Colors
  static const Color primaryColor = Color(0xFFFF4A73);
  static const Color darkBgColor = Color(0xFF1F0C13);
  static const Color lightBgColor = Color(0xFFFFF5F8);
  
  // API endpoints (example)
  static const String apiBaseUrl = 'https://api.safira-guardian.com';
  static const String aiEndpoint = '/api/ai/advice';
  static const String emergencyEndpoint = '/api/emergency';
  
  // Voice settings
  static const double speechRate = 0.48;
  static const double speechVolume = 1.0;
  static const String speechLanguage = 'en-US';
  
  // Cache keys
  static const String userProfileKey = 'user_profile';
  static const String themeKey = 'theme_mode';
  static const String emergencyContactsKey = 'emergency_contacts';
  
  // Safety targets
  static const List<String> safetyTargets = ['Check', 'Routes', 'Tips', 'Tracker'];
  static const Map<String, String> safetyResponses = {
    'Check': 'Would you like me to check the safety status of your current location?',
    'Routes': 'I can suggest safe routes to your destination. Where would you like to go?',
    'Tips': 'Here are some essential safety tips: Stay alert, share your location with trusted contacts, and avoid isolated areas.',
    'Tracker': 'Your location sharing is active. You can share your real-time location with up to 5 trusted contacts.',
  };
}