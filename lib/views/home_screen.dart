import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:latlong2/latlong.dart';
import 'package:sheshield/services/admin_service.dart';
import 'package:sheshield/views/safety_insights_screen.dart' hide LatLng;
import 'package:sheshield/views/safety_map_screen.dart';
import 'package:sheshield/views/safety_index_dashboard.dart';
import '../services/spam_detection_service.dart';
import '../services/emergency_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../views/notifications_screen.dart';
import 'spam_alert_screen.dart';
import 'emergency_contacts_screen.dart';
import '../../main.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Hover states
  bool _isLoginHovered = false;
  bool _isRegisterHovered = false;
  bool _isLogoutHovered = false;
  bool _isSosHovered = false;
  bool _isMapHovered = false;
  bool _isReputationHovered = false;
  bool _isThemeHovered = false;
  bool _isAIHovered = false;
<<<<<<< HEAD
  bool _isTrackHovered = false; // New hover state for Track Journey
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

  String _getDynamicUserName() {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        return user.displayName!.split(' ')[0];
      } else if (user.email != null) {
        return user.email!.split('@')[0];
      }
    }
    return "Guardian";
  }

  // ─── LOGOUT ───
  Future<void> _handleLogout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF0F080A)
            : const Color(0xFFFFF5F8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Logout',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF3D1E29),
          ),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFB76E79)
                : const Color(0xFF7A5864),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: Colors.black87, borderRadius: BorderRadius.circular(16)),
          child: const CircularProgressIndicator(color: Color(0xFFFF4A73)),
        ),
      ),
    );

    try {
      final authService = AuthService();
      await authService.logout();
      ref.read(authStateProvider.notifier).state = false;

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF1A1A2E),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Row(
              children: [
                const Icon(Icons.power_settings_new_rounded,
                    color: Colors.redAccent, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Logged out successfully",
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ─── SOS ───
  Future<void> _handleEmergencySOS() async {
    await EmergencyService.vibrateEmergencyPattern();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.red[50],
        title: Row(
          children: [
            const Icon(Icons.sos_rounded, color: Colors.red, size: 30),
            const SizedBox(width: 10),
            Text(
              '🚨 Emergency SOS',
              style: TextStyle(
                color: Colors.red[900],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This will send emergency alerts to your contacts and call emergency services.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '⚠️ Only use in real emergencies',
                      style: TextStyle(fontSize: 12, color: Colors.red[800]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              EmergencyService.triggerAbsoluteSOS(context);
            },
            icon: const Icon(Icons.sos_rounded, color: Colors.white),
            label: const Text('Activate SOS'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
<<<<<<< HEAD
  
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

  // ─── REPUTATION ───
  void _processCallReputationEvaluation(
      BuildContext context, String rawNumber) async {
    if (rawNumber.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFC62828),
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Please enter a valid phone number to search.",
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: Colors.black87, borderRadius: BorderRadius.circular(16)),
          child: const CircularProgressIndicator(color: Color(0xFFFF4A73)),
        ),
      ),
    );

    final dynamicResult =
        await SpamDetectionService.lookupAndCheckNumber(rawNumber);

    if (context.mounted) Navigator.pop(context);

    if (dynamicResult["isSpam"] == true) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (context) => SpamAlertScreen(
              incomingNumber: rawNumber,
              detectionReason:
                  dynamicResult["reason"] ?? "Profile Reputation Match",
              severity: dynamicResult["severity"] ?? "HIGH",
            ),
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF1A1A2E),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                const Icon(Icons.verified_user_rounded,
                    color: Colors.greenAccent, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Eycon Bypass: ${dynamicResult["name"]}",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "${dynamicResult["reason"]} ($rawNumber)",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  void _openReputationSearchShield(BuildContext context) {
    final isDark = widget.isDarkMode;
    final titleTextColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF4A2E35);
    final TextEditingController searchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1B0F14) : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24.0,
            right: 24.0,
            top: 24.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.manage_search_rounded,
                      color: Color(0xFFFF4A73), size: 24),
                  const SizedBox(width: 10),
                  Text(
                    "Reputation Analysis Grid",
                    style: GoogleFonts.poppins(
                      color: titleTextColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Enter any custom number to lookup user database profile identities.",
                style: GoogleFonts.poppins(
                  color: titleTextColor.withValues(alpha: 0.5),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.black38 : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFF4A73).withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: searchController,
                  keyboardType: TextInputType.phone,
                  style:
                      GoogleFonts.poppins(color: titleTextColor, fontSize: 15),
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.bolt_rounded,
                          color: Color(0xFFFF4A73), size: 30),
                      onPressed: () {
                        final numberQuery = searchController.text.trim();
                        Navigator.pop(context);
                        _processCallReputationEvaluation(context, numberQuery);
                      },
                    ),
                    hintText: "Enter number (+92...)",
                    hintStyle: GoogleFonts.poppins(
                      color: titleTextColor.withValues(alpha: 0.35),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Try Searching Dynamic Trace Profiles:",
                style: GoogleFonts.poppins(
                  color: titleTextColor.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.grey[50],
                elevation: 0,
                child: Column(
                  children: [
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFE4E1),
                        child: Icon(Icons.person, color: Color(0xFFFF4A73)),
                      ),
                      title: Text(
                        "Search: 123",
                        style: GoogleFonts.poppins(
                          color: titleTextColor.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        "Expected Result: Unknown Bypass",
                        style: GoogleFonts.poppins(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _processCallReputationEvaluation(context, "123");
                      },
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFE4E1),
                        child: Icon(Icons.warning_amber_rounded,
                            color: Color(0xFFFF4A73)),
                      ),
                      title: Text(
                        "Search: +923129876543",
                        style: GoogleFonts.poppins(
                          color: titleTextColor.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        "Expected Result: Unknown Bypass",
                        style: GoogleFonts.poppins(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _processCallReputationEvaluation(
                            context, "+923129876543");
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToSafetyMap() {
    final ctx = context;
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (context) => SafetyMapScreen(
          isDark: widget.isDarkMode,
          startPoint: const LatLng(24.8607, 67.0011),
        ),
      ),
    );
  }

<<<<<<< HEAD
  // ─── TRACK JOURNEY NAVIGATION ───
  void _navigateToTrackJourney() {
    Navigator.pushNamed(context, '/trackJourney');
  }

=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final theme = Theme.of(context);

    final cardColor = theme.cardColor;
    final borderColor = theme.dividerColor;
    final titleTextColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF4A2E35);
    final subTextColor = theme.hintColor;

    const primaryAccentPink = Color(0xFFFF4A73);
    const softRoseGold = Color(0xFFB76E79);

    final bool isUserLoggedIn = FirebaseAuth.instance.currentUser != null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          "She Shield",
          style: GoogleFonts.spaceGrotesk(
            color: titleTextColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          // ─── SAFETY INDEX BUTTON ───
          IconButton(
            icon: const Icon(Icons.analytics_rounded, color: Colors.purple),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SafetyIndexDashboard(),
                ),
              );
            },
            tooltip: 'Women Safety Index',
          ),

          // ─── NOTIFICATION BELL WITH BADGE ───
          StreamBuilder<int>(
            stream: NotificationService.getUnreadCount(),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_rounded),
                    color: primaryAccentPink,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          count > 9 ? '9+' : count.toString(),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // Emergency Contacts Button
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const EmergencyContactsScreen(isDark: true),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryAccentPink.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.contacts_rounded,
                color: primaryAccentPink,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 4),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: !isUserLoggedIn
                ? Row(
                    key: const ValueKey("UnauthenticatedActions"),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Login Button
                      MouseRegion(
                        onEnter: (_) => setState(() => _isLoginHovered = true),
                        onExit: (_) => setState(() => _isLoginHovered = false),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/login'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _isLoginHovered
                                  ? softRoseGold.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _isLoginHovered
                                    ? softRoseGold.withValues(alpha: 0.3)
                                    : Colors.transparent,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.login_rounded,
                                    size: 20, color: softRoseGold),
                                if (_isLoginHovered) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    "Login",
                                    style: GoogleFonts.poppins(
                                      color: titleTextColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      FutureBuilder<bool>(
                        future: AdminService.isCurrentUserAdmin(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data == true) {
                            return _buildAdminCard();
                          }
                          return const SizedBox.shrink();
                        },
                      ),
<<<<<<< HEAD
                      
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712

                      // Register Button
                      MouseRegion(
                        onEnter: (_) =>
                            setState(() => _isRegisterHovered = true),
                        onExit: (_) =>
                            setState(() => _isRegisterHovered = false),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(context, '/register'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: EdgeInsets.symmetric(
                                  horizontal: _isRegisterHovered ? 14 : 10,
                                  vertical: 8),
                              decoration: BoxDecoration(
                                color: primaryAccentPink,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryAccentPink.withValues(
                                        alpha: 0.4),
                                    blurRadius: _isRegisterHovered ? 16 : 8,
                                    spreadRadius: _isRegisterHovered ? 2 : 0,
                                    offset: _isRegisterHovered
                                        ? const Offset(0, 6)
                                        : const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person_add_alt_1_rounded,
                                      size: 18, color: Colors.white),
                                  if (_isRegisterHovered) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      "Register",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    key: const ValueKey("AuthenticatedActions"),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logout Button
                      MouseRegion(
                        onEnter: (_) => setState(() => _isLogoutHovered = true),
                        onExit: (_) => setState(() => _isLogoutHovered = false),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: GestureDetector(
                            onTap: _handleLogout,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: EdgeInsets.symmetric(
                                  horizontal: _isLogoutHovered ? 18 : 14,
                                  vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.redAccent.withValues(
                                      alpha: _isLogoutHovered ? 0.5 : 0.25),
                                  width: 1.2,
                                ),
                                boxShadow: _isLogoutHovered
                                    ? [
                                        BoxShadow(
                                          color: Colors.redAccent
                                              .withValues(alpha: 0.2),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.power_settings_new_rounded,
                                    color: Colors.redAccent,
                                    size: 16,
                                  ),
                                  if (_isLogoutHovered) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      "Logout",
                                      style: GoogleFonts.poppins(
                                        color: Colors.redAccent,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── TOP HEADER ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome back,",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: subTextColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        _getDynamicUserName(),
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: primaryAccentPink,
                        ),
                      ),
                    ],
                  ),
                  // Theme Toggle
                  MouseRegion(
                    onEnter: (_) => setState(() => _isThemeHovered = true),
                    onExit: (_) => setState(() => _isThemeHovered = false),
                    child: GestureDetector(
                      onTap: widget.onThemeToggle,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF4A2531)
                              : const Color(0xFFFFE4E1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: primaryAccentPink.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                          boxShadow: _isThemeHovered
                              ? [
                                  BoxShadow(
                                    color: primaryAccentPink.withValues(
                                        alpha: 0.2),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isDark
                                  ? Icons.nightlight_round
                                  : Icons.wb_sunny_rounded,
                              color: primaryAccentPink,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isDark ? "Midnight" : "Blush",
                              style: GoogleFonts.poppins(
                                color: titleTextColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 28),

              // ─── STATS ROW ───
              Row(
                children: [
                  _buildStatCard(
                    icon: Icons.shield_rounded,
                    label: "Protected",
                    value: "24/7",
                    color: primaryAccentPink,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.verified_user_rounded,
                    label: "Status",
                    value: "Secure",
                    color: Colors.green,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.notifications_active_rounded,
                    label: "Alerts",
                    value: "0",
                    color: Colors.orange,
                    isDark: isDark,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ─── EMERGENCY SOS CARD ───
              MouseRegion(
                onEnter: (_) => setState(() => _isSosHovered = true),
                onExit: (_) => setState(() => _isSosHovered = false),
                child: GestureDetector(
                  onTap: _handleEmergencySOS,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isSosHovered
                            ? [const Color(0xFFFF1493), const Color(0xFFFF4A73)]
                            : [
                                const Color(0xFFFF1493),
                                const Color(0xFFB76E79)
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: _isSosHovered
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFF1493)
                                    .withValues(alpha: 0.5),
                                blurRadius: 30,
                                spreadRadius: 5,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: const Color(0xFFFF1493)
                                    .withValues(alpha: 0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Transform.scale(
                      scale: _isSosHovered ? 1.02 : 1.0,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            child: const Icon(
                              Icons.sos_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Emergency SOS",
                                  style: GoogleFonts.spaceGrotesk(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                                Text(
                                  "Tap to activate",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white
                                .withValues(alpha: _isSosHovered ? 1 : 0.6),
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ─── SECTION TITLE ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tactical Shield Grid",
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: titleTextColor.withValues(alpha: 0.9),
                    ),
                  ),
                  Text(
                    "View All",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: primaryAccentPink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

<<<<<<< HEAD
              // ─── FEATURES GRID (NOW WITH 4 CARDS) ───
=======
              // ─── FEATURES GRID ───
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
                children: [
                  // 1️⃣ Safe Path Navigator (Pink)
                  MouseRegion(
                    onEnter: (_) => setState(() => _isMapHovered = true),
                    onExit: (_) => setState(() => _isMapHovered = false),
                    child: GestureDetector(
                      onTap: _navigateToSafetyMap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: _isMapHovered
                              ? LinearGradient(
                                  colors: [
                                    cardColor,
                                    primaryAccentPink.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: _isMapHovered ? null : cardColor,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color:
                                _isMapHovered ? primaryAccentPink : borderColor,
                            width: _isMapHovered ? 2 : 1.5,
                          ),
                          boxShadow: _isMapHovered
                              ? [
                                  BoxShadow(
                                    color: primaryAccentPink.withValues(
                                        alpha: 0.2),
                                    blurRadius: 25,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 10),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Transform.scale(
                          scale: _isMapHovered ? 1.03 : 1.0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _isMapHovered
                                      ? primaryAccentPink.withValues(
                                          alpha: 0.15)
                                      : const Color(0xFFFFE4E1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.map_rounded,
                                  color: _isMapHovered
                                      ? primaryAccentPink
                                      : const Color(0xFFFF4A73),
                                  size: 26,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "Safe Path\nNavigator",
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: titleTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Find safe routes",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: subTextColor,
                                ),
                              ),
                              if (_isMapHovered)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: primaryAccentPink.withValues(
                                        alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Explore →",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: primaryAccentPink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2️⃣ Eycon Cloud Reputation (Rose Gold)
                  MouseRegion(
                    onEnter: (_) => setState(() => _isReputationHovered = true),
                    onExit: (_) => setState(() => _isReputationHovered = false),
                    child: GestureDetector(
                      onTap: () => _openReputationSearchShield(context),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: _isReputationHovered
                              ? LinearGradient(
                                  colors: [
                                    cardColor,
                                    softRoseGold.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: _isReputationHovered ? null : cardColor,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: _isReputationHovered
                                ? softRoseGold
                                : borderColor,
                            width: _isReputationHovered ? 2 : 1.5,
                          ),
                          boxShadow: _isReputationHovered
                              ? [
                                  BoxShadow(
                                    color: softRoseGold.withValues(alpha: 0.2),
                                    blurRadius: 25,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 10),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Transform.scale(
                          scale: _isReputationHovered ? 1.03 : 1.0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _isReputationHovered
                                      ? softRoseGold.withValues(alpha: 0.15)
                                      : const Color(0xFFE6E6FA),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.shield_rounded,
                                  color: _isReputationHovered
                                      ? softRoseGold
                                      : softRoseGold,
                                  size: 26,
                                ),
                              ),
                              Text(
                                "Eycon Cloud\nReputation",
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: titleTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Check any number",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: subTextColor,
                                ),
                              ),
                              if (_isReputationHovered)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: softRoseGold.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Search →",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: softRoseGold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3️⃣ AI Safety Insights (Purple)
                  MouseRegion(
                    onEnter: (_) => setState(() => _isAIHovered = true),
                    onExit: (_) => setState(() => _isAIHovered = false),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SafetyInsightsScreen(
                              latitude: 24.8607,
                              longitude: 67.0011,
                            ),
                          ),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: _isAIHovered
                              ? LinearGradient(
                                  colors: [
                                    cardColor,
                                    Colors.purple.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: _isAIHovered ? null : cardColor,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: _isAIHovered ? Colors.purple : borderColor,
                            width: _isAIHovered ? 2 : 1.5,
                          ),
                          boxShadow: _isAIHovered
                              ? [
                                  BoxShadow(
                                    color: Colors.purple.withValues(alpha: 0.2),
                                    blurRadius: 25,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 10),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Transform.scale(
                          scale: _isAIHovered ? 1.03 : 1.0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _isAIHovered
                                      ? Colors.purple.withValues(alpha: 0.15)
                                      : const Color(0xFFF0E6FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.air_rounded,
                                  color: Colors.purple,
                                  size: 26,
                                ),
                              ),
                              Text(
                                "AI Safety\nInsights",
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: titleTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Smart route analysis",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: subTextColor,
                                ),
                              ),
                              if (_isAIHovered)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Analyze →",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: Colors.purple,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
<<<<<<< HEAD

                  // 4️⃣ Track Journey (Green) - NEW CARD
                  MouseRegion(
                    onEnter: (_) => setState(() => _isTrackHovered = true),
                    onExit: (_) => setState(() => _isTrackHovered = false),
                    child: GestureDetector(
                      onTap: _navigateToTrackJourney,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: _isTrackHovered
                              ? LinearGradient(
                                  colors: [
                                    cardColor,
                                    Colors.green.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: _isTrackHovered ? null : cardColor,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: _isTrackHovered
                                ? Colors.green
                                : borderColor,
                            width: _isTrackHovered ? 2 : 1.5,
                          ),
                          boxShadow: _isTrackHovered
                              ? [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.2),
                                    blurRadius: 25,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 10),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Transform.scale(
                          scale: _isTrackHovered ? 1.03 : 1.0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _isTrackHovered
                                      ? Colors.green.withValues(alpha: 0.15)
                                      : const Color(0xFFE8F5E9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  color: Colors.green,
                                  size: 26,
                                ),
                              ),
                              Text(
                                "Track\nJourney",
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: titleTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Share live location",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: subTextColor,
                                ),
                              ),
                              if (_isTrackHovered)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Start →",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
=======
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
                ],
              ),
              const SizedBox(height: 20),

              // ─── RECENT ACTIVITY ───
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "System Status",
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: titleTextColor,
                            ),
                          ),
                          Text(
                            "All security protocols active",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: subTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Secure",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard() {
    final isDark = widget.isDarkMode;
    final titleTextColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF4A2E35);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.1),
            Colors.blue.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/admin');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Panel',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: titleTextColor,
                        ),
                      ),
                      Text(
                        'Manage reports, users & emergencies',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Admin',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.blue,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── HELPER WIDGETS ───

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    final titleTextColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF4A2E35);
    final subTextColor =
        isDark ? const Color(0xFFB3929D) : const Color(0xFF7A5864);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF321622).withValues(alpha: 0.3)
              : const Color(0xFFFFF0F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFFFFD1DC).withValues(alpha: 0.08)
                : const Color(0xFFE8CBD4),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: titleTextColor,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: subTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}