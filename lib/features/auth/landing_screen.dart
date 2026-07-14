import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/screen_utils.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/admin_login_screen.dart';

class LandingScreen extends ConsumerStatefulWidget {
  final bool isUserAuthenticated;
  const LandingScreen({super.key, required this.isUserAuthenticated});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isLoading = true;

  // ─── THEME COLORS ───
  static const Color deepBg = Color(0xFF0F080A);
  static const Color primaryPink = Color(0xFFFF4A73);
  static const Color softRoseGold = Color(0xFFB76E79);
  static const Color darkCardBg = Color(0xFF1B0F14);

  @override
  void initState() {
    super.initState();

    // ─── ANIMATION CONTROLLER ───
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // ─── AFTER 3 SECONDS, NAVIGATE TO LOGIN ───
    Timer(
      const Duration(seconds: 3),
      () {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _navigateToLogin();
      },
    );
  }

  // ─── NAVIGATE TO LOGIN SCREEN ───
  void _navigateToLogin() {
    if (!mounted) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = ScreenUtils.isMobile(context);

    // 🖥️ TABLET / DESKTOP -> Admin Login
    if (!isMobile) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
      );
    }
    // 📱 MOBILE -> User Login
    else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    // ─── FLASH/LANDING SCREEN ───
    return Scaffold(
      backgroundColor: deepBg,
      body: Stack(
        children: [
          // ─── BACKGROUND GRADIENT ───
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  Color(0xFF2D0A18),
                  deepBg,
                  deepBg,
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),

          // ─── GLOW EFFECTS ───
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primaryPink.withValues(alpha: 0.08),
                    primaryPink.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    softRoseGold.withValues(alpha: 0.06),
                    softRoseGold.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            ),
          ),

          // ─── MAIN CONTENT ───
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ─── SHIELD LOGO ───
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              primaryPink,
                              softRoseGold,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primaryPink.withValues(alpha: 0.4),
                              blurRadius: 50,
                              spreadRadius: 15,
                            ),
                            BoxShadow(
                              color: softRoseGold.withValues(alpha: 0.2),
                              blurRadius: 30,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.shield_rounded,
                            size: 65,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ).animate().fadeIn(duration: 600.ms).scale(
                      begin: const Offset(0.3, 0.3),
                      duration: 800.ms,
                      curve: Curves.elasticOut,
                    ),

                const SizedBox(height: 40),

                // ─── APP NAME ───
                Text(
                  "SHESHIELD",
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 6,
                    shadows: [
                      Shadow(
                        color: primaryPink.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0, curve: Curves.easeOut),

                const SizedBox(height: 12),

                // ─── TAGLINE ───
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: darkCardBg.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: primaryPink.withValues(alpha: 0.15),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    "✦ Your Safety Companion ✦",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: softRoseGold,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 4,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 500.ms)
                    .slideY(begin: 0.2, end: 0),

                const SizedBox(height: 16),

                // ─── SUBTITLE ───
                Text(
                  "Protect • Empower • Secure",
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white38,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 6,
                  ),
                ).animate().fadeIn(delay: 500.ms, duration: 400.ms),

                const SizedBox(height: 60),

                // ─── LOADING INDICATOR ───
                Column(
                  children: [
                    // Animated Progress Bar
                    Container(
                      width: screenSize.width * 0.4,
                      height: 2,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            widthFactor:
                                0.3 + 0.7 * (1 + _pulseController.value) / 2,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [
                                    primaryPink,
                                    softRoseGold,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Loading Text with Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: primaryPink.withValues(
                                  alpha: 0.4 +
                                      0.6 * (1 + _pulseController.value) / 2,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Loading",
                          style: GoogleFonts.poppins(
                            color: Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: softRoseGold.withValues(
                                  alpha: 0.4 +
                                      0.6 * (1 + _pulseController.value) / 2,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 40),

                // ─── VERSION ───
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "v3.0.0",
                    style: GoogleFonts.poppins(
                      color: Colors.white24,
                      fontSize: 9,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 2,
                    ),
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
