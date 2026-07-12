import 'package:cloud_firestore/cloud_firestore.dart';

class PlacesService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── GET TRENDING PLACES FROM DATABASE ───
  static Future<List<Map<String, dynamic>>> getTrendingPlaces() async {
    try {
      final snapshot = await _firestore
          .collection('places')
          .where('isTrending', isEqualTo: true)
          .orderBy('popularity', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'category': data['category'] ?? 'generic',
          'lat': data['latitude'] ?? 0.0,
          'lng': data['longitude'] ?? 0.0,
          'address': data['address'] ?? '',
          'isTrending': data['isTrending'] ?? false,
          'popularity': data['popularity'] ?? 0,
        };
      }).toList();
    } catch (e) {
      print('❌ Get places error: $e');
      return [];
    }
  }

  // ─── GET PLACES BY CATEGORY ───
  static Future<List<Map<String, dynamic>>> getPlacesByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection('places')
          .where('category', isEqualTo: category)
          .where('isTrending', isEqualTo: true)
          .orderBy('popularity', descending: true)
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'category': data['category'] ?? 'generic',
          'lat': data['latitude'] ?? 0.0,
          'lng': data['longitude'] ?? 0.0,
          'address': data['address'] ?? '',
          'isTrending': data['isTrending'] ?? false,
          'popularity': data['popularity'] ?? 0,
        };
      }).toList();
    } catch (e) {
      print('❌ Get places by category error: $e');
      return [];
    }
  }

  // ─── SEARCH PLACES ───
  static Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    try {
      final snapshot = await _firestore
          .collection('places')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'category': data['category'] ?? 'generic',
          'lat': data['latitude'] ?? 0.0,
          'lng': data['longitude'] ?? 0.0,
          'address': data['address'] ?? '',
          'isTrending': data['isTrending'] ?? false,
          'popularity': data['popularity'] ?? 0,
        };
      }).toList();
    } catch (e) {
      print('❌ Search places error: $e');
      return [];
    }
  }

  // ─── ADD PLACE (Admin) ───
  static Future<void> addPlace(Map<String, dynamic> place) async {
    try {
      await _firestore.collection('places').add({
        'name': place['name'],
        'category': place['category'],
        'latitude': place['lat'],
        'longitude': place['lng'],
        'address': place['address'] ?? '',
        'isTrending': place['isTrending'] ?? true,
        'popularity': place['popularity'] ?? 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Place added: ${place['name']}');
    } catch (e) {
      print('❌ Add place error: $e');
      rethrow;
    }
  }
}