// lib/screens/nav_shell.dart
// ─────────────────────────────────────────────────────────────────────────────
// NavShell – height 76, white, 1px line top border, 12px w700 labels,
// selected = primaryDark with pinkSoft pill (52 x 29) behind the icon.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'checkin_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profiles_screen.dart';

/// The root shell widget that owns the bottom navigation bar.
class NavShell extends StatefulWidget {
  const NavShell({super.key});

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  int _selectedIndex = 0;

  void _onTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();

    final screens = [
      HomeScreen(onProfileTap: () => _onTap(3)),
      const CheckInScreen(),
      const HistoryScreen(),
      const ProfilesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: _DawiniBottomBar(
        selectedIndex: _selectedIndex,
        onTap: _onTap,
      ),
    );
  }
}

class _DawiniBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DawiniBottomBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final tab = tabs[i];
              final isSelected = i == selectedIndex;
              final itemColor =
                  isSelected ? AppColors.primaryDark : AppColors.navUnselected;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 29,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.pinkSoft
                              : AppColors.transparent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          isSelected ? tab.activeIcon : tab.icon,
                          color: itemColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: itemColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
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
