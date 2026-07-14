import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SafiraTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFFD1DC),
        primary: const Color(0xFFB76E79), // Rose Gold
        secondary: const Color(0xFFE6E6FA), // Lavender
      ),
      textTheme: GoogleFonts.poppinsTextTheme(), // Elegant typography
      scaffoldBackgroundColor: const Color(0xFFFDF8F9), // Soft peach/white
    );
  }
}