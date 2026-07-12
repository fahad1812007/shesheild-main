import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../main.dart'; // Global configuration context tracking import

class NeonButton extends ConsumerWidget {
  final String text;
  final VoidCallback onPressed;

  const NeonButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reading theme mode updates directly via Riverpod
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    // Dynamic styling map according to theme states
    final buttonBg = isDark ? const Color(0xFF4A1F26) : const Color(0xFFFFD1DC);
    final textLabelColor =
        isDark ? const Color(0xFFFFE4E1) : const Color(0xFF5A2A32);
    final shadowColor =
        const Color(0xFFFF1493).withValues(alpha: isDark ? 0.25 : 0.4);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonBg,
          foregroundColor: textLabelColor,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        ),
        onPressed: onPressed,
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textLabelColor,
                letterSpacing: 0.5)),
      ),
    );
  }
}
