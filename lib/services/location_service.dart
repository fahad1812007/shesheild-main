import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/emergency_models.dart';

class LocationService {
  // ─── PERMISSION ───
  static Future<bool> hasLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  // ─── GET CURRENT LOCATION ───
  static Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await hasLocationPermission();
      if (!hasPermission) {
        print('❌ Location permission denied');
        return null;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Location services disabled');
        return null;
      }

      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      );

      return await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } catch (e) {
      print('❌ Error getting location: $e');
      return null;
    }
  }

  // ─── GET ADDRESS FROM COORDINATES (Using reverse geocoding via API) ───
  static Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      // Try using OpenStreetMap Nominatim API (free, no API key needed)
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
        
        // Clean up address (remove extra commas)
        final cleanAddress = address
            .replaceAll(', Pakistan', '')
            .replaceAll(', Sindh', '')
            .replaceAll(', Karachi', '');
        
        return cleanAddress.isNotEmpty ? cleanAddress : 'Unknown location';
      }
      return 'Unknown location';
    } catch (e) {
      print('❌ Error getting address: $e');
      return 'Unknown location';
    }
  }

  // ─── GET LOCATION WITH ADDRESS ───
  static Future<UserLocation?> getCurrentLocationWithAddress() async {
    try {
      final position = await getCurrentLocation();
      if (position == null) return null;

      final address = await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('❌ Error getting location with address: $e');
      return null;
    }
  }

  // ─── CALCULATE DISTANCE ───
  static double calculateDistance(
    double lat1, double lng1,
    double lat2, double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }

  // ─── GET ADDRESS SUGGESTIONS ───
  static Future<List<Map<String, dynamic>>> getAddressSuggestions(String query) async {
    try {
      if (query.length < 3) return [];

      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=json&q=$query&limit=5&countrycodes=pk',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'SheShield App/1.0',
        },
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((item) {
          return {
            'name': item['display_name'] ?? '',
            'lat': double.parse(item['lat'] ?? '0'),
            'lng': double.parse(item['lon'] ?? '0'),
          };
        }).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error getting address suggestions: $e');
      return [];
    }
  }
}