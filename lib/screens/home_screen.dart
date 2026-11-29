// lib/screens/home_screen.dart  (Phase 1 placeholder)
// Will be fully implemented in Phase 2.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';
import '../widgets/section_card.dart';
import '../widgets/dose_tile.dart';
import '../widgets/profile_avatar.dart';

/// Home screen – shows today's medicines for the active profile.
/// Phase 1: placeholder with a greeting and a dose list shell.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profile = state.activeProfile;
    final todayLogs = state.todayPendingLogs;
    final medicines = state.activeMedicines;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top bar ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(context),
                          style: AppTextStyles.caption,
                        ),
                        Text(
                          profile.name,
                          style: AppTextStyles.displayTitle,
                        ),
                      ],
                    ),
                  ),
                  ProfileAvatar(profile: profile, size: 48, showBadge: true),
                ],
              ),
              const SizedBox(height: 24),

              // ── Today's medicines ─────────────────────────────────────
              SectionCard(
                title: context.tr('home_today_meds'),
                child: todayLogs.isEmpty && medicines.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            context.tr('home_no_meds'),
                            style: AppTextStyles.body,
                          ),
                        ),
                      )
                    : Column(
                        children: medicines.map((med) {
                          // Find first pending log for this medicine today
                          final log = todayLogs
                              .where((l) => l.medicineId == med.id)
                              .firstOrNull;

                          if (log == null) return const SizedBox.shrink();

                          return DoseTile(
                            medicine: med,
                            scheduledTime: log.scheduledTime,
                            status: log.status,
                            onTake: () => context.read<AppState>().markDoseTaken(
                                  medicineId: med.id,
                                  scheduledTime: log.scheduledTime,
                                  date: log.date,
                                ),
                            onSkip: () => context.read<AppState>().skipDose(
                                  medicineId: med.id,
                                  scheduledTime: log.scheduledTime,
                                  date: log.date,
                                ),
                          );
                        }).toList(),
                      ),
              ),

              const SizedBox(height: 20),

              // ── Placeholder banner for future phases ──────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Phase 1 complete – full screens coming in Phase 2!',
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.tr('home_greeting_morning');
    if (hour < 17) return context.tr('home_greeting_afternoon');
    return context.tr('home_greeting_evening');
  }
}
