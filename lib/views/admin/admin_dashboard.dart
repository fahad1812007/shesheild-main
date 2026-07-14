import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sheshield/views/admin/admin_security_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_issues_screen.dart';
import 'admin_files_screen.dart';
import 'admin_threats_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_help_support_screen.dart';
import '../../features/auth/login_screen.dart';
import 'admin_analytics_screen.dart';
import 'admin_export_screen.dart';
import 'admin_offline_sync_screen.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  final bool _isSidebarCollapsed = false;

  // ✅ Dynamic Data Variables
  int _totalUsers = 0;
  int _totalReports = 0;
  int _verifiedReports = 0;
  int _pendingReports = 0;
  int _emergencyEvents = 0;
  int _activeTrips = 0;
  int _totalAdmins = 0;
  int _totalIssues = 0;
  int _totalFiles = 0;
  int _totalThreats = 0;

  // ✅ Monthly Data for Chart
  List<Map<String, dynamic>> _monthlyReports = [];
  List<Map<String, dynamic>> _recentUsers = [];
  List<Map<String, dynamic>> _recentEmergencies = [];
  List<Map<String, dynamic>> _recentReports = [];
  Map<String, int> _reportTypes = {};

  // ✅ Report Type Colors
  final Map<String, Color> _reportTypeColors = {
    'Harassment': const Color(0xFFFF6B6B),
    'Suspicious': const Color(0xFFFFD93D),
    'Dark Street': const Color(0xFF6BCB77),
    'Stalking': const Color(0xFF4D96FF),
    'Other': const Color(0xFF9B59B6),
  };

  // ✅ Sidebar Menu Items
  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard_rounded, 'label': 'Overview', 'index': 0},
    {'icon': Icons.error_outline_rounded, 'label': 'Issues', 'index': 1},
    {'icon': Icons.folder_rounded, 'label': 'Files', 'index': 2},
    {'icon': Icons.assessment_rounded, 'label': 'Reports', 'index': 3},
    {'icon': Icons.warning_amber_rounded, 'label': 'Threats', 'index': 4},
    {'icon': Icons.security_rounded, 'label': 'Security', 'index': 5},
    {'icon': Icons.settings_rounded, 'label': 'Settings', 'index': 6},
    {'icon': Icons.analytics_rounded, 'label': 'Analytics', 'index': 7},   // ✅ NEW
  {'icon': Icons.download_rounded, 'label': 'Export', 'index': 8},       // ✅ NEW
  {'icon': Icons.sync_rounded, 'label': 'Offline Sync', 'index': 9},  
    {'icon': Icons.help_outline_rounded, 'label': 'Help & Support', 'index': 10},
  ];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  // ============================================================
  // 📊 LOAD ALL DATA FROM FIRESTORE
  // ============================================================
  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;

      // ✅ 1. Get Total Users
      final usersSnapshot = await firestore.collection('users').get();
      _totalUsers = usersSnapshot.docs.length;

      // ✅ 2. Get Total Admins
      final adminsSnapshot = await firestore.collection('admins').get();
      _totalAdmins = adminsSnapshot.docs.length;

      // ✅ 3. Get Reports
      final reportsSnapshot = await firestore.collection('reports').get();
      _totalReports = reportsSnapshot.docs.length;
      _verifiedReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'verified')
          .length;
      _pendingReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'pending')
          .length;

      // ✅ 4. Report Types Distribution
      _reportTypes = {};
      for (var doc in reportsSnapshot.docs) {
        final type = doc.data()['type'] ?? 'Other';
        _reportTypes[type] = (_reportTypes[type] ?? 0) + 1;
      }

      // ✅ 5. Monthly Reports
      _monthlyReports = await _getMonthlyReports();

      // ✅ 6. Recent Users
      _recentUsers = await _getRecentUsers();

      // ✅ 7. Emergency Events
      final emergencySnapshot = await firestore.collection('emergency_events').get();
      _emergencyEvents = emergencySnapshot.docs.length;
      _recentEmergencies = await _getRecentEmergencies();

      // ✅ 8. Active Trips
      final tripsSnapshot = await firestore
          .collection('trips')
          .where('status', isEqualTo: 'active')
          .get();
      _activeTrips = tripsSnapshot.docs.length;

      // ✅ 9. Recent Reports
      _recentReports = await _getRecentReports();

      // ✅ 10. Issues Count
      final issuesSnapshot = await firestore.collection('issues').get();
      _totalIssues = issuesSnapshot.docs.length;

      // ✅ 11. Files Count
      final filesSnapshot = await firestore.collection('files').get();
      _totalFiles = filesSnapshot.docs.length;

      // ✅ 12. Threats Count
      final threatsSnapshot = await firestore.collection('threats').get();
      _totalThreats = threatsSnapshot.docs.length;

      setState(() => _isLoading = false);
    } catch (e) {
      print('❌ Error loading dashboard data: $e');
      setState(() => _isLoading = false);
    }
  }

  // ============================================================
  // 📈 HELPER METHODS
  // ============================================================

  Future<List<Map<String, dynamic>>> _getMonthlyReports() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('reports').get();

      final months = <String, int>{};
      final now = DateTime.now();

      for (int i = 0; i < 6; i++) {
        final date = DateTime(now.year, now.month - i, 1);
        final key = DateFormat('MMM yyyy').format(date);
        months[key] = 0;
      }

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] as Timestamp?;
        if (createdAt != null) {
          final date = createdAt.toDate();
          final key = DateFormat('MMM yyyy').format(date);
          if (months.containsKey(key)) {
            months[key] = (months[key] ?? 0) + 1;
          }
        }
      }

      var result = months.entries.map((e) => {
        'month': e.key,
        'count': e.value,
      }).toList();
      result = result.reversed.toList();
      return result;
    } catch (e) {
      print('❌ Error getting monthly reports: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getRecentUsers() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent users: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getRecentEmergencies() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore
          .collection('emergency_events')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent emergencies: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getRecentReports() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting recent reports: $e');
      return [];
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      if (timestamp is Timestamp) {
        return DateFormat('dd MMM yyyy, hh:mm a').format(timestamp.toDate());
      }
      return 'N/A';
    } catch (e) {
      return 'N/A';
    }
  }

  // ============================================================
  // 🏗️ BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 1000;
    final isTablet = screenWidth > 600 && screenWidth <= 1000;
    final isMobile = screenWidth <= 600;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A1A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Color(0xFFFFD700),
                strokeWidth: 3,
              ),
              SizedBox(height: 20),
              Text(
                'Loading Dashboard...',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Page Widgets
    final pages = [
      _buildOverview(),
      const AdminIssuesScreen(),
      const AdminFilesScreen(),
      const AdminReportsScreen(),
      const AdminThreatsScreen(),
      const AdminSecurityScreen(),
       const AdminAnalyticsScreen(),      // ✅ NEW
      const AdminExportScreen(),         // ✅ NEW
      const AdminOfflineSyncScreen(), 
      const AdminSettingsScreen(),
      const AdminHelpSupportScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      drawer: isMobile ? _buildSidebar(isWeb) : null,
      body: Row(
        children: [
          // ✅ Sidebar for Web/Tablet
          if (isWeb || isTablet) _buildSidebar(isWeb),
          
          // ✅ Main Content
          Expanded(
            child: Column(
              children: [
                _buildAppBar(isWeb, isTablet, isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isWeb ? 24 : 16),
                    child: pages[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🧩 SIDEBAR
  // ============================================================

  Widget _buildSidebar(bool isWeb) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A0A1A), Color(0xFF14142B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          right: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 30),
          // ✅ Logo
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFB8960F)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Colors.black87,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SheShield',
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Security Dashboard',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // ✅ Stats Summary in Sidebar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('👥 Users', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white54)),
                    Text('$_totalUsers', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('📋 Reports', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white54)),
                    Text('$_totalReports', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('🚨 Emergency', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white54)),
                    Text('$_emergencyEvents', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // ✅ Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ..._menuItems.map((item) {
                  final isActive = _selectedIndex == item['index'];
                  return _buildMenuItem(
                    item['icon'] as IconData,
                    item['label'] as String,
                    isActive,
                    item['index'] as int,
                  );
                }),
                const Divider(color: Colors.white10),
                _buildMenuItem(Icons.upgrade_rounded, 'Upgrade', false, -1),
                _buildMenuItem(Icons.logout_rounded, 'Log Out', false, -1, isLogout: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, bool isActive, int index, {bool isLogout = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFFD700).withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isActive ? Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.2),
        ) : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? const Color(0xFFFFD700) : (isLogout ? Colors.red : Colors.white54),
          size: 20,
        ),
        title: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? Colors.white : (isLogout ? Colors.red : Colors.white70),
          ),
        ),
        trailing: isActive 
            ? Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
        onTap: isLogout ? () async {
          await FirebaseAuth.instance.signOut();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
        } : () {
          if (index >= 0) {
            setState(() => _selectedIndex = index);
          }
        },
      ),
    );
  }

  // ============================================================
  // 📱 APP BAR
  // ============================================================

  Widget _buildAppBar(bool isWeb, bool isTablet, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isWeb ? 24 : 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A1A),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          if (isMobile)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          
          // ✅ Page Title
          Text(
            _menuItems[_selectedIndex]['label'],
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          
          const Spacer(),
          
          // ✅ System Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'System Secure',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 12),
          
          // ✅ Refresh Button
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
            onPressed: _loadAllData,
            tooltip: 'Refresh Data',
          ),
          
          const SizedBox(width: 8),
          
          // ✅ Notifications
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white54,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 8),
          
          // ✅ Profile
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_circle_rounded,
              color: Colors.white54,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📊 OVERVIEW PAGE
  // ============================================================

  Widget _buildOverview() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 1000;
    final isTablet = screenWidth > 600 && screenWidth <= 1000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Welcome Section
        _buildWelcomeSection(),
        const SizedBox(height: 24),

        // ✅ Stats Cards
        _buildStatsRow(isWeb),
        const SizedBox(height: 24),

        // ✅ Reports Chart + Report Types
        if (isWeb || isTablet)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildReportsChart()),
              const SizedBox(width: 20),
              Expanded(flex: 1, child: _buildReportTypes()),
            ],
          )
        else
          Column(
            children: [
              _buildReportsChart(),
              const SizedBox(height: 20),
              _buildReportTypes(),
            ],
          ),
        const SizedBox(height: 20),

        // ✅ Recent Activity
        if (isWeb || isTablet)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 1, child: _buildRecentUsers()),
              const SizedBox(width: 20),
              Expanded(flex: 1, child: _buildRecentEmergencies()),
              const SizedBox(width: 20),
              Expanded(flex: 1, child: _buildRecentReportsList()),
            ],
          )
        else
          Column(
            children: [
              _buildRecentUsers(),
              const SizedBox(height: 20),
              _buildRecentEmergencies(),
              const SizedBox(height: 20),
              _buildRecentReportsList(),
            ],
          ),
      ],
    );
  }

  // ============================================================
  // 🧩 OVERVIEW WIDGETS
  // ============================================================

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFD700).withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, Admin! 👋',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Real-time security dashboard overview',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _buildInfoChip('👥 $_totalUsers Users'),
                    _buildInfoChip('📋 $_totalReports Reports'),
                    _buildInfoChip('🚨 $_emergencyEvents Emergencies'),
                    _buildInfoChip('👑 $_totalAdmins Admins'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFB8960F)],
              ),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.black87),
                const SizedBox(width: 6),
                Text(
                  DateFormat('dd MMM yyyy').format(DateTime.now()),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: Colors.white70,
        ),
      ),
    );
  }

  // ============================================================
  // 📊 STATS CARDS
  // ============================================================

  Widget _buildStatsRow(bool isWeb) {
    final stats = [
      {'label': 'Total Users', 'value': _totalUsers.toString(), 'color': const Color(0xFF4D96FF), 'icon': Icons.people_rounded},
      {'label': 'Total Reports', 'value': _totalReports.toString(), 'color': const Color(0xFFFF6B6B), 'icon': Icons.assessment_rounded},
      {'label': 'Verified Reports', 'value': _verifiedReports.toString(), 'color': const Color(0xFF6BCB77), 'icon': Icons.check_circle_rounded},
      {'label': 'Pending Reports', 'value': _pendingReports.toString(), 'color': const Color(0xFFFFD93D), 'icon': Icons.pending_rounded},
      {'label': 'Emergency Events', 'value': _emergencyEvents.toString(), 'color': const Color(0xFFFF6B6B), 'icon': Icons.emergency_rounded},
      {'label': 'Active Trips', 'value': _activeTrips.toString(), 'color': const Color(0xFF9B59B6), 'icon': Icons.directions_car_rounded},
    ];

    final cardWidth = isWeb 
        ? (MediaQuery.of(context).size.width - 120) / 6 
        : (MediaQuery.of(context).size.width - 60) / 3;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: stats.map((stat) {
        final Color color = stat['color'] as Color;
        final String value = stat['value'] as String;
        final String label = stat['label'] as String;
        final IconData icon = stat['icon'] as IconData;

        return Container(
          width: isWeb ? cardWidth : (MediaQuery.of(context).size.width - 60) / 3,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.12),
                color.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const Spacer(),
                  Text(
                    value,
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // 📈 REPORTS CHART
  // ============================================================

  Widget _buildReportsChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📊 Reports Trend',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'Total: $_totalReports',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFFFD700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: _monthlyReports.isEmpty
                ? const Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(color: Colors.white38),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (_monthlyReports.map((e) => e['count'] as int).maxOrNull ?? 0) + 2,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toInt()} reports',
                              GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                              ),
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
                              if (index < 0 || index >= _monthlyReports.length) {
                                return const Text('');
                              }
                              final month = _monthlyReports[index]['month'] as String;
                              return Text(
                                month.split(' ')[0],
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  color: Colors.white38,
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
                      barGroups: _monthlyReports.asMap().entries.map((entry) {
                        final index = entry.key;
                        final data = entry.value;
                        final count = data['count'] as int;
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: count.toDouble(),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFD700), Color(0xFFFF6B6B)],
                              ),
                              width: 30,
                              borderRadius: BorderRadius.circular(4),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: (_monthlyReports.map((e) => e['count'] as int).maxOrNull ?? 0) + 2,
                                color: Colors.white.withValues(alpha: 0.03),
                              ),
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

  // ============================================================
  // 📊 REPORT TYPES
  // ============================================================

  Widget _buildReportTypes() {
    final colors = [
      const Color(0xFFFF6B6B),
      const Color(0xFFFFD93D),
      const Color(0xFF6BCB77),
      const Color(0xFF4D96FF),
      const Color(0xFF9B59B6),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📋 Report Types',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          if (_reportTypes.isEmpty)
            const Center(
              child: Text(
                'No reports yet',
                style: TextStyle(color: Colors.white38),
              ),
            )
          else
            ..._reportTypes.entries.toList().asMap().map((index, entry) {
              final color = colors[index % colors.length];
              final total = _reportTypes.values.fold(0, (sum, val) => sum + val);
              final percentage = total > 0 ? (entry.value / total * 100).round() : 0;

              return MapEntry(
                index,
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                entry.key,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${entry.value} ($percentage%)',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: total > 0 ? entry.value / total : 0,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 3,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  ),
                ),
              );
            }).values,
        ],
      ),
    );
  }

  // ============================================================
  // 👥 RECENT USERS
  // ============================================================

  Widget _buildRecentUsers() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '👥 Recent Users',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Total: $_totalUsers',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recentUsers.isEmpty)
            const Center(
              child: Text(
                'No users yet',
                style: TextStyle(color: Colors.white38),
              ),
            )
          else
            ..._recentUsers.take(5).map((user) {
              final name = user['name'] ?? 'Unknown';
              final email = user['email'] ?? 'No email';
              final createdAt = user['createdAt'];

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.02),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFFFFD700).withValues(alpha: 0.1),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'U',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFFD700),
                        ),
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
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            email,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatDate(createdAt),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: Colors.white38,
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

  // ============================================================
  // 🚨 RECENT EMERGENCIES
  // ============================================================

  Widget _buildRecentEmergencies() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🚨 Recent Emergencies',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Total: $_emergencyEvents',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recentEmergencies.isEmpty)
            const Center(
              child: Text(
                'No emergencies',
                style: TextStyle(color: Colors.white38),
              ),
            )
          else
            ..._recentEmergencies.take(5).map((event) {
              final type = event['type'] ?? 'Unknown';
              final status = event['status'] ?? 'active';
              final isResolved = status == 'resolved';

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.02),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isResolved 
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.red.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.emergency_rounded,
                        color: isResolved ? Colors.green : Colors.red,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            isResolved ? '✅ Resolved' : '🔴 Active',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: isResolved ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatDate(event['createdAt']),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: Colors.white38,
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

  // ============================================================
  // 📋 RECENT REPORTS
  // ============================================================

  Widget _buildRecentReportsList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📋 Recent Reports',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Total: $_totalReports',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recentReports.isEmpty)
            const Center(
              child: Text(
                'No reports yet',
                style: TextStyle(color: Colors.white38),
              ),
            )
          else
            ..._recentReports.take(5).map((report) {
              final title = report['title'] ?? 'Untitled';
              final status = report['status'] ?? 'pending';
              final isVerified = status == 'verified';

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.02),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isVerified 
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isVerified ? Icons.verified_rounded : Icons.pending_rounded,
                        color: isVerified ? Colors.green : Colors.orange,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            isVerified ? '✅ Verified' : '⏳ Pending',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: isVerified ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatDate(report['createdAt']),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: Colors.white38,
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
}

extension on Iterable<int> {
  int? get maxOrNull => null;
}