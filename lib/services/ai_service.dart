import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AIService {
  static const String _apiKey = '';

  // ─── CHATBOT SAFETY ADVICE ───
  static Future<String> getSafetyAdvice(String userPrompt) async {
    final cleanPrompt = userPrompt.replaceAll('\\', '').trim();
    if (cleanPrompt.isEmpty) return "Please enter a valid message.";

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

    try {
      final prefs = await SharedPreferences.getInstance();
      final String userEmail =
          prefs.getString('current_user_email') ?? "samiha@gmail.com";

      String userName =
          userEmail.contains('@') ? userEmail.split('@')[0] : "User";
      if (userName.isNotEmpty) {
        userName = userName[0].toUpperCase() + userName.substring(1);
      }

      final Map<String, dynamic> requestBody = {
        "model": "llama-3.1-8b-instant",
        "messages": [
          {
            "role": "system",
            "content":
                "You are Safira, an empathetic, premium, and highly intelligent AI travel safety assistant for women. The user you are talking to is named $userName. Provide very concise, comforting, and practical safety tips."
          },
          {"role": "user", "content": cleanPrompt}
        ],
        "temperature": 0.7
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        debugPrint("======= GROQ BACKEND RESPONSE ERROR =======");
        debugPrint("Status Code: ${response.statusCode}");
        debugPrint("Body: ${response.body}");
        return "Safira is managing traffic parameters (Status: ${response.statusCode}).";
      }
    } catch (e) {
      debugPrint("======= CRITICAL NETWORK FAULT =======");
      debugPrint(e.toString());
      return "Connection error: Handshake failed.";
    }
  }

  // ─── 🆕 AI ROUTE RISK PREDICTOR ───
  static Future<Map<String, dynamic>> predictRouteRisk({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required int hour,
    required String dayOfWeek,
    required List<Map<String, dynamic>> unsafeZones,
  }) async {
    try {
      // Calculate basic risk factors
      int totalRisk = 0;
      int zoneRisks = 0;
      String riskLevel = 'Low';
      List<String> warnings = [];

      // Check unsafe zones
      for (var zone in unsafeZones) {
        double distance = _calculateDistance(
          startLat,
          startLng,
          zone['center'].latitude,
          zone['center'].longitude,
        );
        double endDistance = _calculateDistance(
          endLat,
          endLng,
          zone['center'].latitude,
          zone['center'].longitude,
        );

        if (distance < 5.0 || endDistance < 5.0) {
          zoneRisks++;
          if (zone['crimeRate'] == 'High') {
            totalRisk += 25;
            warnings.add('⚠️ High crime area: ${zone['name']}');
          } else if (zone['crimeRate'] == 'Medium') {
            totalRisk += 15;
            warnings.add('⚡ Medium risk area: ${zone['name']}');
          } else {
            totalRisk += 5;
          }
          if (zone['lighting'] == 'Poor') {
            totalRisk += 10;
            warnings.add('🌙 Poor lighting in ${zone['name']}');
          }
        }
      }

      // Time-based risk
      if (hour < 6 || hour > 19) {
        totalRisk += 15;
        warnings.add('🌃 Late night travel - extra caution needed');
      }

      // Day-based risk (Weekends)
      if (dayOfWeek == 'Saturday' || dayOfWeek == 'Sunday') {
        totalRisk += 5;
        warnings.add('📅 Weekend - areas may be crowded');
      }

      // Determine risk level
      if (totalRisk >= 50) {
        riskLevel = 'High 🔴';
      } else if (totalRisk >= 25) {
        riskLevel = 'Medium 🟡';
      } else {
        riskLevel = 'Low 🟢';
      }

      // Generate AI safety advice
      String advice = await _generateRouteAdvice(
        startLat,
        startLng,
        endLat,
        endLng,
        totalRisk,
        warnings,
        riskLevel,
      );

      return {
        'riskLevel': riskLevel,
        'riskScore': totalRisk.clamp(0, 100),
        'warnings': warnings,
        'advice': advice,
        'zoneRisks': zoneRisks,
        'isSafe': totalRisk < 40,
        'shouldTakeAlternate': totalRisk > 50,
      };
    } catch (e) {
      print('❌ Route risk prediction error: $e');
      return {
        'riskLevel': 'Unknown ⚠️',
        'riskScore': 50,
        'warnings': ['Unable to analyze route'],
        'advice':
            'Please stay alert and share your trip with trusted contacts.',
        'zoneRisks': 0,
        'isSafe': true,
        'shouldTakeAlternate': false,
      };
    }
  }

  // ─── 🆕 GENERATE ROUTE ADVICE ───
  static Future<String> _generateRouteAdvice(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
    int riskScore,
    List<String> warnings,
    String riskLevel,
  ) async {
    try {
      final prompt = '''
You are Safira, a women's safety AI assistant. 
Route analysis:
- Risk Score: $riskScore/100
- Risk Level: $riskLevel
- Warnings: ${warnings.join(', ')}

Provide 2-3 concise safety tips for this route. 
Keep it practical, empathetic, and actionable.
Max 100 words.
''';

      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.1-8b-instant",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are Safira, a women's safety AI assistant. Provide concise, practical safety advice."
            },
            {"role": "user", "content": prompt}
          ],
          "temperature": 0.5,
          "max_tokens": 150,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'].toString().trim();
      }
      return _getFallbackAdvice(riskScore, riskLevel);
    } catch (e) {
      return _getFallbackAdvice(riskScore, riskLevel);
    }
  }

  static String _getFallbackAdvice(int riskScore, String riskLevel) {
    if (riskScore > 50) {
      return '⚠️ High risk route. Consider taking a different path. Share your trip with trusted contacts.';
    } else if (riskScore > 25) {
      return '⚡ Moderate risk. Stay alert and share your location. Use well-lit streets.';
    } else {
      return '✅ Low risk route. Stay aware of your surroundings and enjoy your journey.';
    }
  }

  // ─── 🆕 SMART SAFETY TIPS ───
  static Future<String> getSafetyTip(String category) async {
    try {
      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.1-8b-instant",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are Safira, a women's safety expert. Provide one practical, actionable safety tip for $category. Keep it short (1-2 sentences)."
            },
            {"role": "user", "content": "Give me a safety tip for $category"}
          ],
          "temperature": 0.3,
          "max_tokens": 80,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'].toString().trim();
      }
      return _getFallbackTip(category);
    } catch (e) {
      return _getFallbackTip(category);
    }
  }

  static String _getFallbackTip(String category) {
    final tips = {
      'night': '🌙 Stay on well-lit streets and avoid isolated areas at night.',
      'transport': '🚗 Share your ride details with a trusted contact.',
      'walking': '🚶 Walk confidently and stay aware of your surroundings.',
      'online': '📱 Don\'t share your location publicly on social media.',
      'emergency': '🆘 Save emergency numbers and have a safety plan ready.',
    };
    return tips[category] ?? 'Stay safe and trust your instincts.';
  }

  // ─── HELPER ───
  static double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    const double R = 6371; // Earth's radius in km
    double dLat = (lat2 - lat1) * 3.14159 / 180;
    double dLng = (lng2 - lng1) * 3.14159 / 180;
    double a = (dLat / 2) * (dLat / 2) +
        (dLng / 2) *
            (dLng / 2) *
            (lat1 * 3.14159 / 180) *
            (lat2 * 3.14159 / 180);
    double c = 2 * math.sqrt(a);
    return R * c;
  }
}
