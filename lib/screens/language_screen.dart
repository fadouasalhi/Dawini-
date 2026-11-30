// lib/screens/language_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 1: Language Selection
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import 'welcome_screen.dart';

/// First screen of the Dawini onboarding flow.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentLang = state.locale.languageCode;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.onboardingGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                // Logo square 38px radius 12 rotated -5deg + title
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.rotate(
                      angle: -5 * 3.14159265 / 180,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.medication_rounded,
                          color: AppColors.surface,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      context.tr('app_name'),
                      style: AppTextStyles.displayTitle.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Illustration box 108px radius 30 with illustrationGradient
                Center(
                  child: Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      gradient: AppColors.illustrationGradient,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.language_rounded,
                      color: AppColors.primary,
                      size: 50,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.tr('lang_choose_title'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('lang_subtitle'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 28),
                _LanguageOptionCard(
                  label: context.tr('lang_card_en'),
                  isSelected: currentLang == 'en',
                  onTap: () =>
                      context.read<AppState>().setLocale(const Locale('en')),
                ),
                const SizedBox(height: 14),
                _LanguageOptionCard(
                  label: context.tr('lang_card_ar'),
                  isSelected: currentLang == 'ar',
                  onTap: () =>
                      context.read<AppState>().setLocale(const Locale('ar')),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: context.tr('lang_continue'),
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WelcomeScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.selectedLanguageCard : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.line,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.heading.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
            ),
            if (isSelected)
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
              )
            else
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line, width: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
