import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; // 🛰️ Added Firestore Link
import 'package:sheshield/features/auth/register_screen.dart';
import 'package:sheshield/services/emergency_service.dart';

class EmergencyContactsScreen extends StatefulWidget {
  final bool isDark;
  const EmergencyContactsScreen({super.key, required this.isDark});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  
  String _selectedRelation = 'Guardian';
  bool _isLoading = true;
  bool _isNodeConfigured = false; 
  bool _isUserAuthenticated = false;

  // ─── THEME CONFIGURATION ───
  static const Color deepMidnightBg = Color(0xFF0F080A);   
  static const Color tacticalCardBg = Color(0xFF1B0F14);   
  static const Color primaryNeonPink = Color(0xFFFF4A73);  
  static const Color softRoseGold = Color(0xFFB76E79);     

  final List<String> _relations = ['Guardian', 'Father', 'Mother', 'Brother', 'Sister', 'Partner', 'Authority'];

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  // 🔒 SECURITY CHECK + FIRESTORE TELEMETRY LOAD
  Future<void> _checkAuthAndLoadData() async {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      setState(() {
        _isUserAuthenticated = false;
        _isLoading = false;
      });
      return;
    }

    try {
      // 📥 Fetch data matching current user's unique identification key (UID)
      final DocumentSnapshot customNodeDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('security_node')
          .doc('primary')
          .get();

      if (customNodeDoc.exists && customNodeDoc.data() != null) {
        final data = customNodeDoc.data() as Map<String, dynamic>;
        
        setState(() {
          _nameController.text = data['emergency_name'] ?? '';
          _phoneController.text = data['emergency_phone'] ?? '';
          _selectedRelation = data['emergency_relation'] ?? 'Guardian';
          _isNodeConfigured = _phoneController.text.isNotEmpty && _nameController.text.isNotEmpty;
          _isUserAuthenticated = true;
          _isLoading = false;
        });
      } else {
        // Doc exists nahi karta matlab node configured nahi hy
        setState(() {
          _isNodeConfigured = false;
          _isUserAuthenticated = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      _showStatusNotification("ERROR SYNCING MATRIX: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  // 📤 INJECT DATA TO USER SPECIFIC CLOUD LOCATION
  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('security_node')
          .doc('primary')
          .set({
        'emergency_name': _nameController.text.trim(),
        'emergency_phone': _phoneController.text.trim(),
        'emergency_relation': _selectedRelation,
        'synchronizedAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _isNodeConfigured = true;
        _isLoading = false;
      });

      _showStatusNotification("SECURE MATRIX LINK ESTABLISHED", isError: false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showStatusNotification("MATRIX INJECTION FAILED", isError: true);
    }
  }

  // 🗑️ DE-AUTHORIZE & WIPE USER SPECIFIC NODE
  Future<void> _clearNode() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('security_node')
          .doc('primary')
          .delete();

      setState(() {
        _nameController.clear();
        _phoneController.clear();
        _selectedRelation = 'Guardian';
        _isNodeConfigured = false;
        _isLoading = false;
      });

      _showStatusNotification("SECURE NODE DE-AUTHORIZED", isError: true);
    } catch (e) {
      setState(() => _isLoading = false);
      _showStatusNotification("DE-AUTHORIZATION FAILED", isError: true);
    }
  }

  void _showStatusNotification(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: tacticalCardBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: isError ? Colors.redAccent : primaryNeonPink, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        content: Row(
          children: [
            Icon(isError ? Icons.gpp_bad_rounded : Icons.gpp_good_rounded, color: isError ? Colors.redAccent : primaryNeonPink, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                msg, 
                style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5)
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepMidnightBg,
      appBar: AppBar(
        title: Text(
          !_isUserAuthenticated 
              ? "SECURITY LOCKDOWN" 
              : (_isNodeConfigured ? "SECURE NODE CENTER" : "INITIALIZE NODE"), 
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 18, color: Colors.white)
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryNeonPink))
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: !_isUserAuthenticated
                    ? _buildUnauthorizedLockoutCard() 
                    : (_isNodeConfigured 
                        ? _buildActiveNodeDashboard() 
                        : _buildSetupForm()),         
              ),
            ),
    );
  }

  Widget _buildUnauthorizedLockoutCard() {
    return Center(
      key: const ValueKey("LockoutCard"),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: tacticalCardBg.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: primaryNeonPink.withValues(alpha: 0.2), width: 1.5),
              boxShadow: [BoxShadow(color: primaryNeonPink.withValues(alpha: 0.1), blurRadius: 30, spreadRadius: 2)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent.withValues(alpha: 0.05)),
                    ).animate(onPlay: (c) => c.repeat()).scale(begin: const Offset(1.0, 1.0), end: const Offset(1.4, 1.4), duration: 2.5.seconds).fadeOut(),
                    Container(
                      width: 65, height: 65,
                      decoration: BoxDecoration(
                        color: deepMidnightBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.6), width: 1.5),
                      ),
                      child: const Icon(Icons.lock_person_rounded, size: 28, color: Colors.redAccent),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  "ENCRYPTION BLOCKED", 
                  style: GoogleFonts.spaceGrotesk(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 2)
                ),
                const SizedBox(height: 12),
                Text(
                  "Safira identity signature not found. Initialize or synchronize your system core registration terminal to unlock tactical backup arrays.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 12, color: softRoseGold, height: 1.5),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(colors: [Color(0xFFD32F2F), primaryNeonPink]),
                    boxShadow: [BoxShadow(color: primaryNeonPink.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 4))],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent, 
                      shadowColor: Colors.transparent, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("INITIALIZE PROTOCOL", style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
                        const SizedBox(width: 8),
                        const Icon(Icons.terminal_rounded, color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: Curves.elasticOut);
  }

  Widget _buildSetupForm() {
    return SingleChildScrollView(
      key: const ValueKey("SetupForm"),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tacticalCardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryNeonPink.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.satellite_alt_rounded, color: primaryNeonPink, size: 24).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      "No secure transmission node setup detected. Link a verified contact vector to initialize telemetry sync.",
                      style: GoogleFonts.poppins(fontSize: 12, color: softRoseGold, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 35),
            Text("TRUSTED OPERATOR NAME", style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: primaryNeonPink, letterSpacing: 1)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
              decoration: _inputStyle("Enter handler proxy identification", Icons.person_outline_rounded),
              validator: (v) => (v == null || v.isEmpty) ? "Operator identification parameter empty" : null,
            ),
            const SizedBox(height: 24),
            Text("SECURE BACKUP PHONE LINE", style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: primaryNeonPink, letterSpacing: 1)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
              decoration: _inputStyle("e.g. 03001234567", Icons.terminal_rounded),
              validator: (v) => (v == null || v.length < 10) ? "Terminal code connection insecure" : null,
            ),
            const SizedBox(height: 24),
            Text("RELATIONAL PROTOCOL TAG", style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: primaryNeonPink, letterSpacing: 1)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: tacticalCardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedRelation,
                  dropdownColor: tacticalCardBg,
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down_rounded, color: primaryNeonPink),
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                  items: _relations.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() => _selectedRelation = newValue!);
                  },
                ),
              ),
            ),
            const SizedBox(height: 45),
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(colors: [primaryNeonPink, softRoseGold]),
                boxShadow: [BoxShadow(color: primaryNeonPink.withValues(alpha: 0.25), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
                onPressed: _saveContact,
                child: Text("INJECT TO CORE MATRIX", style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 13)),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
    );
  }

  Widget _buildActiveNodeDashboard() {
    return Column(
      key: const ValueKey("ActiveDashboard"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 110, height: 110,
                decoration: BoxDecoration(shape: BoxShape.circle, color: primaryNeonPink.withValues(alpha: 0.05)),
              ).animate(onPlay: (c) => c.repeat()).scale(begin: const Offset(1.0, 1.0), end: const Offset(1.6, 1.6), duration: 2.seconds, curve: Curves.easeInOut).fadeOut(), 
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: tacticalCardBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryNeonPink, width: 2),
                  boxShadow: [BoxShadow(color: primaryNeonPink.withValues(alpha: 0.3), blurRadius: 20)],
                ),
                child: const Icon(Icons.gpp_good_rounded, size: 36, color: primaryNeonPink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "SECURE SYSTEM NETWORK ON-LINE", 
          style: GoogleFonts.spaceGrotesk(color: primaryNeonPink, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5)
        ),
        const SizedBox(height: 30),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: tacticalCardBg.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  _buildDashboardRow("IDENT NODE", _nameController.text, Icons.shield_outlined), 
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white10)),
                  _buildDashboardRow("COMMS PROXY", _phoneController.text, Icons.phonelink_ring_rounded),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white10)),
                  _buildDashboardRow("PROTOCOL", _selectedRelation.toUpperCase(), Icons.hub_outlined),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
        const SizedBox(height: 35),
        Text("RUN PIPELINE DIAGNOSTICS", style: GoogleFonts.spaceGrotesk(fontSize: 11, color: softRoseGold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => EmergencyService.triggerAbsoluteSOS(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: tacticalCardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryNeonPink.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bolt_rounded, color: primaryNeonPink, size: 18),
                      const SizedBox(width: 8),
                      Text("TEST SOS SYSTEM", style: GoogleFonts.spaceGrotesk(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: _clearNode,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 60, height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D1217),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.no_sim_rounded, color: Colors.redAccent, size: 18),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDashboardRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryNeonPink, size: 20),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.spaceGrotesk(fontSize: 10, color: softRoseGold, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
            const SizedBox(height: 2),
            Text(value, style: GoogleFonts.poppins(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  InputDecoration _inputStyle(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: softRoseGold.withValues(alpha: 0.4), fontSize: 13),
      prefixIcon: Icon(icon, color: primaryNeonPink, size: 18),
      filled: true,
      fillColor: tacticalCardBg,
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.03))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: primaryNeonPink, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
      errorStyle: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 11),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}