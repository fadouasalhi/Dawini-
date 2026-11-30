// lib/screens/profiles_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 9: Profiles
// Lets caregivers switch between profiles, add a new care profile, manage
// consent, open Settings, or open the Dawini Safety Assistant.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/section_card.dart';
import 'assistant_screen.dart';
import 'care_profile_screen.dart';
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
              // ── Header ─────────────────────────────────────────────────
              Text(
                context.tr('profiles_who_caring'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.tealStart,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('profiles_title'),
                style: AppTextStyles.displayTitle,
              ),
              const SizedBox(height: 16),

              // ── Profile list ───────────────────────────────────────────
              for (final profile in state.profiles) ...[
                _ProfileCard(
                  profile: profile,
                  isActive: profile.id == active.id,
                  relationshipText: _relationshipText(context, profile.relationship),
                  onTap: () => context.read<AppState>().switchProfile(profile),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),

              // ── + Add profile button ───────────────────────────────────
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
                label: Text(context.tr('profile_add')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Settings section ───────────────────────────────────────
              SectionCard(
                title: context.tr('settings_title'),
                child: Column(
                  children: [
                    InfoTile(
                      icon: Icons.language_rounded,
                      label: context.tr('settings_language'),
                      value: currentLang,
                      onTap: () => _openSettings(context),
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.text_fields_rounded,
                      label: context.tr('settings_text_size'),
                      value: _textSizeLabel(context, state.textSize),
                      onTap: () => _openSettings(context),
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.lock_outline_rounded,
                      iconColor: AppColors.taken,
                      label: context.tr('profiles_privacy_row'),
                      value: context.tr('profiles_privacy_value'),
                      onTap: () => _openSettings(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Assistant row ──────────────────────────────────────────
              SectionCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: InfoTile(
                  icon: Icons.favorite_rounded,
                  iconColor: AppColors.missed,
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
              ),

              // ── Consent card (hidden for "Me" profile) ─────────────────
              if (active.relationship != Relationship.me) ...[
                const SizedBox(height: 16),
                _ConsentCard(
                  profile: active,
                  onChanged: (val) => context
                      .read<AppState>()
                      .setConsent(active.id, val ?? false),
                ),
              ],

              const SizedBox(height: 20),

              // ── Footer disclaimer ──────────────────────────────────────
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

// ── Helper widgets ────────────────────────────────────────────────────────────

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
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withAlpha(18) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.divider,
            width: isActive ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            ProfileAvatar(profile: profile, size: 52, showBadge: isActive),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name, style: AppTextStyles.heading),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: isActive
                          ? AppColors.taken
                          : AppColors.textSecondary,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.taken,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  final Profile profile;
  final ValueChanged<bool?> onChanged;

  const _ConsentCard({
    required this.profile,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.softPink,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.missed.withAlpha(70), width: 1.5),
      ),
      child: CheckboxListTile(
        value: profile.hasConsent,
        onChanged: onChanged,
        activeColor: AppColors.missed,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: Text(
          context.trArgs('profiles_consent_title', {'name': profile.name}),
          style: AppTextStyles.subheading.copyWith(color: AppColors.missed),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            context.trArgs('profiles_consent_body', {'name': profile.name}),
            style: AppTextStyles.body,
          ),
        ),
      ),
    );
  }
}
