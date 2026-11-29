// lib/screens/settings_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 14: Settings
// Allows switching language (EN/AR) and text size (Standard/Large/Extra Large)
// with a live preview, plus offline privacy and medical disclaimer cards.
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
              // ── Language section ────────────────────────────────────────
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

              // ── Text size section ───────────────────────────────────────
              SectionCard(
                title: context.tr('settings_text_size'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Live preview box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.divider),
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
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Three size options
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

              // ── Privacy card (green) ────────────────────────────────────
              _NoticeCard(
                icon: Icons.lock_outline_rounded,
                iconColor: AppColors.taken,
                backgroundColor: AppColors.taken.withAlpha(22),
                borderColor: AppColors.taken.withAlpha(80),
                title: context.tr('settings_privacy_title'),
                body: context.tr('settings_privacy_body'),
              ),
              const SizedBox(height: 16),

              // ── Important card (pink) ───────────────────────────────────
              _NoticeCard(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.missed,
                backgroundColor: AppColors.softPink,
                borderColor: AppColors.missed.withAlpha(70),
                title: context.tr('settings_important_title'),
                body: context.tr('settings_important_body'),
              ),
              const SizedBox(height: 24),

              // ── Footer ──────────────────────────────────────────────────
              Center(
                child: Text(
                  context.tr('settings_footer'),
                  style: AppTextStyles.caption,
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

// ── Helper widgets ────────────────────────────────────────────────────────────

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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withAlpha(20) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textDark,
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.tealStart.withAlpha(18) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.tealStart : AppColors.divider,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.tealStart : AppColors.textDark,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.tealStart : AppColors.textSecondary,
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
  final Color backgroundColor;
  final Color borderColor;
  final String title;
  final String body;

  const _NoticeCard({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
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
                  style: AppTextStyles.subheading.copyWith(color: iconColor),
                ),
                const SizedBox(height: 4),
                Text(body, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
