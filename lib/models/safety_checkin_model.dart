class SafetyCheckinModel {
  final String id;
  final DateTime deadline;
  final double destinationLat;
  final double destinationLng;
  final String destinationAddress;
  final String emergencyPhone;
  final String emergencyApiKey;
  final String userName;
  final double radius;
  final bool isActive;
  final bool isTriggered;
  final DateTime? triggeredAt;
  final String? alertMessage;
  final DateTime createdAt;

  SafetyCheckinModel({
    required this.id,
    required this.deadline,
    required this.destinationLat,
    required this.destinationLng,
    this.destinationAddress = 'Unknown Location',
    required this.emergencyPhone,
    required this.emergencyApiKey,
    required this.userName,
    this.radius = 100.0,
    this.isActive = true,
    this.isTriggered = false,
    this.triggeredAt,
    this.alertMessage,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'deadline': deadline.toIso8601String(),
        'destinationLat': destinationLat,
        'destinationLng': destinationLng,
        'destinationAddress': destinationAddress,
        'emergencyPhone': emergencyPhone,
        'emergencyApiKey': emergencyApiKey,
        'userName': userName,
        'radius': radius,
        'isActive': isActive,
        'isTriggered': isTriggered,
        'triggeredAt': triggeredAt?.toIso8601String(),
        'alertMessage': alertMessage,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SafetyCheckinModel.fromJson(Map<String, dynamic> json) =>
      SafetyCheckinModel(
        id: json['id'],
        deadline: DateTime.parse(json['deadline']),
        destinationLat: json['destinationLat'],
        destinationLng: json['destinationLng'],
        destinationAddress: json['destinationAddress'] ?? 'Unknown Location',
        emergencyPhone: json['emergencyPhone'],
        emergencyApiKey: json['emergencyApiKey'],
        userName: json['userName'],
        radius: json['radius'] ?? 100.0,
        isActive: json['isActive'] ?? true,
        isTriggered: json['isTriggered'] ?? false,
        triggeredAt: json['triggeredAt'] != null
            ? DateTime.parse(json['triggeredAt'])
            : null,
        alertMessage: json['alertMessage'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  SafetyCheckinModel copyWith({
    String? id,
    DateTime? deadline,
    double? destinationLat,
    double? destinationLng,
    String? destinationAddress,
    String? emergencyPhone,
    String? emergencyApiKey,
    String? userName,
    double? radius,
    bool? isActive,
    bool? isTriggered,
    DateTime? triggeredAt,
    String? alertMessage,
    DateTime? createdAt,
  }) {
    return SafetyCheckinModel(
      id: id ?? this.id,
      deadline: deadline ?? this.deadline,
      destinationLat: destinationLat ?? this.destinationLat,
      destinationLng: destinationLng ?? this.destinationLng,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      emergencyApiKey: emergencyApiKey ?? this.emergencyApiKey,
      userName: userName ?? this.userName,
      radius: radius ?? this.radius,
      isActive: isActive ?? this.isActive,
      isTriggered: isTriggered ?? this.isTriggered,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      alertMessage: alertMessage ?? this.alertMessage,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isDeadlinePassed => DateTime.now().isAfter(deadline);

  String get timeRemaining {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'Time passed';
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) return '$hours h $minutes m';
    return '$minutes m';
  }
}
