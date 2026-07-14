import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/places_service.dart';
import '../services/trip_service.dart';
<<<<<<< HEAD
import '../services/safety_journey_analyzer.dart'; // 🆕
import 'trip_summary_screen.dart'; // 🆕
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

class SafetyMapScreen extends StatefulWidget {
  final bool isDark;
  final LatLng startPoint;

  const SafetyMapScreen({
    super.key,
    required this.isDark,
    required this.startPoint,
  });

  @override
  State<SafetyMapScreen> createState() => _SafetyMapScreenState();
}

class _SafetyMapScreenState extends State<SafetyMapScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  // API Credentials
  final String _orsApiKey =
      "eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6ImE0MDRhZDg2ZmZlNDQzMGJhYmMyNDg5MmExN2IyODRiIiwiaCI6Im11cm11cjY0In0=";
  final String _locationIqToken = "pk.b7a031117044cf06a65ced75a8ecc693";

  // Location
  LatLng startPoint = const LatLng(24.8607, 67.0011);
  LatLng endPoint = const LatLng(24.8922, 67.0747);

  // ─── 3 ROUTES ───
  List<LatLng> routeA = [];
  List<LatLng> routeB = [];
  List<LatLng> routeC = [];

  List<dynamic> searchSuggestions = [];
  List<Map<String, dynamic>> _nearbyPlaces = [];

  String destinationName = "Select Destination";
  String destinationFullAddress = "";
  String destinationType = "📍";
  int _selectedRoute = 2;

  // Route Metrics
  double distanceA = 0.0, distanceB = 0.0, distanceC = 0.0;
  String timeA = "--", timeB = "--", timeC = "--";
  int safetyA = 0, safetyB = 0, safetyC = 0;
  String routeADesc = "", routeBDesc = "", routeCDesc = "";
  bool _isRouteLoading = false;

  bool isLoading = true;
  bool showSuggestions = false;

  // ─── GUARDIAN TRACKING ───
  bool _isTripActive = false;
  String _tripId = "";
<<<<<<< HEAD
  String _journeyOTP = "";
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  final List<String> _guardians = [];

  // ─── SMART MONITORING ───
  Timer? _monitoringTimer;
  Timer? _arrivalCheckTimer;
  int _estimatedArrivalMinutes = 0;
  bool _isArrivalAlertSent = false;
  bool _isEmergencyTriggered = false;

<<<<<<< HEAD
  // ─── 🆕 JOURNEY INTELLIGENCE ───
  final List<Map<String, dynamic>> _locationHistory = [];
  bool _unusualStopPopupShown = false;
  bool _offRoutePopupShown = false;
  Timer? _stopResponseTimer;

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  // ─── EMERGENCY CONTACTS ───
  List<Map<String, dynamic>> _emergencyContacts = [];

  // ─── ANIMATION CONTROLLER ───
  AnimationController? _mapAnimationController;

  // ─── FALLBACK PLACES ───
  final List<Map<String, dynamic>> _fallbackPlaces = [
<<<<<<< HEAD
    {
      "name": "The Coffee Bean",
      "category": "cafe",
      "lat": 24.8345,
      "lng": 67.0678
    },
    {
      "name": "Espresso Lounge",
      "category": "cafe",
      "lat": 24.8456,
      "lng": 67.0712
    },
    {
      "name": "Fusion Grill",
      "category": "restaurant",
      "lat": 24.8556,
      "lng": 67.0789
    },
    {"name": "Dolmen Mall", "category": "mall", "lat": 24.8345, "lng": 67.0678},
    {
      "name": "Seaview Park",
      "category": "park",
      "lat": 24.8389,
      "lng": 67.0654
    },
=======
    {"name": "The Coffee Bean", "category": "cafe", "lat": 24.8345, "lng": 67.0678},
    {"name": "Espresso Lounge", "category": "cafe", "lat": 24.8456, "lng": 67.0712},
    {"name": "Fusion Grill", "category": "restaurant", "lat": 24.8556, "lng": 67.0789},
    {"name": "Dolmen Mall", "category": "mall", "lat": 24.8345, "lng": 67.0678},
    {"name": "Seaview Park", "category": "park", "lat": 24.8389, "lng": 67.0654},
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  ];

  // ─── UNSAFE ZONES ───
  final List<Map<String, dynamic>> unsafeZones = [
<<<<<<< HEAD
    {
      "name": "Sohrab Goth",
      "center": const LatLng(24.9463, 67.0863),
      "radiusKm": 1.5,
      "crimeRate": "High",
      "lighting": "Poor",
      "incidents": 45
    },
    {
      "name": "Lyari",
      "center": const LatLng(24.8724, 66.9892),
      "radiusKm": 1.2,
      "crimeRate": "High",
      "lighting": "Poor",
      "incidents": 38
    },
    {
      "name": "Orangi",
      "center": const LatLng(24.9511, 66.9634),
      "radiusKm": 1.5,
      "crimeRate": "Medium",
      "lighting": "Moderate",
      "incidents": 28
    },
    {
      "name": "Clifton",
      "center": const LatLng(24.8345, 67.0678),
      "radiusKm": 1.3,
      "crimeRate": "Low",
      "lighting": "Excellent",
      "incidents": 5
    },
  ];

  // ─── THEME ───
  Color get bgColor =>
      widget.isDark ? const Color(0xFF0A0306) : const Color(0xFFFFF5F8);
  Color get cardColor => widget.isDark ? const Color(0xFF1A0B10) : Colors.white;
  Color get textColor => widget.isDark ? Colors.white : const Color(0xFF3D1E29);
  Color get subTextColor =>
      widget.isDark ? const Color(0xFF8E7077) : const Color(0xFFB76E79);
  Color get borderColor => widget.isDark
      ? const Color(0xFFFF1493).withValues(alpha: 0.15)
      : const Color(0xFFFFD1DC);
=======
    {"name": "Sohrab Goth", "center": const LatLng(24.9463, 67.0863), "radiusKm": 1.5, "crimeRate": "High", "lighting": "Poor", "incidents": 45},
    {"name": "Lyari", "center": const LatLng(24.8724, 66.9892), "radiusKm": 1.2, "crimeRate": "High", "lighting": "Poor", "incidents": 38},
    {"name": "Orangi", "center": const LatLng(24.9511, 66.9634), "radiusKm": 1.5, "crimeRate": "Medium", "lighting": "Moderate", "incidents": 28},
    {"name": "Clifton", "center": const LatLng(24.8345, 67.0678), "radiusKm": 1.3, "crimeRate": "Low", "lighting": "Excellent", "incidents": 5},
  ];

  // ─── THEME ───
  Color get bgColor => widget.isDark ? const Color(0xFF0A0306) : const Color(0xFFFFF5F8);
  Color get cardColor => widget.isDark ? const Color(0xFF1A0B10) : Colors.white;
  Color get textColor => widget.isDark ? Colors.white : const Color(0xFF3D1E29);
  Color get subTextColor => widget.isDark ? const Color(0xFF8E7077) : const Color(0xFFB76E79);
  Color get borderColor => widget.isDark ? const Color(0xFFFF1493).withValues(alpha: 0.15) : const Color(0xFFFFD1DC);
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  Color get primaryPink => const Color(0xFFFF1493);
  Color get accentGreen => const Color(0xFF00C896);

  // ─── MAP TILES ───
  String get _mapTileUrl {
    if (widget.isDark) {
      return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    }
    return 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';
  }

  final Map<String, String> _categoryEmojis = {
    'restaurant': '🍽️',
    'cafe': '☕',
    'mall': '🛍️',
    'park': '🌳',
    'generic': '📍',
  };

  @override
  void initState() {
    super.initState();
    startPoint = widget.startPoint;
    _loadEmergencyContacts();
    _initializeCurrentLocation();
    _loadPlacesFromDatabase();
  }

  // ─── LOAD EMERGENCY CONTACTS ───
  Future<void> _loadEmergencyContacts() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          final data = doc.data();
          final contacts = data?['emergencyContacts'] as List? ?? [];
          setState(() {
            _emergencyContacts = contacts
                .map((c) {
                  if (c is Map) {
                    return {
                      'name': c['name']?.toString() ?? 'Unknown',
                      'phone': c['phone']?.toString() ?? '',
                    };
                  }
                  return {'name': 'Unknown', 'phone': ''};
                })
                .where((c) => c['phone']!.isNotEmpty)
                .toList();
          });
        }
      }
    } catch (e) {
      print('❌ Load emergency contacts error: $e');
    }
  }

  Future<void> _loadPlacesFromDatabase() async {
    try {
      final places = await PlacesService.getTrendingPlaces();
      setState(() {
        _nearbyPlaces = places.isNotEmpty ? places : _fallbackPlaces;
      });
    } catch (e) {
      setState(() {
        _nearbyPlaces = _fallbackPlaces;
      });
    }
  }

  // ─── LOCATION ───
  Future<void> _initializeCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _loadDefaultRoutes();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _loadDefaultRoutes();
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        startPoint = LatLng(position.latitude, position.longitude);
      });

      _animatedMapMove(startPoint, 13.0);
      await fetchAllRoutes();
    } catch (e) {
      _loadDefaultRoutes();
    }
  }

  void _loadDefaultRoutes() => fetchAllRoutes();

  void _animatedMapMove(LatLng destCenter, double destZoom) {
    try {
      _mapAnimationController?.dispose();
      _mapAnimationController = AnimationController(
        duration: const Duration(milliseconds: 800),
        vsync: this,
      );

      final latTween = Tween<double>(
        begin: _mapController.camera.center.latitude,
        end: destCenter.latitude,
      );
      final lngTween = Tween<double>(
        begin: _mapController.camera.center.longitude,
        end: destCenter.longitude,
      );
      final zoomTween = Tween<double>(
        begin: _mapController.camera.zoom,
        end: destZoom,
      );

      final Animation<double> animation = CurvedAnimation(
        parent: _mapAnimationController!,
        curve: Curves.easeOutCubic,
      );

      animation.addListener(() {
        if (mounted) {
          _mapController.move(
            LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
            zoomTween.evaluate(animation),
          );
        }
      });

      _mapAnimationController!.forward();
    } catch (e) {
      print("Animation Error: $e");
    }
  }

  // ─── SEARCH ───
  Future<void> fetchSearchSuggestions(String query) async {
    if (query.isEmpty) {
      setState(() => showSuggestions = false);
      return;
    }

    try {
      String category = _detectCategory(query);
      String searchQuery = category != 'generic' ? '$query $category' : query;

      final url = Uri.parse(
        'https://us1.locationiq.com/v1/search?key=$_locationIqToken&q=$searchQuery, Karachi&format=json&limit=8'
        '&viewbox=${startPoint.longitude - 0.1},${startPoint.latitude + 0.1},${startPoint.longitude + 0.1},${startPoint.latitude - 0.1}&bounded=0',
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (mounted) {
          setState(() {
            searchSuggestions = data;
            showSuggestions = true;
          });
        }
      }
    } catch (e) {
      debugPrint("Suggestion Error: $e");
    }
  }

  String _detectCategory(String query) {
    String lower = query.toLowerCase();
<<<<<<< HEAD
    if (lower.contains('restaurant') ||
        lower.contains('food') ||
        lower.contains('cafe')) return 'restaurant';
    if (lower.contains('school') || lower.contains('college')) return 'school';
    if (lower.contains('hospital') || lower.contains('clinic'))
      return 'hospital';
    if (lower.contains('mall') || lower.contains('shopping')) return 'mall';
    if (lower.contains('park') || lower.contains('garden')) return 'park';
    if (lower.contains('cinema') || lower.contains('movie'))
      return 'entertainment';
    return 'generic';
  }

  String _getCategoryEmoji(String category) =>
      _categoryEmojis[category] ?? '📍';

  String _getCategoryFromName(String displayName) {
    String lower = displayName.toLowerCase();
    if (lower.contains('restaurant') || lower.contains('cafe'))
      return 'restaurant';
    if (lower.contains('school') || lower.contains('college')) return 'school';
    if (lower.contains('hospital') || lower.contains('clinic'))
      return 'hospital';
    if (lower.contains('mall') || lower.contains('shopping')) return 'mall';
    if (lower.contains('park') || lower.contains('garden')) return 'park';
    if (lower.contains('cinema') || lower.contains('movie'))
      return 'entertainment';
=======
    if (lower.contains('restaurant') || lower.contains('food') || lower.contains('cafe')) return 'restaurant';
    if (lower.contains('school') || lower.contains('college')) return 'school';
    if (lower.contains('hospital') || lower.contains('clinic')) return 'hospital';
    if (lower.contains('mall') || lower.contains('shopping')) return 'mall';
    if (lower.contains('park') || lower.contains('garden')) return 'park';
    if (lower.contains('cinema') || lower.contains('movie')) return 'entertainment';
    return 'generic';
  }

  String _getCategoryEmoji(String category) => _categoryEmojis[category] ?? '📍';

  String _getCategoryFromName(String displayName) {
    String lower = displayName.toLowerCase();
    if (lower.contains('restaurant') || lower.contains('cafe')) return 'restaurant';
    if (lower.contains('school') || lower.contains('college')) return 'school';
    if (lower.contains('hospital') || lower.contains('clinic')) return 'hospital';
    if (lower.contains('mall') || lower.contains('shopping')) return 'mall';
    if (lower.contains('park') || lower.contains('garden')) return 'park';
    if (lower.contains('cinema') || lower.contains('movie')) return 'entertainment';
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    return 'generic';
  }

  void selectDestination(Map<String, dynamic> locationData) async {
    try {
      double lat = double.parse(locationData['lat'].toString());
      double lon = double.parse(locationData['lon'].toString());
      String fullName = locationData['display_name'] ?? '';
      String shortName = fullName.split(',')[0].trim();
      String category = _getCategoryFromName(fullName);
      String emoji = _getCategoryEmoji(category);

      setState(() {
        endPoint = LatLng(lat, lon);
<<<<<<< HEAD
        destinationName = shortName.length < 3
            ? fullName.split(',').take(2).join(',').trim()
            : shortName;
=======
        destinationName = shortName.length < 3 ? fullName.split(',').take(2).join(',').trim() : shortName;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        destinationFullAddress = fullName;
        destinationType = emoji;
        _searchController.text = shortName;
        showSuggestions = false;
      });

      FocusScope.of(context).unfocus();
      _animatedMapMove(endPoint, 13.5);
      await fetchAllRoutes();
    } catch (e) {
      print("Select Destination Error: $e");
    }
  }

  // ─── FETCH ROUTES ───
  Future<void> fetchAllRoutes() async {
    if (_isRouteLoading) return;

    setState(() {
      isLoading = true;
      _isRouteLoading = true;
    });

    try {
<<<<<<< HEAD
      const String baseUrl =
          'https://api.openrouteservice.org/v2/directions/driving-car/geojson';
=======
      const String baseUrl = 'https://api.openrouteservice.org/v2/directions/driving-car/geojson';
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

      // ROUTE A: SHORTEST
      try {
        final resA = await http.post(
          Uri.parse(baseUrl),
<<<<<<< HEAD
          headers: {
            'Authorization': _orsApiKey,
            'Content-Type': 'application/json'
          },
=======
          headers: {'Authorization': _orsApiKey, 'Content-Type': 'application/json'},
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          body: json.encode({
            "coordinates": [
              [startPoint.longitude, startPoint.latitude],
              [endPoint.longitude, endPoint.latitude],
            ],
            "preference": "shortest",
          }),
        );
        if (resA.statusCode == 200) {
          final data = json.decode(resA.body);
          if (data['features'] != null && data['features'].isNotEmpty) {
            final feature = data['features'][0];
            routeA = _parseCoordinates(feature['geometry']['coordinates']);
            distanceA = feature['properties']['summary']['distance'] / 1000.0;
            timeA = _calculateTime(distanceA, 35.0);
            safetyA = _calculateSafetyScore(routeA, 'shortest');
            routeADesc = _getRouteDescription(routeA);
          }
        }
      } catch (e) {
        routeA = _generateFallbackRoute(startPoint, endPoint, 0.002);
        distanceA = _calculateDistance(routeA);
        timeA = _calculateTime(distanceA, 35.0);
        safetyA = 60;
        routeADesc = "Shortest path";
      }

      // ROUTE B: FASTEST
      try {
        final resB = await http.post(
          Uri.parse(baseUrl),
<<<<<<< HEAD
          headers: {
            'Authorization': _orsApiKey,
            'Content-Type': 'application/json'
          },
=======
          headers: {'Authorization': _orsApiKey, 'Content-Type': 'application/json'},
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          body: json.encode({
            "coordinates": [
              [startPoint.longitude, startPoint.latitude],
              [endPoint.longitude, endPoint.latitude],
            ],
            "preference": "fastest",
          }),
        );
        if (resB.statusCode == 200) {
          final data = json.decode(resB.body);
          if (data['features'] != null && data['features'].isNotEmpty) {
            final feature = data['features'][0];
            routeB = _parseCoordinates(feature['geometry']['coordinates']);
            distanceB = feature['properties']['summary']['distance'] / 1000.0;
            timeB = _calculateTime(distanceB, 35.0);
            safetyB = _calculateSafetyScore(routeB, 'fastest');
            routeBDesc = _getRouteDescription(routeB);
          }
        }
      } catch (e) {
        routeB = _generateFallbackRoute(startPoint, endPoint, 0.006);
        distanceB = _calculateDistance(routeB);
        timeB = _calculateTime(distanceB, 35.0);
        safetyB = 70;
        routeBDesc = "Fastest route";
      }

      // ROUTE C: SAFEST
      try {
        final resC = await http.post(
          Uri.parse(baseUrl),
<<<<<<< HEAD
          headers: {
            'Authorization': _orsApiKey,
            'Content-Type': 'application/json'
          },
=======
          headers: {'Authorization': _orsApiKey, 'Content-Type': 'application/json'},
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          body: json.encode({
            "coordinates": [
              [startPoint.longitude, startPoint.latitude],
              [endPoint.longitude, endPoint.latitude],
            ],
            "preference": "recommended",
          }),
        );
        if (resC.statusCode == 200) {
          final data = json.decode(resC.body);
          if (data['features'] != null && data['features'].isNotEmpty) {
            final feature = data['features'][0];
            routeC = _parseCoordinates(feature['geometry']['coordinates']);
            distanceC = feature['properties']['summary']['distance'] / 1000.0;
            timeC = _calculateTime(distanceC, 35.0);
            safetyC = _calculateSafetyScore(routeC, 'safest');
            routeCDesc = _getRouteDescription(routeC);
          }
        }
      } catch (e) {
        routeC = _generateFallbackRoute(startPoint, endPoint, 0.012);
        distanceC = _calculateDistance(routeC);
        timeC = _calculateTime(distanceC, 35.0);
        safetyC = 92;
        routeCDesc = "Safest route ⭐";
      }

      _selectedRoute = 2;
    } catch (e) {
      _generateFallbackRoutes();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
        _isRouteLoading = false;
      });
    }
  }

  void _generateFallbackRoutes() {
    routeA = _generateFallbackRoute(startPoint, endPoint, 0.002);
    routeB = _generateFallbackRoute(startPoint, endPoint, 0.006);
    routeC = _generateFallbackRoute(startPoint, endPoint, 0.012);

    distanceA = _calculateDistance(routeA);
    distanceB = _calculateDistance(routeB);
    distanceC = _calculateDistance(routeC);

    timeA = _calculateTime(distanceA, 35.0);
    timeB = _calculateTime(distanceB, 35.0);
    timeC = _calculateTime(distanceC, 35.0);

    safetyA = 60;
    safetyB = 70;
    safetyC = 92;

    routeADesc = "Shortest path";
    routeBDesc = "Fastest route";
    routeCDesc = "Safest route ⭐";
    _selectedRoute = 2;
  }

  List<LatLng> _generateFallbackRoute(LatLng start, LatLng end, double offset) {
    List<LatLng> route = [];
    for (int i = 0; i <= 10; i++) {
      double t = i / 10;
      double lat = start.latitude + (end.latitude - start.latitude) * t;
      double lng = start.longitude + (end.longitude - start.longitude) * t;
      double curveFactor = 1 - (2 * t - 1) * (2 * t - 1);
      lat += offset * curveFactor * 0.5;
      lng += offset * curveFactor;
      route.add(LatLng(lat, lng));
    }
    return route;
  }

  double _calculateDistance(List<LatLng> route) {
    if (route.length < 2) return 0.0;
    double total = 0.0;
    for (int i = 0; i < route.length - 1; i++) {
      total += Geolocator.distanceBetween(
        route[i].latitude,
        route[i].longitude,
        route[i + 1].latitude,
        route[i + 1].longitude,
      );
    }
    return total / 1000.0;
  }

  List<LatLng> _parseCoordinates(List coordinatesRaw) {
<<<<<<< HEAD
    return coordinatesRaw
        .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
        .toList();
=======
    return coordinatesRaw.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  }

  String _calculateTime(double distanceKm, double speedKmh) {
    if (distanceKm <= 0) return "--";
    int minutes = ((distanceKm / speedKmh) * 60).round();
    if (minutes < 1) return "1 min";
    if (minutes > 60) return "${minutes ~/ 60}h ${minutes % 60}m";
    return "$minutes min";
  }

  // ─── SAFETY SCORE ───
  int _calculateSafetyScore(List<LatLng> route, String routeType) {
    int score = 100;
    int dangerZones = 0;

    for (var point in route) {
      for (var zone in unsafeZones) {
        double dist = Geolocator.distanceBetween(
          point.latitude,
          point.longitude,
          zone['center'].latitude,
          zone['center'].longitude,
        );
        if (dist < zone['radiusKm'] * 1000) {
          dangerZones++;
          if (zone['crimeRate'] == 'High') {
            score -= 12;
<<<<<<< HEAD
          } else if (zone['crimeRate'] == 'Medium')
            score -= 6;
          else if (zone['crimeRate'] == 'Low') score -= 2;
          if (zone['lighting'] == 'Poor') {
            score -= 8;
          } else if (zone['lighting'] == 'Moderate')
            score -= 4;
=======
          } else if (zone['crimeRate'] == 'Medium') score -= 6;
          else if (zone['crimeRate'] == 'Low') score -= 2;
          if (zone['lighting'] == 'Poor') {
            score -= 8;
          } else if (zone['lighting'] == 'Moderate') score -= 4;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          else if (zone['lighting'] == 'Excellent') score -= 1;
          score -= ((zone['incidents'] ?? 0) as num) ~/ 20;
        }
      }
    }

    int hour = DateTime.now().hour;
    if (hour < 6 || hour > 19) score -= 10;
    if (routeType == 'safest') score += 5;
    if (dangerZones == 0) score += 10;
    return score.clamp(0, 100);
  }

  String _getRouteDescription(List<LatLng> route) {
    int dangerZones = 0;
    for (var point in route) {
      for (var zone in unsafeZones) {
        double dist = Geolocator.distanceBetween(
          point.latitude,
          point.longitude,
          zone['center'].latitude,
          zone['center'].longitude,
        );
        if (dist < zone['radiusKm'] * 1000) {
          dangerZones++;
          break;
        }
      }
    }
    if (dangerZones == 0) return "🟢 No danger zones";
    if (dangerZones < 3) return "🟡 $dangerZones caution zones";
    return "🔴 $dangerZones risk zones";
  }

  String _formatAddress(String displayName) {
    List<String> parts = displayName.split(',');
<<<<<<< HEAD
    return parts.length >= 2
        ? "${parts[0].trim()} • ${parts[1].trim()}"
        : displayName;
=======
    return parts.length >= 2 ? "${parts[0].trim()} • ${parts[1].trim()}" : displayName;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  }

  Color _getSafetyColor(int safety) {
    if (safety >= 80) return const Color(0xFF00C896);
    if (safety >= 60) return const Color(0xFFFFB347);
    return const Color(0xFFFF453A);
  }

  // ─── AI SAFETY MESSAGE ───
  String _getAISafetyMessage(int safetyScore) {
    if (safetyScore >= 80) {
      return '✅ This route is very safe. Well-lit areas with low crime rate. Recommended for women.';
    } else if (safetyScore >= 60) {
      return '⚡ Moderate safety. Some areas may have reduced lighting. Stay alert.';
    } else if (safetyScore >= 40) {
      return '⚠️ Caution advised. Consider an alternative safer route.';
    } else {
      return '🚨 High risk route. Please consider taking a different path or using a trusted companion.';
    }
  }

  // ─── SMART MONITORING ───
  void _startMonitoring() {
    _isArrivalAlertSent = false;
    _isEmergencyTriggered = false;

<<<<<<< HEAD
    String timeStr = _selectedRoute == 0
        ? timeA
        : _selectedRoute == 1
            ? timeB
            : timeC;
=======
    String timeStr = _selectedRoute == 0 ? timeA : _selectedRoute == 1 ? timeB : timeC;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    _estimatedArrivalMinutes = int.tryParse(timeStr.split(' ')[0]) ?? 30;

    if (timeStr.contains('h')) {
      final parts = timeStr.split(' ');
      int hours = 0, minutes = 0;
      for (var part in parts) {
<<<<<<< HEAD
        if (part.contains('h'))
          hours = int.tryParse(part.replaceAll('h', '')) ?? 0;
        if (part.contains('m'))
          minutes = int.tryParse(part.replaceAll('m', '')) ?? 0;
=======
        if (part.contains('h')) hours = int.tryParse(part.replaceAll('h', '')) ?? 0;
        if (part.contains('m')) minutes = int.tryParse(part.replaceAll('m', '')) ?? 0;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
      }
      _estimatedArrivalMinutes = hours * 60 + minutes;
    }

    _monitoringTimer?.cancel();
<<<<<<< HEAD
    _monitoringTimer =
        Timer.periodic(const Duration(seconds: 30), (timer) async {
=======
    _monitoringTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
      await _checkTripStatus();
    });

    int checkDelay = (_estimatedArrivalMinutes * 60) + 300;
    _arrivalCheckTimer?.cancel();
    _arrivalCheckTimer = Timer(Duration(seconds: checkDelay), () async {
      await _checkArrival();
    });
  }

  Future<void> _checkTripStatus() async {
    if (!_isTripActive || _tripId.isEmpty) return;
    try {
      Position position = await Geolocator.getCurrentPosition();
      double distanceToDest = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            endPoint.latitude,
            endPoint.longitude,
          ) /
          1000.0;

<<<<<<< HEAD
      await TripService.updateLocation(
          _tripId, position.latitude, position.longitude);

      // 🆕 local rolling history for stop detection
      _locationHistory.add({
        'lat': position.latitude,
        'lng': position.longitude,
        'time': DateTime.now(),
      });
      if (_locationHistory.length > 20) _locationHistory.removeAt(0);

      // 🆕 PHASE 1: Unusual Stop Detection
      if (!_unusualStopPopupShown &&
          SafetyJourneyAnalyzer.isUnusualStop(_locationHistory)) {
        _unusualStopPopupShown = true;
        await TripService.addTimelineEvent(_tripId, 'Unusual Stop Detected');
        _showUnusualStopPopup();
      }

      // 🆕 PHASE 2: Wrong Route Detection
      final plannedRoute = _selectedRoute == 0
          ? routeA
          : _selectedRoute == 1
              ? routeB
              : routeC;
      final plannedRoutePoints = plannedRoute
          .map((p) => {'lat': p.latitude, 'lng': p.longitude})
          .toList();

      final offRoute = SafetyJourneyAnalyzer.isOffRoute(
        position.latitude,
        position.longitude,
        plannedRoutePoints,
      );

      if (offRoute && !_offRoutePopupShown) {
        _offRoutePopupShown = true;
        await TripService.setOffRoute(_tripId, true);
        await TripService.addTimelineEvent(_tripId, 'Route Changed');
        _showOffRoutePopup();
      } else if (!offRoute && _offRoutePopupShown) {
        _offRoutePopupShown = false;
        await TripService.setOffRoute(_tripId, false);
      }

      if (distanceToDest < 0.1 && !_isArrivalAlertSent) {
        _isArrivalAlertSent = true;
        await TripService.addTimelineEvent(_tripId, 'Destination Reached');
=======
      await TripService.updateLocation(_tripId, position.latitude, position.longitude);

      if (distanceToDest < 0.1 && !_isArrivalAlertSent) {
        _isArrivalAlertSent = true;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        _showSnackBar("✅ You have arrived at your destination!");
        _stopMonitoring();
      }
    } catch (e) {
      print('❌ Status check error: $e');
    }
  }

  Future<void> _checkArrival() async {
    if (!_isTripActive || _isArrivalAlertSent || _isEmergencyTriggered) return;
    try {
      Position position = await Geolocator.getCurrentPosition();
      double distanceToDest = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            endPoint.latitude,
            endPoint.longitude,
          ) /
          1000.0;

      if (distanceToDest > 0.5) {
        _triggerEmergencyAlert();
      } else {
        _isArrivalAlertSent = true;
        _showSnackBar("✅ You have arrived safely!");
        _stopMonitoring();
      }
    } catch (e) {
      _triggerEmergencyAlert();
    }
  }

  void _triggerEmergencyAlert() {
    if (_isEmergencyTriggered) return;
    _isEmergencyTriggered = true;
    _stopMonitoring();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_rounded, color: Colors.white, size: 30),
            const SizedBox(width: 10),
            Text('🚨 EMERGENCY ALERT',
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('User has not reached destination within expected time!',
<<<<<<< HEAD
                style:
                    GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
=======
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📍 Destination: $destinationName',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('⏱️ Expected Time: $_estimatedArrivalMinutes min',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('🚨 Emergency Contacts: ${_emergencyContacts.length}',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _endTrip();
            },
            child: Text('I\'m Safe',
                style: GoogleFonts.poppins(
                    color: Colors.white70, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _callEmergencyContacts();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white),
            icon: const Icon(Icons.call_rounded),
            label: Text('Call Emergency',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    _sendEmergencyAlert();
  }

<<<<<<< HEAD
  // 🆕 UNUSUAL STOP POPUP (Phase 1)
  void _showUnusualStopPopup() {
    if (!mounted) return;
    bool responded = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.orange, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Unusual Stop Detected',
                  style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
        content: Text(
          'You have not moved for 5 minutes.\n\nEverything Okay?',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () {
              responded = true;
              _stopResponseTimer?.cancel();
              _unusualStopPopupShown =
                  false; // agar phir se ruke to dubara trigger ho sake
              Navigator.pop(context);
            },
            child: Text('YES',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold, color: Colors.green)),
          ),
          ElevatedButton(
            onPressed: () {
              responded = true;
              _stopResponseTimer?.cancel();
              Navigator.pop(context);
              _triggerEmergencyAlert();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text('HELP',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    // 30 sec tak koi response nahi -> Guardian Alert
    _stopResponseTimer?.cancel();
    _stopResponseTimer = Timer(const Duration(seconds: 30), () {
      if (!responded && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _triggerEmergencyAlert();
      }
    });
  }

  // 🆕 WRONG ROUTE POPUP (Phase 2)
  void _showOffRoutePopup() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.alt_route_rounded, color: Colors.orange, size: 28),
            const SizedBox(width: 10),
            Text('Route Changed',
                style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Text(
          'You left your planned route.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  Future<void> _sendEmergencyAlert() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('emergency_events').add({
        'userId': user?.uid ?? 'anonymous',
        'userName': user?.displayName ?? 'User',
        'destination': destinationName,
        'tripId': _tripId,
        'message': 'User did not reach destination within expected time!',
        'resolved': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
      if (_emergencyContacts.isNotEmpty) {
        _notifyEmergencyContacts();
      }
    } catch (e) {
      print('❌ Send emergency alert error: $e');
    }
  }

  void _notifyEmergencyContacts() {
    String message = '''
🚨 EMERGENCY ALERT - She Shield 🚨

User: ${FirebaseAuth.instance.currentUser?.displayName ?? 'User'}
Destination: $destinationName
Expected Arrival: $_estimatedArrivalMinutes min

⚠️ User has not reached destination within expected time!
Please check on them immediately.

📱 App: She Shield - Women Safety App
''';

    Share.share(message);

    if (_emergencyContacts.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('📞 Emergency Contacts',
              style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _emergencyContacts.map((contact) {
              return ListTile(
                leading: const Icon(Icons.person_rounded, color: Colors.red),
                title: Text(contact['name'] ?? 'Unknown'),
                subtitle: Text(contact['phone'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.call_rounded, color: Colors.green),
                  onPressed: () => _makePhoneCall(contact['phone'] ?? ''),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(callUri)) {
        await launchUrl(callUri);
      }
    } catch (e) {
      _showSnackBar('Failed to make call');
    }
  }

  void _callEmergencyContacts() {
    if (_emergencyContacts.isEmpty) {
      _showSnackBar('No emergency contacts found!');
      return;
    }
    _makePhoneCall(_emergencyContacts.first['phone'] ?? '');
  }

  void _stopMonitoring() {
    _monitoringTimer?.cancel();
    _arrivalCheckTimer?.cancel();
    _monitoringTimer = null;
    _arrivalCheckTimer = null;
  }

<<<<<<< HEAD
// ─── GUARDIAN TRACKING ───
=======
  // ─── GUARDIAN TRACKING ───
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  Future<void> _startTrip() async {
    if (_isTripActive) {
      _showSnackBar("Trip already in progress!");
      return;
    }
<<<<<<< HEAD

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    if (destinationName == "Select Destination") {
      _showSnackBar("Please select a destination first!");
      return;
    }

    setState(() {
      _isTripActive = true;
      _isRouteLoading = true;
    });

<<<<<<< HEAD
    // 🆕 Reset journey state
    _locationHistory.clear();
    _unusualStopPopupShown = false;
    _offRoutePopupShown = false;

    try {
      final routeType = _selectedRoute == 0
          ? 'shortest'
          : _selectedRoute == 1
              ? 'fastest'
              : 'safest';

      final routeData = {
        'distance': _selectedRoute == 0
            ? distanceA
            : _selectedRoute == 1
                ? distanceB
                : distanceC,
        'time': _selectedRoute == 0
            ? timeA
            : _selectedRoute == 1
                ? timeB
                : timeC,
        'safety': _selectedRoute == 0
            ? safetyA
            : _selectedRoute == 1
                ? safetyB
                : safetyC,
      };

      // ✅ Start Trip
      final result = await TripService.startTrip(
=======
    try {
      final user = FirebaseAuth.instance.currentUser;
      final routeType = _selectedRoute == 0 ? 'shortest' : _selectedRoute == 1 ? 'fastest' : 'safest';
      final routeData = {
        'distance': _selectedRoute == 0 ? distanceA : _selectedRoute == 1 ? distanceB : distanceC,
        'time': _selectedRoute == 0 ? timeA : _selectedRoute == 1 ? timeB : timeC,
        'safety': _selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC,
      };

      final tripId = await TripService.startTrip(
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        destination: destinationName,
        startLat: startPoint.latitude,
        startLng: startPoint.longitude,
        endLat: endPoint.latitude,
        endLng: endPoint.longitude,
        routeType: routeType,
        routeData: routeData,
        guardians: _guardians,
<<<<<<< HEAD
        estimatedDurationMinutes: _estimatedArrivalMinutesFromSelectedRoute(),
      );

      final String tripId = result['tripId'] as String;
      final String journeyOTP = result['journeyOTP'] as String;

      setState(() {
        _tripId = tripId;
        _journeyOTP = journeyOTP;
=======
      );

      setState(() {
        _tripId = tripId;
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        _isRouteLoading = false;
      });

      _startMonitoring();
<<<<<<< HEAD

      // Share dialog
      _showTripShareDialog();
    } catch (e) {
      print("Start trip error: $e");

=======
      _showTripShareDialog();
    } catch (e) {
      print("Start trip error: $e");
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
      setState(() {
        _isTripActive = false;
        _isRouteLoading = false;
      });
<<<<<<< HEAD

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
      _showSnackBar("Failed to start trip: $e");
    }
  }

<<<<<<< HEAD
  // 🆕 helper: parse "X min" / "Xh Ym" time string into minutes (used for estimatedDurationMinutes)
  int _estimatedArrivalMinutesFromSelectedRoute() {
    String timeStr = _selectedRoute == 0
        ? timeA
        : _selectedRoute == 1
            ? timeB
            : timeC;
    int minutes = int.tryParse(timeStr.split(' ')[0]) ?? 20;
    if (timeStr.contains('h')) {
      final parts = timeStr.split(' ');
      int hours = 0, mins = 0;
      for (var part in parts) {
        if (part.contains('h'))
          hours = int.tryParse(part.replaceAll('h', '')) ?? 0;
        if (part.contains('m'))
          mins = int.tryParse(part.replaceAll('m', '')) ?? 0;
      }
      minutes = hours * 60 + mins;
    }
    return minutes;
  }

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  void _showTripShareDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
<<<<<<< HEAD
                Icon(Icons.share_location_rounded,
                    color: primaryPink, size: 28),
                const SizedBox(width: 12),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 18, bottom: 18),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryPink.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryPink),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.password_rounded,
                        size: 34,
                        color: Colors.deepPurple,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Journey Tracking Code",
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SelectableText(
                        _journeyOTP,
                        style: const TextStyle(
                          fontSize: 32,
                          letterSpacing: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "Share this code with your family.\nThey can track your live location using this code.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                    ],
                  ),
                ),
=======
                Icon(Icons.share_location_rounded, color: primaryPink, size: 28),
                const SizedBox(width: 12),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                Text("Share Your Trip",
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor)),
              ],
            ),
            const SizedBox(height: 8),
            Text("Share your live location with family & friends",
                style: GoogleFonts.poppins(fontSize: 13, color: subTextColor)),
            const SizedBox(height: 20),
            _buildShareOption(Icons.chat_rounded, const Color(0xFF25D366),
                "Share via WhatsApp", () {
              Navigator.pop(context);
              Share.share(_generateTripMessage());
            }),
            const SizedBox(height: 10),
<<<<<<< HEAD
            _buildShareOption(
                Icons.sms_rounded, Colors.blue, "Share via Message", () {
=======
            _buildShareOption(Icons.sms_rounded, Colors.blue, "Share via Message", () {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
              Navigator.pop(context);
              Share.share(_generateTripMessage());
            }),
            const SizedBox(height: 10),
<<<<<<< HEAD
            _buildShareOption(
                Icons.email_rounded, Colors.red, "Share via Email", () {
=======
            _buildShareOption(Icons.email_rounded, Colors.red, "Share via Email", () {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
              Navigator.pop(context);
              Share.share(_generateTripMessage());
            }),
            const SizedBox(height: 10),
<<<<<<< HEAD
            _buildShareOption(
                Icons.link_rounded, Colors.purple, "Copy Trip Link", () {
=======
            _buildShareOption(Icons.link_rounded, Colors.purple, "Copy Trip Link", () {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
              Navigator.pop(context);
              Share.share(_generateTripMessage());
            }),
            const SizedBox(height: 10),
            if (_emergencyContacts.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
<<<<<<< HEAD
                    border:
                        Border.all(color: Colors.red.withValues(alpha: 0.2))),
                child: Row(
                  children: [
                    const Icon(Icons.shield_rounded,
                        color: Colors.red, size: 18),
=======
                    border: Border.all(color: Colors.red.withValues(alpha: 0.2))),
                child: Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: Colors.red, size: 18),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          '${_emergencyContacts.length} emergency contacts active',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.red[700],
                              fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                Navigator.pop(context);
                _endTrip();
              },
              icon: const Icon(Icons.stop_rounded),
              label: Text("End Trip",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildShareOption(
      IconData icon, Color color, String label, VoidCallback onTap) {
=======
  Widget _buildShareOption(IconData icon, Color color, String label, VoidCallback onTap) {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(
          children: [
            Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textColor))),
<<<<<<< HEAD
            Icon(Icons.arrow_forward_ios_rounded,
                color: subTextColor, size: 16),
=======
            Icon(Icons.arrow_forward_ios_rounded, color: subTextColor, size: 16),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          ],
        ),
      ),
    );
  }

  String _generateTripMessage() {
<<<<<<< HEAD
    String routeLabel = _selectedRoute == 0
        ? "Shortest"
        : _selectedRoute == 1
            ? "Fastest"
            : "Safest ⭐";

    double distance = _selectedRoute == 0
        ? distanceA
        : _selectedRoute == 1
            ? distanceB
            : distanceC;

    String time = _selectedRoute == 0
        ? timeA
        : _selectedRoute == 1
            ? timeB
            : timeC;

    int safety = _selectedRoute == 0
        ? safetyA
        : _selectedRoute == 1
            ? safetyB
            : safetyC;

    return """
🚗 She Shield - Live Journey

👤 User:
${FirebaseAuth.instance.currentUser?.displayName ?? "User"}

📍 Destination:
$destinationName

🛤 Route:
$routeLabel

📏 Distance:
${distance.toStringAsFixed(1)} km

⏱ Estimated Time:
$time

🛡 Safety Score:
$safety%

━━━━━━━━━━━━━━━━━━━━━━

🔐 Journey Tracking Code

$_journeyOTP

━━━━━━━━━━━━━━━━━━━━━━

📲 Open the She Shield App

➡ Tap "Track Journey"

➡ Enter the Tracking Code above

You will be able to see my LIVE location until my journey ends.

⚠ Please check on me if I'm delayed.
=======
    String routeLabel = _selectedRoute == 0 ? "Shortest" : _selectedRoute == 1 ? "Fastest" : "Safest ⭐";
    double distance = _selectedRoute == 0 ? distanceA : _selectedRoute == 1 ? distanceB : distanceC;
    String time = _selectedRoute == 0 ? timeA : _selectedRoute == 1 ? timeB : timeC;
    int safety = _selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC;

    return """
🚗 She Shield - Live Trip Tracking

📍 Destination: $destinationName
🛤️ Route: $routeLabel
📏 Distance: ${distance.toStringAsFixed(1)} km
⏱️ Estimated Time: $time
🛡️ Safety Score: $safety%

🔴 Live Tracking Active
📱 App: She Shield - Women Safety App

⚠️ Please check on me if I'm delayed!
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
""";
  }

  Future<void> _endTrip() async {
<<<<<<< HEAD
    final endedTripId = _tripId; // 🆕 save before it gets cleared

    if (_tripId.isNotEmpty) {
      // 🆕 Calculate final journey safety score before ending
      final report = SafetyJourneyAnalyzer.calculateSafetyScore(
        distanceOk:
            true, // trip distance stayed within expected range (basic default)
        routeOk: !_offRoutePopupShown,
        onTime: !_isEmergencyTriggered,
        noUnusualStops: !_unusualStopPopupShown,
      );
      await TripService.saveSafetyReport(_tripId, report);
      await TripService.endTrip(_tripId);
    }
    _stopMonitoring();
    _stopResponseTimer?.cancel();
=======
    if (_tripId.isNotEmpty) {
      await TripService.endTrip(_tripId);
    }
    _stopMonitoring();
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
    setState(() {
      _isTripActive = false;
      _tripId = "";
      _isArrivalAlertSent = false;
      _isEmergencyTriggered = false;
    });
    _showSnackBar("Trip ended successfully!");
<<<<<<< HEAD

    // 🆕 Navigate to Trip Summary (Timeline + Safety Score)
    if (endedTripId.isNotEmpty && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TripSummaryScreen(tripId: endedTripId),
        ),
      );
    }
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: primaryPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ─── BUILD ───
  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: startPoint,
              initialZoom: 13.0,
              onTap: (_, __) => FocusScope.of(context).unfocus(),
            ),
            children: [
              TileLayer(
                urlTemplate: _mapTileUrl,
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.sheshield',
                tileProvider: NetworkTileProvider(),
              ),
              CircleLayer(
                circles: unsafeZones
                    .map((zone) => CircleMarker(
                          point: zone['center'],
<<<<<<< HEAD
                          color: isDark
                              ? Colors.red.withValues(alpha: 0.2)
                              : Colors.red.withValues(alpha: 0.1),
                          borderColor: isDark
                              ? Colors.redAccent.withValues(alpha: 0.4)
                              : Colors.redAccent.withValues(alpha: 0.25),
=======
                          color: isDark ? Colors.red.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.1),
                          borderColor: isDark ? Colors.redAccent.withValues(alpha: 0.4) : Colors.redAccent.withValues(alpha: 0.25),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                          borderStrokeWidth: 1.5,
                          useRadiusInMeter: true,
                          radius: zone['radiusKm'] * 1000,
                        ))
                    .toList(),
              ),
              if (!isLoading && !_isRouteLoading) ...[
                if (routeA.isNotEmpty)
                  PolylineLayer(polylines: [
                    Polyline(
                        points: routeA,
                        color: _selectedRoute == 0
                            ? const Color(0xFFFF6B35)
                            : const Color(0xFFFF6B35).withValues(alpha: 0.25),
                        strokeWidth: _selectedRoute == 0 ? 5 : 2,
                        strokeCap: StrokeCap.round),
                  ]),
                if (routeB.isNotEmpty)
                  PolylineLayer(polylines: [
                    Polyline(
                        points: routeB,
                        color: _selectedRoute == 1
                            ? const Color(0xFF4A90FF)
                            : const Color(0xFF4A90FF).withValues(alpha: 0.25),
                        strokeWidth: _selectedRoute == 1 ? 5 : 2,
                        strokeCap: StrokeCap.round),
                  ]),
                if (routeC.isNotEmpty)
                  PolylineLayer(polylines: [
                    Polyline(
                        points: routeC,
                        color: _selectedRoute == 2
                            ? const Color(0xFF00C896)
                            : const Color(0xFF00C896).withValues(alpha: 0.25),
                        strokeWidth: _selectedRoute == 2 ? 5 : 2,
                        strokeCap: StrokeCap.round),
                  ]),
              ],
              MarkerLayer(
                markers: [
                  Marker(
                    point: startPoint,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          primaryPink,
                          primaryPink.withValues(alpha: 0.7)
                        ]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: primaryPink.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 2)
                        ],
                      ),
<<<<<<< HEAD
                      child: const Icon(Icons.my_location,
                          color: Colors.white, size: 16),
=======
                      child: const Icon(Icons.my_location, color: Colors.white, size: 16),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                    ),
                  ),
                  Marker(
                    point: endPoint,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          const Color(0xFFFFB347),
                          const Color(0xFFFFB347).withValues(alpha: 0.7)
                        ]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
<<<<<<< HEAD
                              color: const Color(0xFFFFB347)
                                  .withValues(alpha: 0.4),
=======
                              color: const Color(0xFFFFB347).withValues(alpha: 0.4),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                              blurRadius: 12,
                              spreadRadius: 2)
                        ],
                      ),
<<<<<<< HEAD
                      child: const Icon(Icons.flag_rounded,
                          color: Colors.white, size: 16),
=======
                      child: const Icon(Icons.flag_rounded, color: Colors.white, size: 16),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Search Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
<<<<<<< HEAD
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.4)
                              : Colors.black.withValues(alpha: 0.07),
=======
                          color: isDark ? Colors.black.withValues(alpha: 0.4) : Colors.black.withValues(alpha: 0.07),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                          blurRadius: 20)
                    ],
                  ),
                  child: Padding(
<<<<<<< HEAD
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded,
                            color: primaryPink, size: 22),
=======
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: primaryPink, size: 22),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: GoogleFonts.poppins(
                                color: textColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              hintText: 'Search restaurants, cafes, malls...',
                              hintStyle: GoogleFonts.poppins(
                                  color: subTextColor, fontSize: 14),
                              border: InputBorder.none,
                            ),
                            onChanged: fetchSearchSuggestions,
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
<<<<<<< HEAD
                            icon: Icon(Icons.clear_rounded,
                                color: subTextColor, size: 20),
=======
                            icon: Icon(Icons.clear_rounded, color: subTextColor, size: 20),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            onPressed: () {
                              _searchController.clear();
                              setState(() => showSuggestions = false);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                if (showSuggestions && searchSuggestions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 280),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
<<<<<<< HEAD
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.4)
                                : Colors.black.withValues(alpha: 0.1),
=======
                            color: isDark ? Colors.black.withValues(alpha: 0.4) : Colors.black.withValues(alpha: 0.1),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            blurRadius: 15)
                      ],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: searchSuggestions.length,
<<<<<<< HEAD
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: borderColor),
=======
                      separatorBuilder: (_, __) => Divider(height: 1, color: borderColor),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                      itemBuilder: (context, index) {
                        final item = searchSuggestions[index];
                        final fullName = item['display_name'] ?? '';
                        final parts = fullName.split(',');
                        final mainName = parts[0].trim();
<<<<<<< HEAD
                        final areaName =
                            parts.length > 1 ? parts[1].trim() : '';
=======
                        final areaName = parts.length > 1 ? parts[1].trim() : '';
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        final category = _getCategoryFromName(fullName);
                        final emoji = _getCategoryEmoji(category);

                        return ListTile(
                          dense: true,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: primaryPink.withValues(alpha: 0.1),
                                shape: BoxShape.circle),
<<<<<<< HEAD
                            child: Text(emoji,
                                style: const TextStyle(fontSize: 18)),
=======
                            child: Text(emoji, style: const TextStyle(fontSize: 18)),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                          ),
                          title: Text(mainName,
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: textColor)),
<<<<<<< HEAD
                          subtitle: Text(
                              areaName.isNotEmpty ? areaName : '📍 Karachi',
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: subTextColor)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
=======
                          subtitle: Text(areaName.isNotEmpty ? areaName : '📍 Karachi',
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: subTextColor)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            decoration: BoxDecoration(
                                color: primaryPink.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8)),
                            child: Text(category.toUpperCase(),
                                style: GoogleFonts.poppins(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                    color: primaryPink)),
                          ),
                          onTap: () => selectDestination(item),
                        );
                      },
                    ),
                  ),
                if (!showSuggestions && _nearbyPlaces.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    height: 56,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _nearbyPlaces.length,
                      itemBuilder: (context, index) {
                        final place = _nearbyPlaces[index];
<<<<<<< HEAD
                        final emoji =
                            _categoryEmojis[place['category']] ?? '📍';
=======
                        final emoji = _categoryEmojis[place['category']] ?? '📍';
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              endPoint = LatLng(place['lat'], place['lng']);
                              destinationName = place['name'] ?? '';
                              destinationType = emoji;
                              _searchController.text = place['name'] ?? '';
                              showSuggestions = false;
                            });
                            _animatedMapMove(endPoint, 13.5);
                            fetchAllRoutes();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
<<<<<<< HEAD
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
=======
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: borderColor),
                              boxShadow: [
                                BoxShadow(
<<<<<<< HEAD
                                    color: isDark
                                        ? Colors.black.withValues(alpha: 0.3)
                                        : Colors.black.withValues(alpha: 0.05),
=======
                                    color: isDark ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.05),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                    blurRadius: 8)
                              ],
                            ),
                            child: Row(
                              children: [
<<<<<<< HEAD
                                Text(emoji,
                                    style: const TextStyle(fontSize: 16)),
=======
                                Text(emoji, style: const TextStyle(fontSize: 16)),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                const SizedBox(width: 6),
                                Text(place['name'] ?? '',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: textColor)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Share Trip FAB
          Positioned(
            right: 16,
            bottom: 280,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _startTrip,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: _isTripActive
                              ? [Colors.green, Colors.green.shade700]
<<<<<<< HEAD
                              : [
                                  primaryPink,
                                  primaryPink.withValues(alpha: 0.7)
                                ]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: _isTripActive
                                ? Colors.green.withValues(alpha: 0.4)
                                : primaryPink.withValues(alpha: 0.4),
=======
                              : [primaryPink, primaryPink.withValues(alpha: 0.7)]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: _isTripActive ? Colors.green.withValues(alpha: 0.4) : primaryPink.withValues(alpha: 0.4),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            blurRadius: 15,
                            spreadRadius: 3)
                      ],
                    ),
                    child: Icon(
<<<<<<< HEAD
                        _isTripActive
                            ? Icons.share_location_rounded
                            : Icons.share_rounded,
=======
                        _isTripActive ? Icons.share_location_rounded : Icons.share_rounded,
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        color: Colors.white,
                        size: 28),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isTripActive ? "Trip Active" : "Share Trip",
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: _isTripActive ? Colors.green : subTextColor,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Bottom Route Selector WITH AI WIDGET
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
<<<<<<< HEAD
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: borderColor, width: 0.5)),
                boxShadow: [
                  BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.5)
                          : Colors.black.withValues(alpha: 0.08),
=======
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: borderColor, width: 0.5)),
                boxShadow: [
                  BoxShadow(
                      color: isDark ? Colors.black.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.08),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                      blurRadius: 24,
                      offset: const Offset(0, -4))
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                        child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                                color: subTextColor.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: primaryPink.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12)),
<<<<<<< HEAD
                          child: Text(destinationType,
                              style: const TextStyle(fontSize: 20)),
=======
                          child: Text(destinationType, style: const TextStyle(fontSize: 20)),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(destinationName,
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: textColor),
                                  overflow: TextOverflow.ellipsis),
                              Text(
                                destinationFullAddress.isNotEmpty
                                    ? _formatAddress(destinationFullAddress)
                                    : "📍 ${distanceA > 0 ? distanceA.toStringAsFixed(1) : '--'} km away",
                                style: GoogleFonts.poppins(
                                    fontSize: 10, color: subTextColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
<<<<<<< HEAD
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              _getSafetyColor(_selectedRoute == 0
                                  ? safetyA
                                  : _selectedRoute == 1
                                      ? safetyB
                                      : safetyC),
                              _getSafetyColor(_selectedRoute == 0
                                      ? safetyA
                                      : _selectedRoute == 1
                                          ? safetyB
                                          : safetyC)
=======
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC),
                              _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC)
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                  .withValues(alpha: 0.6)
                            ]),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
<<<<<<< HEAD
                              const Icon(Icons.shield_rounded,
                                  color: Colors.white, size: 14),
=======
                              const Icon(Icons.shield_rounded, color: Colors.white, size: 14),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                              const SizedBox(width: 4),
                              Text(
                                  "${_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC}%",
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildRouteCard(
                          index: 0,
                          color: const Color(0xFFFF6B35),
                          label: "Shortest",
                          distance: distanceA,
                          time: timeA,
                          safety: safetyA,
                          icon: Icons.route_rounded,
                          description: routeADesc,
                          isSelected: _selectedRoute == 0,
                        ),
                        const SizedBox(width: 8),
                        _buildRouteCard(
                          index: 1,
                          color: const Color(0xFF4A90FF),
                          label: "Fastest",
                          distance: distanceB,
                          time: timeB,
                          safety: safetyB,
                          icon: Icons.speed_rounded,
                          description: routeBDesc,
                          isSelected: _selectedRoute == 1,
                        ),
                        const SizedBox(width: 8),
                        _buildRouteCard(
                          index: 2,
                          color: const Color(0xFF00C896),
                          label: "Safest ⭐",
                          distance: distanceC,
                          time: timeC,
                          safety: safetyC,
                          icon: Icons.shield_rounded,
                          description: routeCDesc,
                          isSelected: _selectedRoute == 2,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
<<<<<<< HEAD
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
=======
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                      decoration: BoxDecoration(
                        color: _selectedRoute == 0
                            ? const Color(0xFFFF6B35).withValues(alpha: 0.08)
                            : _selectedRoute == 1
<<<<<<< HEAD
                                ? const Color(0xFF4A90FF)
                                    .withValues(alpha: 0.08)
                                : const Color(0xFF00C896)
                                    .withValues(alpha: 0.08),
=======
                                ? const Color(0xFF4A90FF).withValues(alpha: 0.08)
                                : const Color(0xFF00C896).withValues(alpha: 0.08),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _selectedRoute == 0
                                ? const Color(0xFFFF6B35).withValues(alpha: 0.2)
                                : _selectedRoute == 1
<<<<<<< HEAD
                                    ? const Color(0xFF4A90FF)
                                        .withValues(alpha: 0.2)
                                    : const Color(0xFF00C896)
                                        .withValues(alpha: 0.2)),
=======
                                    ? const Color(0xFF4A90FF).withValues(alpha: 0.2)
                                    : const Color(0xFF00C896).withValues(alpha: 0.2)),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: _selectedRoute == 0
                                  ? const Color(0xFFFF6B35)
                                  : _selectedRoute == 1
                                      ? const Color(0xFF4A90FF)
                                      : const Color(0xFF00C896),
                              size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
<<<<<<< HEAD
                              _selectedRoute == 0
                                  ? routeADesc
                                  : _selectedRoute == 1
                                      ? routeBDesc
                                      : routeCDesc,
=======
                              _selectedRoute == 0 ? routeADesc : _selectedRoute == 1 ? routeBDesc : routeCDesc,
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: textColor.withValues(alpha: 0.7)),
                            ),
                          ),
                        ],
                      ),
                    ),
<<<<<<< HEAD

=======
                    
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                    // ─── 🆕 AI RISK PREDICTOR WIDGET ───
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
<<<<<<< HEAD
                            _getSafetyColor(_selectedRoute == 0
                                    ? safetyA
                                    : _selectedRoute == 1
                                        ? safetyB
                                        : safetyC)
                                .withValues(alpha: 0.1),
                            _getSafetyColor(_selectedRoute == 0
                                    ? safetyA
                                    : _selectedRoute == 1
                                        ? safetyB
                                        : safetyC)
=======
                            _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC)
                                .withValues(alpha: 0.1),
                            _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC)
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                .withValues(alpha: 0.03),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
<<<<<<< HEAD
                          color: _getSafetyColor(_selectedRoute == 0
                                  ? safetyA
                                  : _selectedRoute == 1
                                      ? safetyB
                                      : safetyC)
=======
                          color: _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC)
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                              .withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.air_rounded,
<<<<<<< HEAD
                                color: _getSafetyColor(_selectedRoute == 0
                                    ? safetyA
                                    : _selectedRoute == 1
                                        ? safetyB
                                        : safetyC),
=======
                                color: _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'AI Safety Analysis',
                                style: GoogleFonts.spaceGrotesk(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: textColor,
                                ),
                              ),
                              const Spacer(),
                              Container(
<<<<<<< HEAD
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getSafetyColor(_selectedRoute == 0
                                          ? safetyA
                                          : _selectedRoute == 1
                                              ? safetyB
                                              : safetyC)
=======
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC)
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC}% Safe',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
<<<<<<< HEAD
                                    color: _getSafetyColor(_selectedRoute == 0
                                        ? safetyA
                                        : _selectedRoute == 1
                                            ? safetyB
                                            : safetyC),
=======
                                    color: _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
<<<<<<< HEAD
                            _getAISafetyMessage(_selectedRoute == 0
                                ? safetyA
                                : _selectedRoute == 1
                                    ? safetyB
                                    : safetyC),
=======
                            _getAISafetyMessage(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: textColor.withValues(alpha: 0.7),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.shield_rounded,
<<<<<<< HEAD
                                color: _getSafetyColor(_selectedRoute == 0
                                    ? safetyA
                                    : _selectedRoute == 1
                                        ? safetyB
                                        : safetyC),
=======
                                color: _getSafetyColor(_selectedRoute == 0 ? safetyA : _selectedRoute == 1 ? safetyB : safetyC),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
<<<<<<< HEAD
                                _getRouteDescription(_selectedRoute == 0
                                    ? routeA
                                    : _selectedRoute == 1
                                        ? routeB
                                        : routeC),
=======
                                _getRouteDescription(_selectedRoute == 0 ? routeA : _selectedRoute == 1 ? routeB : routeC),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: textColor.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (_isTripActive)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.green.withValues(alpha: 0.2))),
                        child: Row(
                          children: [
<<<<<<< HEAD
                            const Icon(Icons.timer_rounded,
                                color: Colors.green, size: 14),
=======
                            const Icon(Icons.timer_rounded, color: Colors.green, size: 14),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                  'Trip Active • ETA: $_estimatedArrivalMinutes min',
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w500)),
                            ),
                            Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
<<<<<<< HEAD
                                          color: Colors.green
                                              .withValues(alpha: 0.4),
=======
                                          color: Colors.green.withValues(alpha: 0.4),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                                          blurRadius: 6)
                                    ])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          if (isLoading || _isRouteLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.4),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
<<<<<<< HEAD
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.5)
                                : Colors.black.withValues(alpha: 0.1),
=======
                            color: isDark ? Colors.black.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.1),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                            blurRadius: 30)
                      ]),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Color(0xFFFF4A73)),
                      const SizedBox(height: 12),
                      Text('Finding safest route...',
                          style: GoogleFonts.poppins(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text('Checking ${unsafeZones.length} risk zones',
                          style: GoogleFonts.poppins(
                              color: subTextColor, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── ROUTE CARD ───
  Widget _buildRouteCard({
    required int index,
    required Color color,
    required String label,
    required double distance,
    required String time,
    required int safety,
    required IconData icon,
    required String description,
    required bool isSelected,
  }) {
    final isDark = widget.isDark;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRoute = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
<<<<<<< HEAD
            color: isSelected
                ? color.withValues(alpha: isDark ? 0.2 : 0.12)
                : Colors.transparent,
=======
            color: isSelected ? color.withValues(alpha: isDark ? 0.2 : 0.12) : Colors.transparent,
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isSelected ? color : borderColor,
                width: isSelected ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 12),
                  const SizedBox(width: 4),
                  Text(label,
                      style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? color : subTextColor)),
                ],
              ),
              const SizedBox(height: 2),
              Text("${distance > 0 ? distance.toStringAsFixed(1) : '--'} km",
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : textColor)),
              Text("⏱ $time",
                  style: GoogleFonts.poppins(
                      fontSize: 9, color: isSelected ? color : subTextColor)),
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                    color: _getSafetyColor(safety)
                        .withValues(alpha: isDark ? 0.25 : 0.15),
                    borderRadius: BorderRadius.circular(4)),
                child: Text("$safety% Safe",
                    style: GoogleFonts.poppins(
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                        color: _getSafetyColor(safety))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapAnimationController?.dispose();
    _mapAnimationController = null;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    _arrivalCheckTimer?.cancel();
    _arrivalCheckTimer = null;
<<<<<<< HEAD
    _stopResponseTimer?.cancel(); // 🆕
    _stopResponseTimer = null; // 🆕
    _searchController.dispose();
    super.dispose();
  }
}
=======
    _searchController.dispose();
    super.dispose();
  }
}
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
