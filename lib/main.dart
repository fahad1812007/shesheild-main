import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sheshield/features/auth/register_screen.dart';
import 'package:sheshield/services/fcm_service.dart';
import 'package:sheshield/services/safety_checkin_service.dart'; // ⏱️ NEW
import 'package:sheshield/views/safety_checkin_view.dart'; // ⏱️ NEW
<<<<<<< HEAD
import 'features/auth/landing_screen.dart';
import 'features/navigation/main_wrapper.dart';
import 'features/auth/login_screen.dart';
import 'views/ai_assistant_screen.dart';
import 'views/track_journey_screen.dart'; // ✅ Track Journey Import

// 🌓 Global Theme Provider jo poori app ke sary pages ko control karta hy
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
=======
import 'features/auth/landing_screen.dart'; 
import 'features/navigation/main_wrapper.dart';
import 'features/auth/login_screen.dart';
import 'views/ai_assistant_screen.dart';

// 🌓 Global Theme Provider jo poori app ke sary pages ko control karta hy
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_theme') ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (state == ThemeMode.light) {
      state = ThemeMode.dark;
      await prefs.setBool('is_dark_theme', true);
    } else {
      state = ThemeMode.light;
      await prefs.setBool('is_dark_theme', false);
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey: "AIzaSyBaP-hWg5rCRZ8fjoDBkm0uOtO4Y5ff_kM",
          appId: "1:466898686331:android:77e07199ac8eace1a9edde",
          messagingSenderId: "466898686331",
          projectId: "shesheild-695cb"));

<<<<<<< HEAD
=======
          
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
  await FCMService.initialize();
  await SafetyCheckinService.init(); // ⏱️ NEW: background check-in timer init

  // User ka login status check karna
  final user = FirebaseAuth.instance.currentUser;

  runApp(
    ProviderScope(
      child: SafiraApp(isUserAuthenticated: user != null),
    ),
  );
}

class SafiraApp extends ConsumerWidget {
  final bool isUserAuthenticated;
  const SafiraApp({super.key, required this.isUserAuthenticated});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Safira',
      debugShowCheckedModeBanner: false,
      themeMode: currentThemeMode,

      // 🌸 1. Complete Blush Light Theme Definition
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFFF5F7),
        cardColor: Colors.white,
        dividerColor: const Color(0xFFFFD1DC),
        hintColor: const Color(0xFFB76E79),
        textTheme: const TextTheme(
<<<<<<< HEAD
          bodyLarge:
              TextStyle(color: Color(0xFF4A2E35), fontWeight: FontWeight.bold),
=======
          bodyLarge: TextStyle(color: Color(0xFF4A2E35), fontWeight: FontWeight.bold),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          bodyMedium: TextStyle(color: Color(0xFF5A2A32)),
        ),
      ),

      // 🍇 2. Complete Midnight Dark Theme Definition
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A0B10),
        cardColor: const Color(0xFF2D1820),
        dividerColor: const Color(0xFFFF1493).withValues(alpha: 0.15),
        hintColor: const Color(0xFF8E7077),
        textTheme: const TextTheme(
<<<<<<< HEAD
          bodyLarge:
              TextStyle(color: Color(0xFFFFE4E1), fontWeight: FontWeight.bold),
=======
          bodyLarge: TextStyle(color: Color(0xFFFFE4E1), fontWeight: FontWeight.bold),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
          bodyMedium: TextStyle(color: Color(0xFFFFC0CB)),
        ),
      ),

      // 🔥 FIX: Ab app hamesha pehle LandingScreen (Flash Screen) par jaye gi
      home: LandingScreen(isUserAuthenticated: isUserAuthenticated),

      routes: {
<<<<<<< HEAD
        '/landing': (context) =>
            LandingScreen(isUserAuthenticated: isUserAuthenticated),
=======
        '/landing': (context) => LandingScreen(isUserAuthenticated: isUserAuthenticated),
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const MainWrapper(),
        '/ai_assistant': (context) => const AIAssistantScreen(),
        '/register': (context) => const RegisterScreen(),
        '/safety_checkin': (context) => const SafetyCheckinView(), // ⏱️ NEW
<<<<<<< HEAD
        '/trackJourney': (context) =>
            const TrackJourneyScreen(), // ✅ ADDED - Track Journey Route
      },
    );
  }
}
=======
      },
    );
  }
}
>>>>>>> c880c04b944976e59c1a0ba30d1ff5ed14fc1712
