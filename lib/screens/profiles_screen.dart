// lib/screens/profiles_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 9: Profiles
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/profile_avatar.dart';
import 'assistant_screen.dart';
import 'care_profile_screen.dart';
import 'my_consultations_screen.dart';
import 'settings_screen.dart';

/// Profiles & settings hub tab.
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final active = state.activeProfile;
    final currentLang = state.locale.languageCode == 'ar'
        ? context.tr('lang_card_ar')
        : context.tr('lang_card_en');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('profiles_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: context.tr('settings_title'),
            onPressed: () => _openSettings(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('profiles_who_caring'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('profiles_title'),
                style: AppTextStyles.displayTitle,
              ),
              const SizedBox(height: 16),

              for (final profile in state.profiles) ...[
                _ProfileCard(
                  profile: profile,
                  isActive: profile.id == active.id,
                  relationshipText:
                      _relationshipText(context, profile.relationship),
                  onTap: () => context.read<AppState>().switchProfile(profile),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),

              // Outline button: white, 1.5px primary border, primaryDark text, radius 13, min height 49
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CareProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(
                  context.tr('profile_add'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  minimumSize: const Size.fromHeight(49),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Settings list: 1px line border, radius 15, dividers line
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.line, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('settings_title'),
                        style: AppTextStyles.heading),
                    const SizedBox(height: 8),
                    InfoTile(
                      icon: Icons.language_rounded,
                      label: context.tr('settings_language'),
                      value: currentLang,
                      onTap: () => _openSettings(context),
                    ),
                    const Divider(height: 1, color: AppColors.line),
                    InfoTile(
                      icon: Icons.text_fields_rounded,
                      label: context.tr('settings_text_size'),
                      value: _textSizeLabel(context, state.textSize),
                      onTap: () => _openSettings(context),
                    ),
                    const Divider(height: 1, color: AppColors.line),
                    InfoTile(
                      icon: Icons.lock_outline_rounded,
                      iconColor: AppColors.green,
                      label: context.tr('profiles_privacy_row'),
                      value: context.tr('profiles_privacy_value'),
                      onTap: () => _openSettings(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.line, width: 1),
                ),
                child: Column(
                  children: [
                    InfoTile(
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.pinkAccent,
                      label: context.tr('assistant_app_title'),
                      value: context.tr('profiles_assistant_sub'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AssistantScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.line),
                    InfoTile(
                      icon: Icons.medical_services_outlined,
                      iconColor: AppColors.primary,
                      label: context.tr('tele_my_consults'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyConsultationsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              if (active.relationship != Relationship.me) ...[
                const SizedBox(height: 16),
                _ConsentCard(
                  profile: active,
                  onTap: () => context
                      .read<AppState>()
                      .setConsent(active.id, !active.hasConsent),
                ),
              ],

              const SizedBox(height: 20),
              Text(
                context.tr('profiles_footer_note'),
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  String _relationshipText(BuildContext context, Relationship rel) {
    switch (rel) {
      case Relationship.me:
        return context.tr('profiles_me_label');
      case Relationship.mother:
        return context.tr('profiles_my_mother');
      case Relationship.father:
        return context.tr('profiles_my_father');
      case Relationship.child:
        return context.tr('profiles_my_child');
      case Relationship.other:
        return context.tr('profiles_other_label');
    }
  }

  String _textSizeLabel(BuildContext context, TextSizeOption option) {
    switch (option) {
      case TextSizeOption.standard:
        return context.tr('settings_text_standard');
      case TextSizeOption.large:
        return context.tr('settings_text_large');
      case TextSizeOption.extraLarge:
        return context.tr('settings_text_xlarge');
    }
  }
}

class _ProfileCard extends StatelessWidget {
  final Profile profile;
  final bool isActive;
  final String relationshipText;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.profile,
    required this.isActive,
    required this.relationshipText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = isActive
        ? '$relationshipText · ${context.tr('profile_active')}'
        : relationshipText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive ? AppColors.pinkTint : AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive ? AppColors.pink : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            ProfileAvatar(profile: profile, size: 50, showBadge: isActive),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name, style: AppTextStyles.heading),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: isActive ? AppColors.pink : AppColors.muted,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.surface,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  final Profile profile;
  final VoidCallback onTap;

  const _ConsentCard({
    required this.profile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.pinkSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom 26px checkbox with primary fill
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color:
                    profile.hasConsent ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color:
                      profile.hasConsent ? AppColors.primary : AppColors.line,
                  width: 1.5,
                ),
              ),
              child: profile.hasConsent
                  ? const Icon(
                      Icons.check_rounded,
                      color: AppColors.surface,
                      size: 18,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.trArgs(
                        'profiles_consent_title', {'name': profile.name}),
                    style: AppTextStyles.subheading
                        .copyWith(color: AppColors.textOnPinkDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.trArgs(
                        'profiles_consent_body', {'name': profile.name}),
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.textOnPinkDark),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
