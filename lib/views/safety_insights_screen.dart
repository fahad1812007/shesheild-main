import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/ai_service.dart';
import '../services/location_service.dart';

class SafetyInsightsScreen extends ConsumerStatefulWidget {
  final double? latitude;
  final double? longitude;

  const SafetyInsightsScreen({
    super.key,
    this.latitude,
    this.longitude,
  });

  @override
  ConsumerState<SafetyInsightsScreen> createState() =>
      _SafetyInsightsScreenState();
}

class _SafetyInsightsScreenState extends ConsumerState<SafetyInsightsScreen> {
  bool _isLoading = true;
  bool _isRefreshing = false;
  Map<String, dynamic> _insights = {};
  String _safetyTip = '';
  String _locationName = 'Fetching location...';

  List<Map<String, dynamic>> _unsafeZones = [];
  int _totalReports = 0;
  int _recentIncidents = 0;
  double _areaSafetyScore = 0.0;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _isRefreshing = false;
    });

    try {
      Position? position;
      if (widget.latitude != null && widget.longitude != null) {
        // Use provided location
        position = Position(
          latitude: widget.latitude!,
          longitude: widget.longitude!,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          headingAccuracy: 0,
          altitudeAccuracy: 0,
        );
      } else {
        position = await LocationService.getCurrentLocation();
      }

      if (position == null) {
        setState(() {
          _isLoading = false;
          _locationName = 'Location unavailable';
        });
        return;
      }

      final address = await LocationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      _locationName = address;

      await _loadUnsafeZones();
      await _loadReportsData();
      _areaSafetyScore = _calculateAreaSafetyScore(
        position.latitude,
        position.longitude,
      );

      final hour = DateTime.now().hour;
      final dayOfWeek = DateFormat('EEEE').format(DateTime.now());

      final riskData = await AIService.predictRouteRisk(
        startLat: position.latitude,
        startLng: position.longitude,
        endLat: position.latitude + 0.01,
        endLng: position.longitude + 0.01,
        hour: hour,
        dayOfWeek: dayOfWeek,
        unsafeZones: _unsafeZones,
      );

      final tip = await AIService.getSafetyTip('general');

      setState(() {
        _insights = riskData;
        _safetyTip = tip.isNotEmpty ? tip : _getFallbackTip();
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading insights: $e');
      setState(() {
        _isLoading = false;
        _insights = _getFallbackInsights();
        _safetyTip = _getFallbackTip();
      });
    }
  }

  Future<void> _loadUnsafeZones() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('unsafe_zones').get();

      if (snapshot.docs.isNotEmpty) {
        _unsafeZones = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'name': data['name'] ?? 'Unknown',
            'center': LatLngHelper(
              data['latitude'] ?? 24.8607,
              data['longitude'] ?? 67.0011,
            ),
            'radiusKm': data['radiusKm']?.toDouble() ?? 1.0,
            'crimeRate': data['crimeRate'] ?? 'Medium',
            'lighting': data['lighting'] ?? 'Moderate',
            'incidents': data['incidents'] ?? 10,
          };
        }).toList();
      } else {
        _unsafeZones = [
          {
            'name': 'Sohrab Goth',
            'center': const LatLngHelper(24.9463, 67.0863),
            'radiusKm': 1.5,
            'crimeRate': 'High',
            'lighting': 'Poor',
            'incidents': 45,
          },
          {
            'name': 'Lyari',
            'center': const LatLngHelper(24.8724, 66.9892),
            'radiusKm': 1.2,
            'crimeRate': 'High',
            'lighting': 'Poor',
            'incidents': 38,
          },
          {
            'name': 'Clifton',
            'center': const LatLngHelper(24.8345, 67.0678),
            'radiusKm': 1.3,
            'crimeRate': 'Low',
            'lighting': 'Excellent',
            'incidents': 5,
          },
        ];
      }
    } catch (e) {
      print('❌ Error loading unsafe zones: $e');
    }
  }

  Future<void> _loadReportsData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('status', isEqualTo: 'verified')
          .get();

      _totalReports = snapshot.docs.length;

      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      _recentIncidents = snapshot.docs.where((doc) {
        final createdAt = doc.data()['createdAt'] as Timestamp?;
        if (createdAt == null) return false;
        return createdAt.toDate().isAfter(weekAgo);
      }).length;
    } catch (e) {
      print('❌ Error loading reports: $e');
    }
  }

  double _calculateAreaSafetyScore(double lat, double lng) {
    double score = 100.0;
    int dangerZones = 0;

    for (var zone in _unsafeZones) {
      final center = zone['center'] as LatLngHelper;
      final distance = Geolocator.distanceBetween(
            lat,
            lng,
            center.latitude,
            center.longitude,
          ) /
          1000;

      if (distance < (zone['radiusKm'] as double) * 2) {
        dangerZones++;
        if (zone['crimeRate'] == 'High') {
          score -= 15;
        } else if (zone['crimeRate'] == 'Medium') {
          score -= 8;
        } else {
          score -= 3;
        }
        if (zone['lighting'] == 'Poor') {
          score -= 10;
        } else if (zone['lighting'] == 'Moderate') {
          score -= 5;
        }
        score -= (zone['incidents'] as int) / 10;
      }
    }

    final hour = DateTime.now().hour;
    if (hour < 6 || hour > 19) {
      score -= 10;
    }

    if (_recentIncidents > 10) {
      score -= 10;
    } else if (_recentIncidents > 5) {
      score -= 5;
    }

    return score.clamp(0, 100);
  }

  Map<String, dynamic> _getFallbackInsights() {
    return {
      'riskLevel': 'Low 🟢',
      'riskScore': 25,
      'warnings': ['No data available'],
      'advice': 'Stay safe and share your trip with trusted contacts.',
      'zoneRisks': 0,
      'isSafe': true,
      'shouldTakeAlternate': false,
    };
  }

  String _getFallbackTip() {
    return '🌙 Stay on well-lit streets and avoid isolated areas at night.';
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await _loadAllData();
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F080A) : const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'AI Safety Insights',
          style: GoogleFonts.spaceGrotesk(
            color: isDark ? Colors.white : const Color(0xFF3D1E29),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: AnimatedRotation(
              duration: const Duration(milliseconds: 500),
              turns: _isRefreshing ? 1 : 0,
              child: Icon(
                Icons.refresh_rounded,
                color: isDark ? Colors.white54 : Colors.grey[600],
              ),
            ),
            onPressed: _refresh,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFFF4A73)),
                  const SizedBox(height: 16),
                  Text(
                    'Analyzing area safety...',
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white54 : Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Checking ${_unsafeZones.length} zones',
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white38 : Colors.grey[400],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              color: const Color(0xFFFF4A73),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildLocationHeader(isDark),
                    const SizedBox(height: 16),
                    _buildStatsRow(isDark),
                    const SizedBox(height: 16),
                    _buildRiskScoreCard(isDark),
                    const SizedBox(height: 16),
                    if (_insights['warnings'] != null &&
                        (_insights['warnings'] as List).isNotEmpty)
                      _buildWarningsCard(isDark),
                    const SizedBox(height: 16),
                    _buildAIAdviceCard(isDark),
                    const SizedBox(height: 16),
                    _buildSafetyTipCard(isDark),
                    const SizedBox(height: 16),
                    _buildNearbyZonesCard(isDark),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLocationHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded,
              color: Color(0xFFFF4A73), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📍 Current Location',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.grey[600],
                  ),
                ),
                Text(
                  _locationName.length > 50
                      ? '${_locationName.substring(0, 50)}...'
                      : _locationName,
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF3D1E29),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _areaSafetyScore >= 70
                  ? Colors.green.withValues(alpha: 0.1)
                  : _areaSafetyScore >= 40
                      ? Colors.orange.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _areaSafetyScore >= 70
                    ? Colors.green.withValues(alpha: 0.2)
                    : _areaSafetyScore >= 40
                        ? Colors.orange.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              '${_areaSafetyScore.round()}%',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: _areaSafetyScore >= 70
                    ? Colors.green
                    : _areaSafetyScore >= 40
                        ? Colors.orange
                        : Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.warning_rounded,
            label: 'Risk Zones',
            value: _insights['zoneRisks']?.toString() ?? '0',
            color: Colors.orange,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.assignment_rounded,
            label: 'Total Reports',
            value: _totalReports.toString(),
            color: Colors.blue,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.timeline_rounded,
            label: 'Recent (7d)',
            value: _recentIncidents.toString(),
            color: Colors.purple,
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDark ? Colors.white : const Color(0xFF3D1E29),
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 8,
              color: isDark ? Colors.white54 : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskScoreCard(bool isDark) {
    final isSafe = _insights['isSafe'] ?? true;
    final riskLevel = _insights['riskLevel'] ?? 'Low 🟢';
    final riskScore = _insights['riskScore'] ?? 25;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSafe
              ? [
                  Colors.green.withValues(alpha: 0.1),
                  Colors.green.withValues(alpha: 0.03)
                ]
              : [
                  Colors.red.withValues(alpha: 0.1),
                  Colors.red.withValues(alpha: 0.03)
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSafe
              ? Colors.green.withValues(alpha: 0.2)
              : Colors.red.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isSafe
                    ? Icons.check_circle_rounded
                    : Icons.warning_amber_rounded,
                color: isSafe ? Colors.green : Colors.red,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Risk Level: $riskLevel',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : const Color(0xFF3D1E29),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Risk Score',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$riskScore/100',
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: isDark ? Colors.white : const Color(0xFF3D1E29),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Safety Status',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSafe
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isSafe ? '✅ Safe' : '⚠️ Caution',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isSafe ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: riskScore / 100,
            backgroundColor: Colors.grey.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(
              riskScore > 50
                  ? Colors.red
                  : riskScore > 25
                      ? Colors.orange
                      : Colors.green,
            ),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningsCard(bool isDark) {
    final warnings = _insights['warnings'] as List;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '⚠️ Safety Warnings',
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : const Color(0xFF3D1E29),
            ),
          ),
          const SizedBox(height: 8),
          ...warnings.map((warning) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.warning_rounded, color: Colors.orange, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      warning,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAIAdviceCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF4A73).withValues(alpha: 0.08),
            const Color(0xFFFF4A73).withValues(alpha: 0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFF4A73).withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.air_rounded, color: Color(0xFFFF4A73), size: 20),
              const SizedBox(width: 8),
              Text(
                '🤖 AI Safety Advice',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF3D1E29),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _insights['advice'] ??
                'Stay safe and share your trip with trusted contacts.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.6,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTipCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: Colors.blue[700], size: 20),
              const SizedBox(width: 8),
              Text(
                '💡 Safety Tip',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF3D1E29),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _safetyTip,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.6,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyZonesCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📍 Nearby Risk Zones',
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : const Color(0xFF3D1E29),
            ),
          ),
          const SizedBox(height: 12),
          if (_unsafeZones.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  'No risk zones nearby',
                  style: GoogleFonts.poppins(
                    color: isDark ? Colors.white38 : Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ),
            )
          else
            ..._unsafeZones.take(3).map((zone) {
              final name = zone['name'] ?? 'Unknown';
              final crimeRate = zone['crimeRate'] ?? 'Medium';
              final lighting = zone['lighting'] ?? 'Moderate';
              final incidents = zone['incidents'] ?? 0;

              final crimeColor = crimeRate == 'High'
                  ? Colors.red
                  : crimeRate == 'Medium'
                      ? Colors.orange
                      : Colors.green;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey[200]!,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: crimeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                '🚨 $crimeRate • ',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: crimeColor,
                                ),
                              ),
                              Text(
                                '💡 $lighting • ',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey[600],
                                ),
                              ),
                              Text(
                                '$incidents incidents',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: isDark ? Colors.white24 : Colors.grey[400],
                      size: 14,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ─── LATLNG HELPER CLASS ───
class LatLngHelper {
  final double latitude;
  final double longitude;
  const LatLngHelper(this.latitude, this.longitude);
}
