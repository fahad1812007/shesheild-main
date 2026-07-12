import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminFilesScreen extends StatelessWidget {
  const AdminFilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_rounded, size: 80, color: Colors.white54),
          const SizedBox(height: 20),
          Text(
            'Files Management',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage all uploaded files and documents',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}