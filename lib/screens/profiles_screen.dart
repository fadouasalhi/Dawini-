// lib/screens/profiles_screen.dart  (Phase 1 placeholder)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';
import '../widgets/profile_avatar.dart';
import 'settings_screen.dart';

/// Profiles screen – full implementation in Phase 2.
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('profiles_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: context.tr('settings_title'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: state.profiles.map((profile) {
          final isActive = profile.id == state.activeProfile.id;
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: ProfileAvatar(
                profile: profile,
                size: 52,
                showBadge: isActive,
              ),
              title: Text(profile.name, style: AppTextStyles.subheading),
              subtitle: Text(
                profile.relationship.label,
                style: AppTextStyles.caption,
              ),
              trailing: isActive
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.taken.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.tr('profile_active'),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.taken),
                      ),
                    )
                  : TextButton(
                      onPressed: () =>
                          context.read<AppState>().switchProfile(profile),
                      child: Text(context.tr('profile_switch')),
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
