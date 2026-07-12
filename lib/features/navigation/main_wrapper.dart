import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sheshield/views/ai_assistant_screen.dart';
import 'nav_provider.dart';
import 'package:sheshield/views/home_screen.dart';
import 'package:sheshield/views/safety_map_screen.dart';
import 'package:sheshield/views/emergency_contacts_screen.dart';
import 'package:sheshield/views/safety_checkin_view.dart'; // ⏱️ NEW
import 'package:sheshield/services/emergency_service.dart';
import '../../main.dart';

class MainWrapper extends ConsumerWidget {
  const MainWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navigationProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    // ─── 5 SCREENS ───
    final List<Widget> screens = [
      HomeScreen(
        isDarkMode: isDark,
        onThemeToggle: () => ref.read(themeModeProvider.notifier).toggleTheme(),
      ),
      SafetyMapScreen(
        isDark: isDark,
        startPoint: const LatLng(24.8607, 67.0011),
      ),
      const AIAssistantScreen(),
      EmergencyContactsScreen(isDark: isDark),
      const SafetyCheckinView(), // ⏱️ NEW
    ];

    final Color barContainerBg =
        isDark ? const Color(0xFF251319) : const Color(0xFFFFF0F3);
    final Color borderAccent = isDark
        ? const Color(0xFFFF1493).withValues(alpha: 0.15)
        : const Color(0xFFFFD1DC);
    const Color activeIconColor = Color(0xFFFF1493);
    final Color inactiveIconColor =
        isDark ? const Color(0xFF8E7077) : const Color(0xFFB76E79);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: true,
      body: Padding(
        padding: const EdgeInsets.only(bottom: 95),
        child: screens[index],
      ),

      // ─── SOS FAB ───
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 105.0, right: 4.0),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFFF1493), Color(0xFFD32F2F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD32F2F).withValues(alpha: 0.35),
                blurRadius: 15,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            shape: const CircleBorder(),
            onPressed: () {
              // Haptic feedback on tap too
              HapticFeedback.lightImpact();
            },
            child: GestureDetector(
              onLongPress: () async {
                await HapticFeedback.heavyImpact();
                if (context.mounted) {
                  await EmergencyService.triggerAbsoluteSOS(context);
                }
              },
              child: const Icon(
                Icons.gpp_maybe_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ),

      // ─── NAVIGATION DOCK ───
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        height: 75,
        decoration: BoxDecoration(
          color: barContainerBg,
          borderRadius: BorderRadius.circular(38),
          border: Border.all(color: borderAccent, width: 2),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : const Color(0xFFFFD1DC).withValues(alpha: 0.6),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(38),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                Expanded(
                  child: _buildTab(
                    icon: Icons.dashboard_rounded,
                    label: "Home",
                    isSelected: index == 0,
                    activeColor: activeIconColor,
                    inactiveColor: inactiveIconColor,
                    onTap: () =>
                        ref.read(navigationProvider.notifier).state = 0,
                  ),
                ),
                Expanded(
                  child: _buildTab(
                    icon: Icons.map_outlined,
                    label: "Map",
                    isSelected: index == 1,
                    activeColor: activeIconColor,
                    inactiveColor: inactiveIconColor,
                    onTap: () =>
                        ref.read(navigationProvider.notifier).state = 1,
                  ),
                ),
                Expanded(
                  child: _buildTab(
                    icon: Icons.auto_awesome_rounded,
                    label: "AI Guide",
                    isSelected: index == 2,
                    activeColor: activeIconColor,
                    inactiveColor: inactiveIconColor,
                    onTap: () =>
                        ref.read(navigationProvider.notifier).state = 2,
                  ),
                ),
                Expanded(
                  child: _buildTab(
                    icon: Icons.shield_rounded,
                    label: "Contacts",
                    isSelected: index == 3,
                    activeColor: activeIconColor,
                    inactiveColor: inactiveIconColor,
                    onTap: () =>
                        ref.read(navigationProvider.notifier).state = 3,
                  ),
                ),
                Expanded(
                  child: _buildTab(
                    icon: Icons.timer_rounded, // ⏱️ NEW
                    label: "Check-in",
                    isSelected: index == 4,
                    activeColor: activeIconColor,
                    inactiveColor: inactiveIconColor,
                    onTap: () =>
                        ref.read(navigationProvider.notifier).state = 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── TAB WIDGET ───
  Widget _buildTab({
    required IconData icon,
    required String label,
    required bool isSelected,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onTap,
  }) {
    final currentColor = isSelected ? activeColor : inactiveColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      splashColor: currentColor.withValues(alpha: 0.1),
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: currentColor,
                size: isSelected ? 24 : 20,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: currentColor,
                  fontSize: 9,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
