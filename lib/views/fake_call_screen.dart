import 'dart:async';
// import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // States: 'setup' -> 'ringing' -> 'active'
  String _callState = 'setup';

  Timer? _vibrationTimer;
  Timer? _durationTimer;
  int _callDurationSeconds = 0;

  // Saved Contact States
  String _emergencyName = "Emergency Contact";
  String _emergencyPhone = "+1 (415) 555-2671";

  // UI Interactive Toggles
  bool _isMuted = false;
  bool _isSpeakerOn = false;

  @override
  void initState() {
    super.initState();
    _loadSavedContact();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _vibrationTimer?.cancel();
    _durationTimer?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // 💾 READ FROM SHARED_PREFERENCES
  void _loadSavedContact() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _emergencyName =
          prefs.getString('saved_emergency_name') ?? "Emergency Contact";
      _emergencyPhone =
          prefs.getString('saved_emergency_phone') ?? "+1 (415) 555-2671";
      _nameController.text = _emergencyName;
      _phoneController.text = _emergencyPhone;
    });
  }

  // 💾 WRITE TO SHARED_PREFERENCES
  void _saveContact() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Kindly enter valid contact details first.")),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_emergency_name', _nameController.text.trim());
    await prefs.setString(
        'saved_emergency_phone', _phoneController.text.trim());

    setState(() {
      _emergencyName = _nameController.text.trim();
      _emergencyPhone = _phoneController.text.trim();
    });

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // ignore: use_build_context_synchronously
        backgroundColor: Theme.of(context).colorScheme.secondary,
        content: const Text("Emergency Caller Profile Saved Successfully!",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // 🔊 INCOMING CALL INITIALIZATION
  void _triggerFakeCall() async {
    setState(() => _callState = 'ringing');

    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(UrlSource(
          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'));
    } catch (e) {
      debugPrint("Audio Play Error: $e");
    }

    _vibrationTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (await Vibration.hasVibrator() == true) {
        Vibration.vibrate(duration: 1000);
      }
    });
  }

  // 📞 ACTIVE PATTERN SWITCH
  void _acceptCall() {
    _audioPlayer.stop();
    _vibrationTimer?.cancel();

    setState(() {
      _callState = 'active';
      _callDurationSeconds = 0;
    });

    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _callDurationSeconds++;
      });
    });
  }

  // ❌ HANG UP / DISCONNECT
  void _hangUpCall() {
    _audioPlayer.stop();
    _vibrationTimer?.cancel();
    _durationTimer?.cancel();
    setState(() {
      _callState = 'setup';
      _isMuted = false;
      _isSpeakerOn = false;
    });
  }

  String _formatDuration(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 Dynamic theme state resolution (Bypasses hardcoded system styles)
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // Global theme bg support
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _routeInterface(theme, isDark),
      ),
    );
  }

  Widget _routeInterface(ThemeData theme, bool isDark) {
    switch (_callState) {
      case 'ringing':
        return _buildIncomingCallUI(theme, isDark);
      case 'active':
        return _buildActiveCallUI(theme, isDark);
      default:
        return _buildSetupUI(theme, isDark);
    }
  }

  // ─── INTERFACE A: SETUP MODULAR DESIGN WITH THEME DETECTION ───
  Widget _buildSetupUI(ThemeData theme, bool isDark) {
    final textColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF4A2E35);
    final subTextColor =
        isDark ? Colors.white54 : const Color(0xFF5A2A32).withValues(alpha: 0.7);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        key: const ValueKey('SetupInterfaceThemeMap'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Icon(Icons.gpp_good_rounded,
                    size: 70, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 16),
              Text(
                "GUARDIAN SIMULATION",
                textAlign: TextAlign.center,
                style: GoogleFonts.ubuntu(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: 1.5),
              ),
              const SizedBox(height: 10),
              Text(
                "Configure persistent smartphone interface simulation layers for sudden critical emergency diversions.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 13, color: subTextColor, height: 1.5),
              ),
              const SizedBox(height: 30),

              // Glassmorphic / Dynamic Matte Configuration Container Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.dividerColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("TARGET PROFILE CONFIG",
                        style: GoogleFonts.ubuntu(
                            color: theme.colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                    const SizedBox(height: 16),

                    // Caller Name Field
                    TextField(
                      controller: _nameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: "Display Identifier Name",
                        labelStyle: TextStyle(color: subTextColor),
                        prefixIcon: Icon(Icons.person, color: theme.hintColor),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: theme.dividerColor)),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: theme.colorScheme.primary, width: 2.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Caller Number Field
                    TextField(
                      controller: _phoneController,
                      style: TextStyle(color: textColor),
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: "Incoming Phone Number",
                        labelStyle: TextStyle(color: subTextColor),
                        prefixIcon: Icon(Icons.phone, color: theme.hintColor),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: theme.dividerColor)),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: theme.colorScheme.primary, width: 2.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save Profile Button
                    ElevatedButton.icon(
                      onPressed: _saveContact,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.scaffoldBackgroundColor,
                        foregroundColor: textColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: theme.dividerColor)),
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                      ),
                      icon: const Icon(Icons.save_rounded, size: 18),
                      label: const Text("SAVE EMERGENCY CONFIG"),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Core Trigger Action Button
              InkWell(
                onTap: _triggerFakeCall,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                            color: theme.colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 5))
                      ]),
                  child: Center(
                    child: Text(
                      "DEPLOY SIMULATOR",
                      style: GoogleFonts.ubuntu(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── INTERFACE B: HIGH-END STOCK INCOMING CALL (NATIVE EXPERIENCE) ───
  Widget _buildIncomingCallUI(ThemeData theme, bool isDark) {
    // Calling screens are typically immersive dark to replicate actual phone hardware panels
    final callingBg =
        isDark ? const Color(0xFF0B090C) : const Color(0xFFEFEFF4);
    final callerTextColor = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final subLabelsColor = isDark ? Colors.white38 : Colors.black45;

    return Container(
      color: callingBg,
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const SizedBox(height: 80),
              Text(
                "Incoming Call",
                style: GoogleFonts.inter(
                    fontSize: 14,
                    color: subLabelsColor,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 18),
              Text(
                _emergencyName,
                textAlign: TextAlign.center,
                style: GoogleFonts.ubuntu(
                    fontSize: 42,
                    fontWeight: FontWeight.w400,
                    color: callerTextColor),
              ),
              const SizedBox(height: 10),
              Text(
                _emergencyPhone,
                style: GoogleFonts.inter(
                    fontSize: 14, color: subLabelsColor, letterSpacing: 0.5),
              ),
            ],
          ),

          // Action Grid Buttons
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Decline Column
                Column(
                  children: [
                    InkWell(
                      onTap: _hangUpCall,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Color(0xFFE53935)),
                        child: const Icon(Icons.call_end,
                            color: Colors.white, size: 32),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text("Decline",
                        style: GoogleFonts.inter(
                            color: subLabelsColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500))
                  ],
                ),

                // Accept Column
                Column(
                  children: [
                    InkWell(
                      onTap: _acceptCall,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Color(0xFF2E7D32)),
                        child: const Icon(Icons.call,
                            color: Colors.white, size: 32),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text("Accept",
                        style: GoogleFonts.inter(
                            color: subLabelsColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500))
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // ─── INTERFACE C: NATIVE EXPERT ACTIVE CALL ───
  Widget _buildActiveCallUI(ThemeData theme, bool isDark) {
    final callingBg =
        isDark ? const Color(0xFF0B090C) : const Color(0xFFEFEFF4);
    final callerTextColor = isDark ? Colors.white : const Color(0xFF1C1C1E);
    // ignore: unused_local_variable
    final subLabelsColor = isDark ? Colors.white30 : Colors.black38;

    return Container(
      color: callingBg,
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 60.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header Status Duration Tracker
          Column(
            children: [
              const SizedBox(height: 40),
              Text(
                _emergencyName,
                textAlign: TextAlign.center,
                style: GoogleFonts.ubuntu(
                    fontSize: 40,
                    fontWeight: FontWeight.w400,
                    color: callerTextColor),
              ),
              const SizedBox(height: 12),
              Text(
                _formatDuration(_callDurationSeconds),
                style: GoogleFonts.inter(
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.black,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.5),
              ),
            ],
          ),

          // Grid Options Controller Dashboard
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _customCallActionBtn(
                      icon: _isMuted
                          ? Icons.mic_off_rounded
                          : Icons.mic_none_rounded,
                      label: "mute",
                      isActive: _isMuted,
                      isDark: isDark,
                      onTap: () => setState(() => _isMuted = !_isMuted)),
                  _customCallActionBtn(
                      icon: Icons.dialpad_rounded,
                      label: "keypad",
                      isActive: false,
                      isDark: isDark,
                      onTap: () {}),
                  _customCallActionBtn(
                      icon: _isSpeakerOn
                          ? Icons.volume_up_rounded
                          : Icons.volume_down_rounded,
                      label: "speaker",
                      isActive: _isSpeakerOn,
                      isDark: isDark,
                      onTap: () =>
                          setState(() => _isSpeakerOn = !_isSpeakerOn)),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _customCallActionBtn(
                      icon: Icons.add_call,
                      label: "add call",
                      isActive: false,
                      isDark: isDark,
                      onTap: () {}),
                  _customCallActionBtn(
                      icon: Icons.video_call_rounded,
                      label: "FaceTime",
                      isActive: false,
                      isDark: isDark,
                      onTap: () {}),
                  _customCallActionBtn(
                      icon: Icons.account_circle_rounded,
                      label: "contacts",
                      isActive: false,
                      isDark: isDark,
                      onTap: () {}),
                ],
              ),
            ],
          ),

          // Native Terminal End Button Execution
          InkWell(
            onTap: _hangUpCall,
            child: Container(
              width: 74,
              height: 74,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Color(0xFFE53935)),
              child: const Icon(Icons.call_end, color: Colors.white, size: 36),
            ),
          )
        ],
      ),
    );
  }

  Widget _customCallActionBtn(
      {required IconData icon,
      required String label,
      required bool isActive,
      required bool isDark,
      required VoidCallback onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? (isDark ? Colors.white : Colors.black)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.05)),
            ),
            child: Icon(icon,
                color: isActive
                    ? (isDark ? Colors.black : Colors.white)
                    : (isDark ? Colors.white70 : Colors.black),
                size: 28),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: GoogleFonts.inter(
              color: isDark ? Colors.white30 : Colors.black45,
              fontSize: 12,
              fontWeight: FontWeight.w400),
        )
      ],
    );
  }
}
