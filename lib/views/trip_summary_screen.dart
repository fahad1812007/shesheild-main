// lib/views/trip_summary_screen.dart
//
// Shows the Journey Timeline + Safety Score for a completed trip.
// Navigate here after TripService.endTrip() is called, passing the tripId.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class TripSummaryScreen extends StatefulWidget {
  final String tripId;

  const TripSummaryScreen({super.key, required this.tripId});

  @override
  State<TripSummaryScreen> createState() => _TripSummaryScreenState();
}

class _TripSummaryScreenState extends State<TripSummaryScreen> {
  bool _isLoading = true;

  String _destination = '';
  List<Map<String, dynamic>> _timeline = [];

  int _score = 0;
  bool _distanceOk = true;
  bool _routeOk = true;
  bool _onTime = true;
  bool _noUnusualStops = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      // ─── Fetch trip doc (for timeline + destination) ───
      final tripDoc = await FirebaseFirestore.instance
          .collection('active_trips')
          .doc(widget.tripId)
          .get();

      if (tripDoc.exists) {
        final data = tripDoc.data()!;
        _destination = data['destination'] ?? 'Trip';

        final rawTimeline = (data['timeline'] as List?) ?? [];
        _timeline = rawTimeline.map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          final ts = map['time'];
          DateTime time;
          if (ts is Timestamp) {
            time = ts.toDate();
          } else {
            time = DateTime.now();
          }
          return {
            'label': map['label'] ?? '',
            'time': time,
          };
        }).toList();

        _timeline.sort(
            (a, b) => (a['time'] as DateTime).compareTo(b['time'] as DateTime));
      }

      // ─── Fetch latest safety report for this trip ───
      final reportSnap = await FirebaseFirestore.instance
          .collection('safety_reports')
          .where('tripId', isEqualTo: widget.tripId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (reportSnap.docs.isNotEmpty) {
        final report = reportSnap.docs.first.data();
        _score = (report['score'] ?? 0) as int;
        _distanceOk = report['distanceOk'] ?? true;
        _routeOk = report['routeOk'] ?? true;
        _onTime = report['onTime'] ?? true;
        _noUnusualStops = report['noUnusualStops'] ?? true;
      }
    } catch (e) {
      debugPrint('❌ Load trip summary error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color get _scoreColor {
    if (_score >= 80) return const Color(0xFF00C896);
    if (_score >= 50) return const Color(0xFFFFB347);
    return const Color(0xFFFF453A);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F080A) : const Color(0xFFFFF5F8);
    final cardColor = isDark ? const Color(0xFF1B0F14) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF3D1E29);
    final subTextColor = isDark ? Colors.white54 : Colors.grey[600];
    const primaryPink = Color(0xFFFF4A73);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Trip Summary',
          style: GoogleFonts.spaceGrotesk(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryPink))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── DESTINATION HEADER ───
                  Text(
                    _destination,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── SAFETY SCORE CARD ───
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _scoreColor.withValues(alpha: 0.12),
                          _scoreColor.withValues(alpha: 0.03),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: _scoreColor.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Today's Journey",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: subTextColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$_score%',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: _scoreColor,
                          ),
                        ),
                        Text(
                          'Safety Score',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildScoreItem('Distance', _distanceOk, textColor),
                            _buildScoreItem('Route', _routeOk, textColor),
                            _buildScoreItem('On Time', _onTime, textColor),
                            _buildScoreItem(
                                'No Stops', _noUnusualStops, textColor),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── JOURNEY TIMELINE ───
                  Text(
                    'Journey Timeline',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white10
                            : Colors.grey.withValues(alpha: 0.15),
                      ),
                    ),
                    child: _timeline.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Center(
                              child: Text(
                                'No timeline events recorded.',
                                style: GoogleFonts.poppins(
                                  color: subTextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: List.generate(_timeline.length, (index) {
                              final event = _timeline[index];
                              final isLast = index == _timeline.length - 1;
                              return _buildTimelineTile(
                                label: event['label'],
                                time: event['time'],
                                isLast: isLast,
                                textColor: textColor,
                                subTextColor: subTextColor,
                              );
                            }),
                          ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildScoreItem(String label, bool ok, Color textColor) {
    return Column(
      children: [
        Icon(
          ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: ok ? const Color(0xFF00C896) : const Color(0xFFFF453A),
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10, color: textColor),
        ),
      ],
    );
  }

  Widget _buildTimelineTile({
    required String label,
    required DateTime time,
    required bool isLast,
    required Color textColor,
    required Color? subTextColor,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF4A73),
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFFF4A73).withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: textColor,
                    ),
                  ),
                  Text(
                    DateFormat('hh:mm a').format(time),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
