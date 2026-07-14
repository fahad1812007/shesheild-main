import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sheshield/features/navigation/main_wrapper.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';


class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _isProcessing = false;

  static const Color deepMidnightBg = Color(0xFF0F080A);   
  static const Color tacticalCardBg = Color(0xFF1B0F14);   
  static const Color primaryNeonPink = Color(0xFFFF4A73);  
  static const Color softRoseGold = Color(0xFFB76E79);     

  Future<void> _handleRegister() async {
    if (_formKey.currentState == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();

    User? user = await AuthService().register(name, email, password);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (user != null) {
      // ✅ IMPORTANT: Set user as logged in after registration
      final currentProfile = ref.read(userProfileProvider);
      final userService = ref.read(userServiceProvider);
      
      // Update profile with login status
      final updatedProfile = userService.setLoggedIn(
        currentProfile,
        name,
        email,
        phone.isNotEmpty ? phone : '+1 234 567 8900',
      );
      
      ref.read(userProfileProvider.notifier).state = updatedProfile;
      
      _showStatusSnackBar("Registration Successful! Welcome $name!", isError: false);
      
      // Navigate to home directly (not login)
   Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const MainWrapper()),
);
    } else {
      _showStatusSnackBar("Registration Failed! Email might be in use.", isError: true);
    }
  }

  void _showStatusSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: tacticalCardBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: isError ? primaryNeonPink : softRoseGold, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        content: Row(
          children: [
            Icon(
              isError ? Icons.gpp_bad_rounded : Icons.gpp_good_rounded, 
              color: isError ? primaryNeonPink : softRoseGold, 
              size: 20
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: deepMidnightBg,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryNeonPink.withValues(alpha: 0.1),
              ),
            ),
          ).animate().fadeIn(duration: 800.ms),

          Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 26.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: tacticalCardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: primaryNeonPink.withValues(alpha: 0.3), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: primaryNeonPink.withValues(alpha: 0.25),
                            blurRadius: 25,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Icon(Icons.person_add_rounded, size: 42, color: primaryNeonPink),
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    
                    const SizedBox(height: 18),
                    
                    Text(
                      "CREATE ACCOUNT",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      "Initialize Safira Security Grid Identity Protocol", 
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12, 
                        color: softRoseGold, 
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3
                      )
                    ),
                    
                    const SizedBox(height: 35),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: tacticalCardBg.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _nameController,
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                                keyboardType: TextInputType.name,
                                decoration: _customInputDecoration("Identity Full Name", Icons.face_rounded),
                                validator: (val) => (val == null || val.isEmpty) ? "Identity parameter required" : null,
                              ),
                              
                              const SizedBox(height: 20),

                              TextFormField(
                                controller: _emailController,
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                                keyboardType: TextInputType.emailAddress,
                                decoration: _customInputDecoration("Network Email Key", Icons.mail_outline_rounded),
                                validator: (val) => (val == null || val.isEmpty || !val.contains('@')) 
                                    ? "Provide a valid infrastructure key" 
                                    : null,
                              ),
                              
                              const SizedBox(height: 20),

                              TextFormField(
                                controller: _phoneController,
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                                keyboardType: TextInputType.phone,
                                decoration: _customInputDecoration("Phone Number", Icons.phone_outlined),
                                validator: (val) => (val == null || val.isEmpty) ? "Phone number required" : null,
                              ),
                              
                              const SizedBox(height: 20),
                              
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: "Create Security Passcode",
                                  labelStyle: GoogleFonts.poppins(color: softRoseGold, fontSize: 12),
                                  prefixIcon: const Icon(Icons.terminal_rounded, color: primaryNeonPink, size: 18),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, 
                                      color: softRoseGold, 
                                      size: 18
                                    ),
                                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  ),
                                  floatingLabelStyle: GoogleFonts.poppins(color: primaryNeonPink),
                                  alignLabelWithHint: true,
                                  enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white12)),
                                  focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink, width: 1.5)),
                                  errorBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink)),
                                  focusedErrorBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink, width: 1.5)),
                                  errorStyle: GoogleFonts.poppins(color: primaryNeonPink, fontSize: 11),
                                ),
                                validator: (val) => (val == null || val.length < 6) 
                                    ? "Passcode protocol requires 6+ keys" 
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 35),

                    _isProcessing
                        ? const Center(child: CircularProgressIndicator(color: primaryNeonPink))
                        : Container(
                            width: screenSize.width,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [primaryNeonPink, softRoseGold],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryNeonPink.withValues(alpha: 0.35),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              onPressed: _handleRegister,
                              child: Text(
                                "INITIALIZE SYSTEM REGISTRATION",
                                style: GoogleFonts.spaceGrotesk(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  letterSpacing: 1.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ).animate(onPlay: (c) => c.repeat()).shimmer(delay: 4.seconds, duration: 1800.ms, color: Colors.white24),

                    const SizedBox(height: 24),

                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                      child: Text(
                        "Already verified? Access Login Terminal Panel",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12, 
                          color: primaryNeonPink, 
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(color: softRoseGold, fontSize: 12),
      prefixIcon: Icon(icon, color: primaryNeonPink, size: 18),
      floatingLabelStyle: GoogleFonts.poppins(color: primaryNeonPink),
      alignLabelWithHint: true,
      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white12)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink, width: 1.5)),
      errorBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink)),
      focusedErrorBorder: const UnderlineInputBorder(borderSide: BorderSide(color: primaryNeonPink, width: 1.5)),
      errorStyle: GoogleFonts.poppins(color: primaryNeonPink, fontSize: 11),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}