class SafetyIndexArea {
  final String name;
  final double safetyScore;
  final int totalReports;
  final int verifiedReports;
  final int emergencyEvents;
  final String crimeRate; // 'Low', 'Medium', 'High'
  final String lighting; // 'Poor', 'Moderate', 'Excellent'
  final double latitude;
  final double longitude;

  SafetyIndexArea({
    required this.name,
    required this.safetyScore,
    required this.totalReports,
    required this.verifiedReports,
    required this.emergencyEvents,
    required this.crimeRate,
    required this.lighting,
    required this.latitude,
    required this.longitude,
  });

  factory SafetyIndexArea.fromMap(Map<String, dynamic> data) {
    return SafetyIndexArea(
      name: data['name'] ?? 'Unknown',
      safetyScore: data['safetyScore']?.toDouble() ?? 50.0,
      totalReports: data['totalReports'] ?? 0,
      verifiedReports: data['verifiedReports'] ?? 0,
      emergencyEvents: data['emergencyEvents'] ?? 0,
      crimeRate: data['crimeRate'] ?? 'Medium',
      lighting: data['lighting'] ?? 'Moderate',
      latitude: data['latitude']?.toDouble() ?? 0.0,
      longitude: data['longitude']?.toDouble() ?? 0.0,
    );
  }
}

class SafetyIndexStats {
  final double averageScore;
  final int totalAreas;
  final int totalReports;
  final int totalEmergencies;
  final int safeAreasCount;
  final int highRiskAreasCount;

  SafetyIndexStats({
    required this.averageScore,
    required this.totalAreas,
    required this.totalReports,
    required this.totalEmergencies,
    required this.safeAreasCount,
    required this.highRiskAreasCount,
  });
}