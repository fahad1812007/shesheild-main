import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/safety_index_model.dart';

class SafetyIndexDashboard extends ConsumerStatefulWidget {
  const SafetyIndexDashboard({super.key});

  @override
  ConsumerState<SafetyIndexDashboard> createState() => _SafetyIndexDashboardState();
}

class _SafetyIndexDashboardState extends ConsumerState<SafetyIndexDashboard> {
  List<SafetyIndexArea> _areas = [];
  SafetyIndexStats? _stats;
  bool _isLoading = true;
  final bool _hasError = false;
  final String _errorMessage = '';
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Low', 'Medium', 'High'];
  String _aiInsight = '';

  // ─── AREAS WITH COORDINATES ───
  final List<Map<String, dynamic>> _areaCoordinates = [
    {'name': 'Clifton', 'lat': 24.8345, 'lng': 67.0678},
    {'name': 'DHA', 'lat': 24.8456, 'lng': 67.0712},
    {'name': 'Gulshan-e-Iqbal', 'lat': 24.8556, 'lng': 67.0789},
    {'name': 'Saddar', 'lat': 24.8607, 'lng': 67.0011},
    {'name': 'Lyari', 'lat': 24.8724, 'lng': 66.9892},
    {'name': 'Bahria Town', 'lat': 24.7956, 'lng': 67.0989},
    {'name': 'Malir', 'lat': 24.8956, 'lng': 67.1089},
    {'name': 'Korangi', 'lat': 24.8156, 'lng': 67.1189},
  ];

  @override
  void initState() {
    super.initState();
    // Use mock data directly to avoid any errors
    _useMockData();
    _isLoading = false;
  }

  // ─── USE MOCK DATA DIRECTLY ───
  void _useMockData() {
    _areas = [
      SafetyIndexArea(
        name: 'Clifton',
        safetyScore: 92.5,
        totalReports: 12,
        verifiedReports: 10,
        emergencyEvents: 2,
        crimeRate: 'Low',
        lighting: 'Excellent',
        latitude: 24.8345,
        longitude: 67.0678,
      ),
      SafetyIndexArea(
        name: 'DHA',
        safetyScore: 85.0,
        totalReports: 18,
        verifiedReports: 15,
        emergencyEvents: 4,
        crimeRate: 'Low',
        lighting: 'Excellent',
        latitude: 24.8456,
        longitude: 67.0712,
      ),
      SafetyIndexArea(
        name: 'Gulshan-e-Iqbal',
        safetyScore: 68.5,
        totalReports: 35,
        verifiedReports: 28,
        emergencyEvents: 8,
        crimeRate: 'Medium',
        lighting: 'Moderate',
        latitude: 24.8556,
        longitude: 67.0789,
      ),
      SafetyIndexArea(
        name: 'Saddar',
        safetyScore: 45.0,
        totalReports: 52,
        verifiedReports: 40,
        emergencyEvents: 15,
        crimeRate: 'High',
        lighting: 'Poor',
        latitude: 24.8607,
        longitude: 67.0011,
      ),
      SafetyIndexArea(
        name: 'Lyari',
        safetyScore: 35.0,
        totalReports: 68,
        verifiedReports: 50,
        emergencyEvents: 22,
        crimeRate: 'High',
        lighting: 'Poor',
        latitude: 24.8724,
        longitude: 66.9892,
      ),
    ];
    
    _stats = SafetyIndexStats(
      averageScore: _areas.fold(0.0, (sum, a) => sum + a.safetyScore) / _areas.length,
      totalAreas: _areas.length,
      totalReports: _areas.fold(0, (sum, a) => sum + a.totalReports),
      totalEmergencies: _areas.fold(0, (sum, a) => sum + a.emergencyEvents),
      safeAreasCount: _areas.where((a) => a.safetyScore >= 70).length,
      highRiskAreasCount: _areas.where((a) => a.safetyScore < 40).length,
    );
    
    _aiInsight = '💡 Clifton is the safest area with 92% score. Avoid Lyari especially at night. Stay alert and share your trip.';
    _isLoading = false;
  }

  List<SafetyIndexArea> get _filteredAreas {
    if (_selectedFilter == 'All') return _areas;
    return _areas.where((a) => a.crimeRate == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F080A) : const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Women Safety Index',
          style: GoogleFonts.spaceGrotesk(
            color: isDark ? Colors.white : const Color(0xFF3D1E29),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: isDark ? Colors.white54 : Colors.grey[600]),
            onPressed: () {
              _useMockData();
              setState(() {});
            },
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
                    'Loading safety data...',
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white54 : Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                _useMockData();
                setState(() {});
              },
              color: const Color(0xFFFF4A73),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ─── AI INSIGHT CARD ───
                    _buildAIInsightCard(isDark),
                    const SizedBox(height: 16),
                    
                    // ─── STATS SUMMARY ───
                    _buildStatsSummary(isDark),
                    const SizedBox(height: 16),

                    // ─── SAFETY SCORE CHART ───
                    _buildSafetyChart(isDark),
                    const SizedBox(height: 16),

                    // ─── FILTER ───
                    _buildFilterChips(isDark),
                    const SizedBox(height: 12),

                    // ─── AREAS LIST ───
                    ..._filteredAreas.map((area) => _buildAreaCard(area, isDark)),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  // ─── AI INSIGHT CARD ───
  Widget _buildAIInsightCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.08),
            Colors.purple.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.purple.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.air_rounded, color: Colors.purple, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🤖 AI Safety Insight',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isDark ? Colors.white : const Color(0xFF3D1E29),
                  ),
                ),
                Text(
                  _aiInsight.isEmpty ? 'Analyzing safety data...' : _aiInsight,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF4A73).withOpacity(0.08),
            const Color(0xFFFF4A73).withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFF4A73).withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: 'Avg Safety',
              value: '${_stats?.averageScore.toStringAsFixed(1) ?? 0}%',
              color: Colors.green,
              isDark: isDark,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white10),
          Expanded(
            child: _buildStatItem(
              label: 'Safe Areas',
              value: '${_stats?.safeAreasCount ?? 0}',
              color: Colors.blue,
              isDark: isDark,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white10),
          Expanded(
            child: _buildStatItem(
              label: 'High Risk',
              value: '${_stats?.highRiskAreasCount ?? 0}',
              color: Colors.red,
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: isDark ? Colors.white : const Color(0xFF3D1E29),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyChart(bool isDark) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Area Safety Scores',
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : const Color(0xFF3D1E29),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final area = _areas[groupIndex];
                      return BarTooltipItem(
                        '${area.name}\n${area.safetyScore.toStringAsFixed(1)}%',
                        GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _areas.length) {
                          return const Text('');
                        }
                        return Text(
                          _areas[index].name.substring(0, 3),
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            color: isDark ? Colors.white38 : Colors.grey[600],
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: _areas.asMap().entries.map((entry) {
                  final index = entry.key;
                  final area = entry.value;
                  final color = area.safetyScore >= 70
                      ? Colors.green
                      : area.safetyScore >= 50
                          ? Colors.orange
                          : Colors.red;

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: area.safetyScore,
                        gradient: LinearGradient(
                          colors: [color, color.withOpacity(0.6)],
                        ),
                        width: 20,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _selectedFilter = filter);
              },
              backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
              selectedColor: const Color(0xFFFF4A73),
              labelStyle: GoogleFonts.poppins(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700]),
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAreaCard(SafetyIndexArea area, bool isDark) {
    final scoreColor = area.safetyScore >= 70
        ? Colors.green
        : area.safetyScore >= 50
            ? Colors.orange
            : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B0F14) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: scoreColor, width: 2),
            ),
            child: Center(
              child: Text(
                '${area.safetyScore.round()}%',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: scoreColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      area.name,
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isDark ? Colors.white : const Color(0xFF3D1E29),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: area.crimeRate == 'High'
                            ? Colors.red.withOpacity(0.1)
                            : area.crimeRate == 'Medium'
                                ? Colors.orange.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        area.crimeRate,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: area.crimeRate == 'High'
                              ? Colors.red
                              : area.crimeRate == 'Medium'
                                  ? Colors.orange
                                  : Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.assignment_rounded, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      '${area.totalReports} reports • ${area.emergencyEvents} emergencies',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: area.lighting == 'Excellent'
                  ? Colors.green.withOpacity(0.1)
                  : area.lighting == 'Moderate'
                      ? Colors.orange.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              area.lighting == 'Excellent' ? '💡' : area.lighting == 'Moderate' ? '🔆' : '🔅',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}