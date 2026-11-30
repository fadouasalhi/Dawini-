// lib/screens/nav_shell.dart
// ─────────────────────────────────────────────────────────────────────────────
// NavShell – 5-tab bottom navigation bar:
// Home, Check-in, History, Assistant, Profiles.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'assistant_screen.dart';
import 'checkin_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profiles_screen.dart';

/// The root shell widget that owns the 5-tab bottom navigation bar.
class NavShell extends StatefulWidget {
  const NavShell({super.key});

  /// Switches the active tab from any descendant widget inside [NavShell].
  static void switchTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_NavShellState>()?._onTap(index);
  }

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  final ValueNotifier<int> _tabNotifier = ValueNotifier<int>(0);

  @override
  void dispose() {
    _tabNotifier.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    _tabNotifier.value = index;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();

    final screens = [
      HomeScreen(onProfileTap: () => _onTap(4)),
      const CheckInScreen(),
      const HistoryScreen(),
      const AssistantScreen(),
      const ProfilesScreen(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: _tabNotifier,
      builder: (context, selectedIndex, _) {
        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: screens,
          ),
          bottomNavigationBar: _DawiniBottomBar(
            selectedIndex: selectedIndex,
            onTap: _onTap,
          ),
        );
      },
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
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
        label: context.tr('nav_assistant'),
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
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tab.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: itemColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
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
