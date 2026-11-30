// lib/screens/export_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 12: Export Record
// Preview screen before creating a simulated PDF health record.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/section_card.dart';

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
              // ── Document icon + heading ────────────────────────────────
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.primary,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('export_question'),
                textAlign: TextAlign.center,
                style: AppTextStyles.displayTitle,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('export_subtitle'),
                textAlign: TextAlign.center,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // ── Summary rows ───────────────────────────────────────────
              SectionCard(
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

              // ── Privacy note ───────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.taken.withAlpha(22),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.taken.withAlpha(80)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        color: AppColors.taken),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('export_privacy_note'),
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Create PDF & Cancel ────────────────────────────────────
              PrimaryButton(
                label: context.tr('export_create_btn'),
                icon: Icons.download_rounded,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogCtx) => AlertDialog(
                      icon: const Icon(Icons.check_circle_rounded,
                          color: AppColors.taken, size: 48),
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
                child: Text(context.tr('cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
