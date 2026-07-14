import 'dart:math';

/// Pure logic class — Firestore se koi lena dena nahi.
/// TripService data isme feed karo, ye analysis wapas deta hai.
class SafetyJourneyAnalyzer {
  // ─── Haversine distance (meters) ───
  static double distanceInMeters(
      double lat1, double lng1, double lat2, double lng2) {
    const R = 6371000; // earth radius in meters
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _deg2rad(double deg) => deg * (pi / 180);

  // ─── PHASE 1: Unusual Stop Detection ───
  // locationHistory: [{lat, lng, time: DateTime}], sorted oldest→newest
  // Returns true agar last 5 minutes ke saare points ek chhote radius (e.g. 30m) ke andar hain
  static bool isUnusualStop(
    List<Map<String, dynamic>> locationHistory, {
    int stillMinutes = 5,
    double radiusMeters = 30,
  }) {
    if (locationHistory.isEmpty) return false;

    final now = DateTime.now();
    final cutoff = now.subtract(Duration(minutes: stillMinutes));

    final recentPoints = locationHistory.where((p) {
      final t = p['time'] as DateTime;
      return t.isAfter(cutoff);
    }).toList();

    // Agar itni der se koi naya point hi nahi aaya, to abhi judge mat karo
    if (recentPoints.length < 2) return false;

    final first = recentPoints.first;
    for (final p in recentPoints) {
      final d =
          distanceInMeters(first['lat'], first['lng'], p['lat'], p['lng']);
      if (d > radiusMeters) return false; // move ho chuka hai
    }
    return true; // sab points radius ke andar → stuck hai
  }

  // ─── PHASE 2: Wrong Route Detection ───
  // plannedRoute: [{lat, lng}] — Google Directions se mila polyline
  // Returns true agar current location route se `thresholdMeters` se zyada door hai
  static bool isOffRoute(
    double currentLat,
    double currentLng,
    List<Map<String, double>> plannedRoute, {
    double thresholdMeters = 150,
  }) {
    if (plannedRoute.isEmpty) return false;

    double minDistance = double.infinity;
    for (final point in plannedRoute) {
      final d = distanceInMeters(
          currentLat, currentLng, point['lat']!, point['lng']!);
      if (d < minDistance) minDistance = d;
    }
    return minDistance > thresholdMeters;
  }

  // ─── PHASE 3: Late Arrival Detection ───
  static bool isLate(DateTime startedAt, int estimatedDurationMinutes) {
    final elapsed = DateTime.now().difference(startedAt).inMinutes;
    return elapsed > estimatedDurationMinutes;
  }

  static int minutesLate(DateTime startedAt, int estimatedDurationMinutes) {
    final elapsed = DateTime.now().difference(startedAt).inMinutes;
    final late = elapsed - estimatedDurationMinutes;
    return late > 0 ? late : 0;
  }

  // ─── PHASE 5: Safety Score Calculation ───
  // Har check pass hua to marks milte hain, total 100
  static Map<String, dynamic> calculateSafetyScore({
    required bool distanceOk, // planned distance ke aas paas rahe
    required bool routeOk, // route se off nahi hua
    required bool onTime, // late nahi hua
    required bool noUnusualStops, // koi unusual stop nahi hua
  }) {
    int score = 0;
    if (distanceOk) score += 25;
    if (routeOk) score += 25;
    if (onTime) score += 25;
    if (noUnusualStops) score += 25;

    return {
      'score': score,
      'distanceOk': distanceOk,
      'routeOk': routeOk,
      'onTime': onTime,
      'noUnusualStops': noUnusualStops,
    };
  }
}
