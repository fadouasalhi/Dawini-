// lib/screens/settings_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 14: Settings
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

/// App settings screen for language, accessibility text size, and notices.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentLang = state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('settings_title')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: context.tr('settings_language'),
                child: Row(
                  children: [
                    Expanded(
                      child: _LanguageButton(
                        label: context.tr('lang_card_en'),
                        isSelected: currentLang == 'en',
                        onTap: () => context
                            .read<AppState>()
                            .setLocale(const Locale('en')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LanguageButton(
                        label: context.tr('lang_card_ar'),
                        isSelected: currentLang == 'ar',
                        onTap: () => context
                            .read<AppState>()
                            .setLocale(const Locale('ar')),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              SectionCard(
                title: context.tr('settings_text_size'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Text preview box with textPreviewGradient, radius 14
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppColors.textPreviewGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('settings_preview_label'),
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('settings_preview_text'),
                            style: AppTextStyles.heading.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_standard')}',
                      isSelected: state.textSize == TextSizeOption.standard,
                      onTap: () => context
                          .read<AppState>()
                          .setTextSize(TextSizeOption.standard),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_large')}',
                      isSelected: state.textSize == TextSizeOption.large,
                      onTap: () => context
                          .read<AppState>()
                          .setTextSize(TextSizeOption.large),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_xlarge')}',
                      isSelected: state.textSize == TextSizeOption.extraLarge,
                      onTap: () => context
                          .read<AppState>()
                          .setTextSize(TextSizeOption.extraLarge),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Privacy card = greenSoft with textOnGreen (#175F43), radius 14
              _NoticeCard(
                icon: Icons.lock_outline_rounded,
                iconColor: AppColors.textOnGreen,
                textColor: AppColors.textOnGreen,
                backgroundColor: AppColors.greenSoft,
                title: context.tr('settings_privacy_title'),
                body: context.tr('settings_privacy_body'),
              ),
              const SizedBox(height: 16),

              // Important card = pinkSoft with textOnPinkDeep, radius 14
              _NoticeCard(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.textOnPinkDeep,
                textColor: AppColors.textOnPinkDeep,
                backgroundColor: AppColors.pinkSoft,
                title: context.tr('settings_important_title'),
                body: context.tr('settings_important_body'),
              ),
              const SizedBox(height: 24),

              Center(
                child: Text(
                  context.tr('settings_footer'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_rounded,
                  color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextSizeTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TextSizeTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.primary : AppColors.muted,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color backgroundColor;
  final String title;
  final String body;

  const _NoticeCard({
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.backgroundColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.subheading.copyWith(color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTextStyles.body.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
