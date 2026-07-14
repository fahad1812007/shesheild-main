import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OfflineSafetyMode {
  static const String _offlineDataKey = 'offline_safety_data';
  static const String _pendingReportsKey = 'pending_reports';
  static const String _pendingEmergenciesKey = 'pending_emergencies';

  // ─── CHECK INTERNET CONNECTION ───
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await FirebaseFirestore.instance.collection('users').limit(1).get();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── SAVE DATA OFFLINE ───
  static Future<void> saveOfflineData(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingData = prefs.getString(_offlineDataKey) ?? '{}';
      final Map<String, dynamic> offlineData = json.decode(existingData);
      
      // Add timestamp
      data['timestamp'] = DateTime.now().toIso8601String();
      offlineData[DateTime.now().millisecondsSinceEpoch.toString()] = data;
      
      await prefs.setString(_offlineDataKey, json.encode(offlineData));
      print('✅ Offline data saved');
    } catch (e) {
      print('❌ Error saving offline data: $e');
    }
  }

  // ─── GET OFFLINE DATA ───
  static Future<List<Map<String, dynamic>>> getOfflineData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_offlineDataKey) ?? '{}';
      final Map<String, dynamic> offlineData = json.decode(data);
      
      return offlineData.entries.map((entry) {
        return {
          'id': entry.key,
          ...Map<String, dynamic>.from(entry.value),
        };
      }).toList();
    } catch (e) {
      print('❌ Error getting offline data: $e');
      return [];
    }
  }

  // ─── SAVE PENDING REPORT ───
  static Future<void> savePendingReport(Map<String, dynamic> report) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> pendingReports = prefs.getStringList(_pendingReportsKey) ?? [];
      pendingReports.add(json.encode(report));
      await prefs.setStringList(_pendingReportsKey, pendingReports);
      print('✅ Pending report saved offline');
    } catch (e) {
      print('❌ Error saving pending report: $e');
    }
  }

  // ─── GET PENDING REPORTS ───
  static Future<List<dynamic>> getPendingReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> pendingReports = prefs.getStringList(_pendingReportsKey) ?? [];
      return pendingReports.map((e) => json.decode(e)).toList();
    } catch (e) {
      print('❌ Error getting pending reports: $e');
      return [];
    }
  }

  // ─── SAVE PENDING EMERGENCY ───
  static Future<void> savePendingEmergency(Map<String, dynamic> emergency) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> pendingEmergencies = prefs.getStringList(_pendingEmergenciesKey) ?? [];
      pendingEmergencies.add(json.encode(emergency));
      await prefs.setStringList(_pendingEmergenciesKey, pendingEmergencies);
      print('✅ Pending emergency saved offline');
    } catch (e) {
      print('❌ Error saving pending emergency: $e');
    }
  }

  // ─── GET PENDING EMERGENCIES ───
  static Future<List<dynamic>> getPendingEmergencies() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> pendingEmergencies = prefs.getStringList(_pendingEmergenciesKey) ?? [];
      return pendingEmergencies.map((e) => json.decode(e)).toList();
    } catch (e) {
      print('❌ Error getting pending emergencies: $e');
      return [];
    }
  }

  // ─── SYNC OFFLINE DATA ───
  static Future<void> syncOfflineData() async {
    try {
      final hasInternet = await hasInternetConnection();
      if (!hasInternet) {
        print('⚠️ No internet connection. Cannot sync.');
        return;
      }

      // Sync pending reports
      final pendingReports = await getPendingReports();
      for (var report in pendingReports) {
        try {
          await FirebaseFirestore.instance.collection('reports').add(report);
        } catch (e) {
          print('❌ Error syncing report: $e');
        }
      }
      
      // Clear pending reports after sync
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingReportsKey);

      // Sync pending emergencies
      final pendingEmergencies = await getPendingEmergencies();
      for (var emergency in pendingEmergencies) {
        try {
          await FirebaseFirestore.instance.collection('emergency_events').add(emergency);
        } catch (e) {
          print('❌ Error syncing emergency: $e');
        }
      }
      
      // Clear pending emergencies after sync
      await prefs.remove(_pendingEmergenciesKey);

      print('✅ Offline data synced successfully');
    } catch (e) {
      print('❌ Error syncing offline data: $e');
    }
  }

  // ─── CLEAR ALL OFFLINE DATA ───
  static Future<void> clearOfflineData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_offlineDataKey);
      await prefs.remove(_pendingReportsKey);
      await prefs.remove(_pendingEmergenciesKey);
      print('✅ Offline data cleared');
    } catch (e) {
      print('❌ Error clearing offline data: $e');
    }
  }

  // ─── GET OFFLINE STATUS ───
  static Future<Map<String, int>> getOfflineStatus() async {
    try {
      final pendingReports = await getPendingReports();
      final pendingEmergencies = await getPendingEmergencies();
      final offlineData = await getOfflineData();
      
      return {
        'pendingReports': pendingReports.length,
        'pendingEmergencies': pendingEmergencies.length,
        'offlineItems': offlineData.length,
      };
    } catch (e) {
      print('❌ Error getting offline status: $e');
      return {'pendingReports': 0, 'pendingEmergencies': 0, 'offlineItems': 0};
    }
  }
}