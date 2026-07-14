import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SpamAlertScreen extends StatelessWidget {
  final String incomingNumber;
  final String detectionReason;
  final String severity;

  const SpamAlertScreen({
    super.key,
    required this.incomingNumber,
    required this.detectionReason,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    Color severityColor = severity == "CRITICAL" || severity == "HIGH"
        ? Colors.redAccent
        : Colors.orangeAccent;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // 🚨 Shield Animation Glow Layout
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: severityColor.withValues(alpha: 0.05),
                  border: Border.all(
                      color: severityColor.withValues(alpha: 0.2), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: severityColor.withValues(alpha: 0.1),
                      blurRadius: 50,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Icon(
                  Icons.gpp_bad_rounded,
                  color: severityColor,
                  size: 90,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1.05, 1.05),
                  duration: 800.ms),

              const SizedBox(height: 40),

              Text(
                "SPAM DETECTED",
                style: GoogleFonts.orbitron(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: severityColor,
                  letterSpacing: 3,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                incomingNumber,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  detectionReason,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ),

              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Dismiss",
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: severityColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                  "$incomingNumber successfully added to blacklist.")),
                        );
                        Navigator.pop(context);
                      },
                      child: Text(
                        "Block Number",
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
