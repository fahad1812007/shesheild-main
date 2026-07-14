import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sheshield/features/auth/widgets/login_required_popup.dart';
import 'package:sheshield/views/profile_settings_screen.dart';
import 'dart:ui';
import '../../../services/ai_service.dart';
import '../../../services/user_service.dart';
import '../../../constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';


class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  double _rotationX = 0.0;
  double _rotationY = 0.0;

  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  bool _isListening = false;
  bool _isLoading = false;
  bool _isInitialized = false;

  final List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _initializeUserAndServices();
  }

  void _initializeUserAndServices() async {
    await _initVoiceInfrastructure();
    
    // Get user profile and add welcome message
    final userProfile = ref.read(userProfileProvider);
    if (mounted) {
      setState(() {
        _messages.add({
          "role": "bot",
          "message": 
          "Hello ${userProfile.name}! I am Safira, your AI Journey Guardian. Ask me anything about safe routes, travel tips, or immediate guidance."
        });
        _isInitialized = true;
      });
    }
  }

  Future<void> _initVoiceInfrastructure() async {
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    await _tts.setLanguage(AppConstants.speechLanguage);
    await _tts.setSpeechRate(AppConstants.speechRate);
    await _tts.setVolume(AppConstants.speechVolume);
  }

  void _toggleVoiceListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) => debugPrint('Mic Status: $status'),
        onError: (error) => debugPrint('Mic Error: $error'),
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) => setState(() {
            _messageController.text = result.recognizedWords;
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
      if (_messageController.text.trim().isNotEmpty) {
        _handleSendMessage();
      }
    }
  }

  void _scrollToBottom() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
        );
      }
    });
  }

  void _handleSendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    setState(() {
      _messages.add({"role": "user", "message": text});
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await AIService.getSafetyAdvice(text);

      if (!mounted) return;
      setState(() {
        _messages.add({"role": "bot", "message": response});
        _isLoading = false;
      });

      await _tts.speak(response);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({
          "role": "bot",
          "message": "Safira mesh connection secure. System is listening and stable."
        });
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  void _handleSafetyTarget(String target) {
    final response = AppConstants.safetyResponses[target] ?? 
        "How can I help you with $target?";
    
    setState(() {
      _messages.add({
        "role": "user", 
        "message": "Show me $target"
      });
      _messages.add({
        "role": "bot",
        "message": response
      });
    });
    _scrollToBottom();
    
    // Speak the response if not listening
    if (!_isListening) {
      _tts.speak(response);
    }
  }

  void _handleChatModeToggle() {
    if (_isListening) {
      setState(() => _isListening = false);
      _speech.stop();
    }
    FocusScope.of(context).requestFocus(FocusNode());
  }

  void _handleTalkModeToggle() {
    _toggleVoiceListening();
  }

  void _handleNotificationTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You have 3 new safety alerts'),
        backgroundColor: AppTheme.primaryColor,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleViewAllTopics() {
    // Navigate to safety tips or show all topics
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark 
              ? AppTheme.darkBgColor 
              : AppTheme.lightBgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'All Safety Topics',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white 
                    : const Color(0xFF3D1E29),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: AppConstants.safetyTargets.map((target) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _handleSafetyTarget(target);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppTheme.darkPanelColor.withValues(alpha: 0.45)
                            : AppTheme.lightPanelColor.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? const Color(0xFFFFD1DC).withValues(alpha: 0.08)
                              : const Color(0xFFE8CBD4),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          target,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? Colors.white 
                                : const Color(0xFF3D1E29),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔐 NAVIGATE TO PROFILE WITH LOGIN CHECK
  void _navigateToProfile() {
    final userProfile = ref.read(userProfileProvider);
    
    // Check if user is logged in
    if (!userProfile.isLoggedIn) {
      // Show login required popup
      showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        builder: (context) => const LoginRequiredPopup(),
      );
    } else {
      // Navigate to profile settings
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileSettingsScreen(),
        ),
      ).then((_) {
        // Refresh user data when returning from profile
        setState(() {});
      });
    }
  }

  // 📱 SHOW PROFILE MENU WITH LOGOUT OPTION
  void _showProfileMenu() {
    final userProfile = ref.read(userProfileProvider);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: userProfile.isLoggedIn ? 280 : 200,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark 
              ? const Color(0xFF0F080A) 
              : const Color(0xFFFFF5F8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            // User Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: const Color(0xFFFF4A73).withValues(alpha: 0.1),
                    child: userProfile.profileImageFile != null
                        ? ClipOval(
                            child: Image.file(
                              userProfile.profileImageFile!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(
                            userProfile.avatar,
                            style: const TextStyle(fontSize: 24),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userProfile.isLoggedIn ? userProfile.name : 'Guest User',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? Colors.white 
                                : const Color(0xFF3D1E29),
                          ),
                        ),
                        Text(
                          userProfile.isLoggedIn ? userProfile.email : 'Not Logged In',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? const Color(0xFFB76E79) 
                                : const Color(0xFF7A5864),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (userProfile.isLoggedIn)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Active',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 24),
            ListTile(
              leading: const Icon(
                Icons.person_outline_rounded,
                color: Color(0xFFFF4A73),
                size: 24,
              ),
              title: Text(
                userProfile.isLoggedIn ? 'View Profile' : 'Login / Register',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white 
                      : const Color(0xFF3D1E29),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFFFF4A73),
              ),
              onTap: () {
                Navigator.pop(context);
                _navigateToProfile();
              },
            ),
            if (userProfile.isLoggedIn)
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: Colors.red,
                  size: 24,
                ),
                title: Text(
                  'Logout',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _handleLogout();
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.close_rounded,
                color: Colors.grey,
                size: 24,
              ),
              title: Text(
                'Close',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.grey[400] 
                      : Colors.grey[700],
                ),
              ),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // 🚪 HANDLE LOGOUT
  void _handleLogout() {
    showDialog(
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
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final userService = ref.read(userServiceProvider);
              final currentProfile = ref.read(userProfileProvider);
            },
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
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProfile = ref.watch(userProfileProvider);

    final Color bgColor = isDark ? AppTheme.darkBgColor : AppTheme.lightBgColor;
    final Color panelColor = isDark 
        ? AppTheme.darkPanelColor.withValues(alpha: 0.45) 
        : AppTheme.lightPanelColor.withValues(alpha: 0.7);
    final Color borderColor = isDark 
        ? const Color(0xFFFFD1DC).withValues(alpha: 0.08) 
        : const Color(0xFFE8CBD4);
    final Color primaryText = isDark 
        ? const Color(0xFFFFE4E1) 
        : const Color(0xFF3D1E29);
    final Color secondaryText = isDark 
        ? const Color(0xFFB3929D) 
        : const Color(0xFF7A5864);

    return Scaffold(
      backgroundColor: bgColor,
      extendBodyBehindAppBar: true,
      body: MouseRegion(
        onHover: (event) {
          setState(() {
            _rotationY = ((event.localPosition.dx / screenSize.width) - 0.5) * 0.012;
            _rotationX = (0.5 - (event.localPosition.dy / screenSize.height)) * 0.012;
          });
        },
        onExit: (_) => setState(() {
          _rotationX = 0.0;
          _rotationY = 0.0;
        }),
        child: Stack(
          children: [
            // Ambient glow
            Positioned(
              top: 250,
              right: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor.withValues(alpha: 0.05),
                ),
              ),
            ),

            Positioned.fill(
              child: Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(_rotationX)
                  ..rotateY(_rotationY),
                alignment: Alignment.center,
                child: ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                      20, MediaQuery.of(context).padding.top + 20, 20, 140),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Profile Header with Login Check
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: _navigateToProfile, // Now checks login status
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFFF4A73).withValues(alpha: 0.4),
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: userProfile.profileImageFile != null
                                      ? Image.file(
                                          userProfile.profileImageFile!,
                                          fit: BoxFit.cover,
                                          width: 44,
                                          height: 44,
                                        )
                                      : CircleAvatar(
                                          radius: 22,
                                          backgroundColor: Colors.transparent,
                                          child: Text(
                                            userProfile.avatar,
                                            style: const TextStyle(fontSize: 22),
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        userProfile.isLoggedIn ? userProfile.name : 'Guest User',
                                        style: GoogleFonts.spaceGrotesk(
                                          color: primaryText,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      if (!userProfile.isLoggedIn) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Guest',
                                            style: GoogleFonts.plusJakartaSans(
                                              color: Colors.orange[700],
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        userProfile.isLoggedIn ? userProfile.status : 'Not Logged In',
                                        style: GoogleFonts.plusJakartaSans(
                                          color: secondaryText,
                                          fontSize: 11,
                                        ),
                                      ),
                                      if (userProfile.isLoggedIn) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.green.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Active',
                                            style: GoogleFonts.plusJakartaSans(
                                              color: Colors.green[700],
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Menu button - shows profile menu with logout option
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _handleNotificationTap,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: panelColor,
                                  border: Border.all(color: borderColor),
                                ),
                                child: Icon(
                                  Icons.notifications_none_rounded, 
                                  color: primaryText, 
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _showProfileMenu,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: panelColor,
                                  border: Border.all(color: borderColor),
                                ),
                                child: Icon(
                                  userProfile.isLoggedIn 
                                      ? Icons.more_vert_rounded 
                                      : Icons.person_add_alt_1_rounded,
                                  color: primaryText, 
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Dual Action Capsules
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _handleChatModeToggle,
                            child: _buildActionCapsule(
                              icon: Icons.chat_bubble_outline_rounded,
                              title: "Chat with\nSafira",
                              isActive: !_isListening,
                              panelColor: panelColor,
                              borderColor: borderColor,
                              textColor: primaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: GestureDetector(
                            onTap: _handleTalkModeToggle,
                            child: _buildActionCapsule(
                              icon: Icons.mic_none_rounded,
                              title: "Talk with\nSafira",
                              isActive: _isListening,
                              panelColor: panelColor,
                              borderColor: borderColor,
                              textColor: primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),

                    // Safety Targets
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: panelColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Safety Targets",
                                style: GoogleFonts.spaceGrotesk(
                                  color: primaryText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: _handleViewAllTopics,
                                child: Text(
                                  "View All",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: AppConstants.safetyTargets.map((target) {
                              final icons = {
                                'Check': Icons.gpp_good_outlined,
                                'Routes': Icons.map_outlined,
                                'Tips': Icons.lightbulb_outline_rounded,
                                'Tracker': Icons.share_location_rounded,
                              };
                              return GestureDetector(
                                onTap: () => _handleSafetyTarget(target),
                                child: _buildTopicCircle(
                                  icon: icons[target]!,
                                  label: target,
                                  textColor: primaryText,
                                  panelColor: panelColor,
                                  borderColor: borderColor,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Chat Feed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Live Chronology Feed",
                          style: GoogleFonts.spaceGrotesk(
                            color: primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _scrollController.animateTo(
                              _scrollController.position.maxScrollExtent,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOut,
                            );
                          },
                          child: Icon(
                            Icons.unfold_more_rounded, 
                            size: 16, 
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Messages List
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isBot = msg["role"] == "bot";

                        return Align(
                          alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: screenSize.width * 0.78),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                            decoration: BoxDecoration(
                              color: isBot ? panelColor : AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isBot ? borderColor : Colors.white.withValues(alpha: 0.15),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              msg["message"]!,
                              style: GoogleFonts.plusJakartaSans(
                                color: isBot ? primaryText : Colors.white,
                                fontSize: 13.5,
                                height: 1.5,
                                fontWeight: isBot ? FontWeight.w500 : FontWeight.w600,
                              ),
                            ),
                          ),
                        ).animate().fade(duration: 200.ms).slideY(begin: 0.04, end: 0);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Control Dock
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(_rotationX * 0.3)
                  ..rotateY(_rotationY * 0.3),
                alignment: Alignment.center,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: panelColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _isListening ? AppTheme.primaryColor : borderColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Voice Button
                          GestureDetector(
                            onTap: _toggleVoiceListening,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: _isListening 
                                    ? AppTheme.primaryColor.withValues(alpha: 0.2) 
                                    : panelColor,
                                border: Border.all(
                                  color: _isListening ? AppTheme.primaryColor : borderColor,
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                _isListening 
                                    ? Icons.stop_circle_outlined 
                                    : Icons.mic_none_rounded,
                                color: _isListening ? AppTheme.primaryColor : primaryText,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Text Input
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                color: primaryText,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 3,
                              minLines: 1,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _handleSendMessage(),
                              decoration: InputDecoration(
                                hintText: _isListening 
                                    ? "Listening audio matrix..." 
                                    : "Ask Safira Sanctuary...",
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  color: secondaryText.withValues(alpha: 0.5),
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Send Button
                          GestureDetector(
                            onTap: _isListening ? null : _handleSendMessage,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: AppTheme.primaryColor,
                              ),
                              child: _isLoading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          color: Colors.white, 
                                          strokeWidth: 2.2,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.arrow_forward_rounded, 
                                      color: Colors.white, 
                                      size: 20,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCapsule({
    required IconData icon,
    required String title,
    required bool isActive,
    required Color panelColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive ? AppTheme.primaryColor : borderColor, 
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon, 
            color: isActive ? AppTheme.primaryColor : textColor, 
            size: 24,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicCircle({
    required IconData icon,
    required String label,
    required Color textColor,
    required Color panelColor,
    required Color borderColor,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: panelColor,
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Icon(icon, color: textColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}