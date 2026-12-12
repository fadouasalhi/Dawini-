// screens\settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/checkin/checkin_cubit.dart';
import '../cubits/medicines/medicines_cubit.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../cubits/settings/settings_cubit.dart';
import '../cubits/settings/settings_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) => _buildPage(context, settings),
    );
  }

  Widget _buildPage(BuildContext context, SettingsState state) {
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
                            .read<SettingsCubit>()
                            .setLocale(const Locale('en')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LanguageButton(
                        label: context.tr('lang_card_ar'),
                        isSelected: currentLang == 'ar',
                        onTap: () => context
                            .read<SettingsCubit>()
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
                          .read<SettingsCubit>()
                          .setTextSize(TextSizeOption.standard),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_large')}',
                      isSelected: state.textSize == TextSizeOption.large,
                      onTap: () => context
                          .read<SettingsCubit>()
                          .setTextSize(TextSizeOption.large),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_xlarge')}',
                      isSelected: state.textSize == TextSizeOption.extraLarge,
                      onTap: () => context
                          .read<SettingsCubit>()
                          .setTextSize(TextSizeOption.extraLarge),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _NoticeCard(
                icon: Icons.lock_outline_rounded,
                iconColor: AppColors.textOnGreen,
                textColor: AppColors.textOnGreen,
                backgroundColor: AppColors.greenSoft,
                title: context.tr('settings_privacy_title'),
                body: context.tr('settings_privacy_body'),
              ),
              const SizedBox(height: 16),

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
              const SizedBox(height: 16),

              // Back to the patient / doctor choice. Nobody is signed out, and
              // the back button returns here.
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                ),
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(
                  context.tr('settings_switch_role'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: AppColors.line, width: 1.5),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () => _confirmReset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(
                  context.tr('settings_reset_btn'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.red,
                  side: const BorderSide(
                    color: AppColors.deleteBorder,
                    width: 1.5,
                  ),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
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

// Used before recording a demo: back to the seed data, then reload the
// Cubits so every screen shows it straight away.
Future<void> _confirmReset(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: Text(context.tr('settings_reset_title')),
      content: Text(context.tr('settings_reset_msg')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, false),
          child: Text(context.tr('cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.red),
          child: Text(context.tr('settings_reset_confirm')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final settings = context.read<SettingsCubit>();
  final profiles = context.read<ProfilesCubit>();
  final medicines = context.read<MedicinesCubit>();
  final checkIns = context.read<CheckInCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final doneText = context.tr('settings_reset_done');

  await settings.resetDemoData();
  await profiles.load();
  await Future.wait([medicines.load(), checkIns.load()]);
  messenger.showSnackBar(SnackBar(content: Text(doneText)));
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
