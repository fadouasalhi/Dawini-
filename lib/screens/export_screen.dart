// lib/screens/export_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 12: Export Record
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/profile_avatar.dart';

/// Export record confirmation screen.
class ExportScreen extends StatelessWidget {
  final String periodLabel;

  const ExportScreen({super.key, required this.periodLabel});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppState>().activeProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('export_title'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon box 76px radius 22 with illustrationGradient, rotated -3deg
              Center(
                child: Transform.rotate(
                  angle: -3 * 3.14159265 / 180,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: AppColors.illustrationGradient,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: AppColors.primary,
                      size: 38,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('export_question'),
                textAlign: TextAlign.center,
                style: AppTextStyles.displayTitle,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('export_subtitle'),
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 24),

              // Rows in a 1px line bordered box, radius 16
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line, width: 1),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 4),
                      child: Row(
                        children: [
                          ProfileAvatar(profile: profile, size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('export_profile_label'),
                                  style: AppTextStyles.caption,
                                ),
                                Text(
                                  profile.name,
                                  style: AppTextStyles.subheading,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.date_range_rounded,
                      label: context.tr('export_period'),
                      value: periodLabel,
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.fact_check_outlined,
                      label: context.tr('export_data_label'),
                      value: context.tr('export_data_value'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        color: AppColors.textOnGreen),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('export_privacy_note'),
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.textOnGreen),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              PrimaryButton(
                label: context.tr('export_create_btn'),
                icon: Icons.download_rounded,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogCtx) => AlertDialog(
                      icon: const Icon(Icons.check_circle_rounded,
                          color: AppColors.green, size: 48),
                      title: Text(context.tr('export_success_title')),
                      content: Text(
                        context.tr('export_success_body'),
                        textAlign: TextAlign.center,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogCtx);
                            Navigator.pop(context);
                          },
                          child: Text(context.tr('ok')),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                child: Text(context.tr('cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
