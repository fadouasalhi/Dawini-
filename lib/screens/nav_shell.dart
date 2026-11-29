// lib/screens/nav_shell.dart
// ─────────────────────────────────────────────────────────────────────────────
// NavShell – the persistent bottom navigation bar that wraps the four
// main tabs: Home, Check-in, History, Profiles.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';
import 'home_screen.dart';
import 'checkin_screen.dart';
import 'history_screen.dart';
import 'profiles_screen.dart';

/// The root shell widget that owns the bottom navigation bar and
/// switches between the four main screens.
class NavShell extends StatefulWidget {
  const NavShell({super.key});

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  /// Index of the currently selected tab.
  int _selectedIndex = 0;

  /// The four main screens.  Kept as a fixed list so state is not lost
  /// when the user switches tabs.
  static const List<Widget> _screens = [
    HomeScreen(),
    CheckInScreen(),
    HistoryScreen(),
    ProfilesScreen(),
  ];

  void _onTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // We read locale here so the bottom bar labels update on language change.
    context.watch<AppState>(); // subscribes to locale/textSize changes

    return Scaffold(
      // IndexedStack keeps all screens mounted and preserves their state.
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _DawiniBottomBar(
        selectedIndex: _selectedIndex,
        onTap: _onTap,
      ),
    );
  }
}

// ── Custom bottom bar ─────────────────────────────────────────────────────────

class _DawiniBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DawiniBottomBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Define tabs here so labels are translated
    final tabs = [
      _TabItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: context.tr('nav_home'),
      ),
      _TabItem(
        icon: Icons.favorite_outline,
        activeIcon: Icons.favorite_rounded,
        label: context.tr('nav_checkin'),
      ),
      _TabItem(
        icon: Icons.history_outlined,
        activeIcon: Icons.history_rounded,
        label: context.tr('nav_history'),
      ),
      _TabItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person_rounded,
        label: context.tr('nav_profiles'),
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final tab = tabs[i];
              final isSelected = i == selectedIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Indicator pill above active icon ────────────────
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        width: isSelected ? 28 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.tealStart,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        isSelected ? tab.activeIcon : tab.icon,
                        color: isSelected
                            ? AppColors.tealStart
                            : AppColors.textSecondary,
                        size: 26,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tab.label,
                        style: AppTextStyles.caption.copyWith(
                          color: isSelected
                              ? AppColors.tealStart
                              : AppColors.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Data class for a single bottom-bar tab entry.
class _TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
