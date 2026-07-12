import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/admin_service.dart';

class AdminEmergencyScreen extends ConsumerStatefulWidget {
  const AdminEmergencyScreen({super.key});

  @override
  ConsumerState<AdminEmergencyScreen> createState() => _AdminEmergencyScreenState();
}

class _AdminEmergencyScreenState extends ConsumerState<AdminEmergencyScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            tabs: const [
              Tab(text: '🚨 SOS Events'),
              Tab(text: '🔄 Active Trips'),
            ],
            indicatorColor: const Color(0xFFFF4A73),
            labelColor: const Color(0xFFFF4A73),
            unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        body: TabBarView(
          children: [
            _buildSOSEvents(),
            _buildActiveTrips(),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSEvents() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: AdminService.getEmergencyEvents(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final events = snapshot.data!;
        if (events.isEmpty) {
          return Center(
            child: Text(
              'No SOS events',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (ctx, i) {
            final e = events[i];
            final isResolved = e['resolved'] ?? false;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(
                  Icons.sos_rounded,
                  color: isResolved ? Colors.green : Colors.red,
                ),
                title: Text(
                  e['userName'] ?? 'Anonymous',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  '📍 ${e['latitude']?.toStringAsFixed(4) ?? '0'}, ${e['longitude']?.toStringAsFixed(4) ?? '0'}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isResolved)
                      IconButton(
                        icon: const Icon(Icons.check_circle_rounded, color: Colors.green),
                        onPressed: () {
                          FirebaseFirestore.instance
                              .collection('emergency_events')
                              .doc(e['id'])
                              .update({'resolved': true});
                        },
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isResolved ? Colors.green : Colors.orange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isResolved ? 'Resolved' : 'Active',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Emergency Details', style: GoogleFonts.spaceGrotesk()),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailItem('User', e['userName'] ?? 'Anonymous', isDark),
                          _detailItem('Message', e['message'] ?? 'No message', isDark),
                          _detailItem('Location', '${e['latitude']?.toStringAsFixed(4) ?? '0'}, ${e['longitude']?.toStringAsFixed(4) ?? '0'}', isDark),
                          _detailItem('Status', isResolved ? '✅ Resolved' : '⏳ Active', isDark),
                          _detailItem('Time', e['timestamp']?.toDate().toLocal().toString() ?? 'Unknown', isDark),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Close', style: GoogleFonts.poppins()),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveTrips() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: AdminService.getActiveTrips(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final trips = snapshot.data!;
        if (trips.isEmpty) {
          return Center(
            child: Text(
              'No active trips',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: trips.length,
          itemBuilder: (ctx, i) {
            final t = trips[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.share_location_rounded, color: Colors.blue),
                title: Text(
                  t['userName'] ?? 'Anonymous',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  'Destination: ${t['destination']}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: Text(
                  '${t['startedAt']?.toDate().toLocal().toString().split(' ')[0]}',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Trip Details', style: GoogleFonts.spaceGrotesk()),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailItem('User', t['userName'] ?? 'Anonymous', isDark),
                          _detailItem('Destination', t['destination'] ?? 'Unknown', isDark),
                          _detailItem('Status', t['status'] ?? 'active', isDark),
                          _detailItem('Started', t['startedAt']?.toDate().toLocal().toString() ?? 'Unknown', isDark),
                          _detailItem('Guardians', (t['guardians'] as List?)?.join(', ') ?? 'None', isDark),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Close', style: GoogleFonts.poppins()),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailItem(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}