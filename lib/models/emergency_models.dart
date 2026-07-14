import 'package:cloud_firestore/cloud_firestore.dart';

// ─── EMERGENCY CONTACT ───
class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;
  final bool isPrimary;
  final DateTime? createdAt;

  EmergencyContact({
    this.id = '',
    required this.name,
    required this.phone,
    required this.relation,
    this.isPrimary = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'relation': relation,
      'isPrimary': isPrimary,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory EmergencyContact.fromMap(String id, Map<String, dynamic> data) {
    return EmergencyContact(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      relation: data['relation'] ?? '',
      isPrimary: data['isPrimary'] ?? false,
      createdAt: data['createdAt']?.toDate(),
    );
  }
}

// ─── EMERGENCY EVENT ───
class EmergencyEvent {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final double latitude;
  final double longitude;
  final String address;
  final String status;
  final String type;
  final String description;
  final List<String> notifiedContacts;
  final DateTime? createdAt;

  EmergencyEvent({
    this.id = '',
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.latitude,
    required this.longitude,
    this.address = '',
    this.status = 'active',
    this.type = 'sos',
    this.description = '',
    this.notifiedContacts = const [],
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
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
    };
  }

  factory EmergencyEvent.fromMap(String id, Map<String, dynamic> data) {
    return EmergencyEvent(
      id: id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      latitude: data['latitude'] ?? 0.0,
      longitude: data['longitude'] ?? 0.0,
      address: data['address'] ?? '',
      status: data['status'] ?? 'active',
      type: data['type'] ?? 'sos',
      description: data['description'] ?? '',
      notifiedContacts: List<String>.from(data['notifiedContacts'] ?? []),
      createdAt: data['createdAt']?.toDate(),
    );
  }
}

// ─── USER LOCATION ───
class UserLocation {
  final double latitude;
  final double longitude;
  final String address;
  final DateTime? timestamp;

  UserLocation({
    required this.latitude,
    required this.longitude,
    this.address = '',
    this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  factory UserLocation.fromMap(Map<String, dynamic> data) {
    return UserLocation(
      latitude: data['latitude'] ?? 0.0,
      longitude: data['longitude'] ?? 0.0,
      address: data['address'] ?? '',
      timestamp: data['timestamp']?.toDate(),
    );
  }
}