import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Report {
  final String id;
  final String type;
  final double latitude;
  final double longitude;
  final String description;
  final String userName;
  final DateTime timestamp;
  final bool verified;
  final int upvotes;

  Report({
    required this.id,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.userName,
    required this.timestamp,
    required this.verified,
    required this.upvotes,
  });

  Color get color {
    switch (type) {
      case 'Harassment':
        return Colors.red;
      case 'Dark Street':
        return Colors.orange;
      case 'Unsafe Area':
        return Colors.purple;
      case 'Suspicious Activity':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (type) {
      case 'Harassment':
        return Icons.warning_rounded;
      case 'Dark Street':
        return Icons.nights_stay_rounded;
      case 'Unsafe Area':
        return Icons.dangerous_rounded;
      case 'Suspicious Activity':
        return Icons.report_rounded;
      default:
        return Icons.error_rounded;
    }
  }
}

class ReportService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── ADD REPORT ───
  static Future<void> addReport({
    required String type,
    required double latitude,
    required double longitude,
    String? description,
    String? userId,
    String? userName,
  }) async {
    try {
      await _firestore.collection('reports').add({
        'type': type,
        'latitude': latitude,
        'longitude': longitude,
        'description': description ?? '',
        'userId': userId ?? 'anonymous',
        'userName': userName ?? 'Anonymous',
        'verified': false,
        'upvotes': 0,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Report added');
    } catch (e) {
      print('❌ Add report error: $e');
      rethrow;
    }
  }

  // ─── GET ALL REPORTS ───
  static Stream<List<Report>> getReports() {
    return _firestore
        .collection('reports')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Report(
          id: doc.id,
          type: data['type'] ?? 'Unknown',
          latitude: data['latitude'] ?? 0.0,
          longitude: data['longitude'] ?? 0.0,
          description: data['description'] ?? '',
          userName: data['userName'] ?? 'Anonymous',
          timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
          verified: data['verified'] ?? false,
          upvotes: data['upvotes'] ?? 0,
        );
      }).toList();
    });
  }
}