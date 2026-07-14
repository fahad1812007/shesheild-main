// lib/views/safety_checkin_view.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/safety_checkin_service.dart';

class SafetyCheckinView extends StatefulWidget {
  const SafetyCheckinView({super.key});

  @override
  State<SafetyCheckinView> createState() => _SafetyCheckinViewState();
}

class _SafetyCheckinViewState extends State<SafetyCheckinView> {
  DateTime? _deadline;
  bool _checkinActive = false;
  bool _contactConfigured = false;
  bool _loading = true;
  bool _sendingTestAlert = false;

  final _phoneController = TextEditingController();

  static const Color _brandPink = Color(0xFFFF1493);

  @override
  void initState() {
    super.initState();
    _restoreState();
  }

  String get _currentUserName {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? "User";
  }

  Future<void> _restoreState() async {
    final configured = await SafetyCheckinService.isContactConfigured();
    final deadline = await SafetyCheckinService.getActiveDeadline();
    if (configured) {
      final contact = await SafetyCheckinService.getContact();
      _phoneController.text = contact['phone'] ?? '';
    }
    setState(() {
      _contactConfigured = configured;
      _deadline = deadline;
      _checkinActive = deadline != null;
      _loading = false;
    });
  }

  Future<void> _saveContact() async {
    if (_phoneController.text.trim().isEmpty) {
      _showSnack("Please enter emergency contact number");
      return;
    }

    await SafetyCheckinService.saveEmergencyContact(
      phone: _phoneController.text.trim(),
      userName: _currentUserName,
    );

    setState(() {
      _contactConfigured = true;
    });

    if (mounted) {
      _showSnack("Emergency contact saved successfully.");
    }
  }

  Future<void> _pickTimeAndStart() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime == null) return;

    final now = DateTime.now();
    var deadline = DateTime(
      now.year,
      now.month,
      now.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    if (deadline.isBefore(now)) {
      deadline = deadline.add(const Duration(days: 1));
    }

    await SafetyCheckinService.startCheckin(deadline);
    setState(() {
      _deadline = deadline;
      _checkinActive = true;
    });
  }

  Future<void> _confirmArrived() async {
    await SafetyCheckinService.confirmArrivedSafely();
    setState(() {
      _deadline = null;
      _checkinActive = false;
    });
    if (mounted) _showSnack("Check-in cancelled — glad you're safe! 🎉");
  }

  Future<void> _sendTestAlert() async {
    setState(() => _sendingTestAlert = true);
    try {
      await SafetyCheckinService.sendAlertNow();
      if (mounted) {
        _showSnack(
          "WhatsApp opened with your emergency message.",
        );
      }
    } finally {
      if (mounted) setState(() => _sendingTestAlert = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.cardColor;
    final borderColor = theme.dividerColor;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Safety Check-in"),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.textTheme.bodyLarge?.color,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_contactConfigured) ...[
              _buildCard(
                cardColor: cardColor,
                borderColor: borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Emergency Contact",
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Enter the WhatsApp number of your emergency contact. "
                      "If you don't check in before the selected time, a WhatsApp message containing your current location will be prepared.",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneController,
                label: "Emergency contact number",
                hint: "e.g. 923001234567",
                keyboardType: TextInputType.phone,
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              const SizedBox(height: 12),
              const SizedBox(height: 20),
              _buildPrimaryButton(
                label: "Save Emergency Contact",
                onPressed: _saveContact,
              ),
            ] else if (!_checkinActive) ...[
              _buildCard(
                cardColor: cardColor,
                borderColor: borderColor,
                child: Column(
                  children: [
                    Icon(Icons.timer_outlined, color: _brandPink, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      "Set your expected arrival time. If you don't press 'I've Arrived Safely' before the selected time, WhatsApp will open with your current location already attached so you can quickly send it to your emergency contact",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildPrimaryButton(
                label: "Set Check-in Time",
                icon: Icons.timer,
                onPressed: _pickTimeAndStart,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _sendingTestAlert ? null : _sendTestAlert,
                icon: _sendingTestAlert
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(
                    _sendingTestAlert ? "Sending..." : "Send Test Alert Now"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _brandPink,
                  side: BorderSide(color: _brandPink.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Use this button to preview the emergency WhatsApp message.",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => setState(() => _contactConfigured = false),
                child: const Text("Change emergency contact"),
              ),
            ] else ...[
              _buildCard(
                cardColor: cardColor,
                borderColor: borderColor,
                child: Column(
                  children: [
                    Icon(Icons.shield_moon_outlined,
                        color: _brandPink, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      "Checked in until",
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${_deadline!.hour.toString().padLeft(2, '0')}:"
                      "${_deadline!.minute.toString().padLeft(2, '0')}",
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 32,
                        color: _brandPink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildPrimaryButton(
                label: "I've Arrived Safely",
                icon: Icons.check_circle_outline,
                onPressed: _confirmArrived,
                color:
                    isDark ? const Color(0xFF2E7D32) : const Color(0xFF43A047),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required Color cardColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: child,
    );
  }

<<<<<<< HEAD
=======
  // Widget _buildStep(Color color, String number, String text) {
  //   return Padding(
  //     padding: const EdgeInsets.only(top: 6),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(number,
  //             style: TextStyle(color: color, fontWeight: FontWeight.bold)),
  //         const SizedBox(width: 6),
  //         Expanded(
  //           child: Text(text, style: TextStyle(color: color, fontSize: 13)),
  //         ),
  //       ],
  //     ),
  //   );
  // }

>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required Color cardColor,
    required Color borderColor,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _brandPink, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    Color? color,
  }) {
    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon != null
            ? Icon(icon, color: Colors.white)
            : const SizedBox.shrink(),
        label: Text(
          label,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? _brandPink,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
