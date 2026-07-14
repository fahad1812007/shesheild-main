import 'package:flutter/material.dart';

class ScreenUtils {
  // Check if device is mobile (width < 600)
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  // Check if device is tablet or desktop (width >= 600)
  static bool isTabletOrDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600;
  }

  // Get device type string
  static String getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 'mobile';
    if (width < 1024) return 'tablet';
    return 'desktop';
  }
}