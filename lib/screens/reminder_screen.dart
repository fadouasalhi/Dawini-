// lib/screens/reminder_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 7: Full-screen Reminder
// Displays the medicine photo, time, pharmacist note, and Taken / Skip / Listen
// actions without a bottom navigation bar.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';

/// Full-screen medicine reminder screen.
class ReminderScreen extends StatelessWidget {
  final Medicine medicine;
  final DoseLog? doseLog;

  const ReminderScreen({
    super.key,
    required this.medicine,
    this.doseLog,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profileName = state.activeProfile.name;
    final scheduledTime =
        doseLog?.scheduledTime ?? medicine.times.firstOrNull ?? const TimeOfDay(hour: 8, minute: 0);
    final doseDate = doseLog?.date ?? DateTime.now();

    final pillsLabel = medicine.pillsPerDose == 1
        ? context.tr('home_tablet_single')
        : context.trArgs('home_tablet_plural', {'count': '${medicine.pillsPerDose}'});

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Top bar: Dawini logo + For: <profile> chip ───────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppColors.tealGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.medication_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.tr('app_name'),
                        style: AppTextStyles.heading
                            .copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.softPink,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.trArgs(
                          'reminder_for_profile', {'name': profileName}),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.missed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Large rounded photo ──────────────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  medicine.photoAsset ?? 'assets/images/pills.jpg',
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 190,
                    color: AppColors.softPink,
                    child: const Center(
                      child: Icon(Icons.medication_rounded,
                          size: 72, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Prompt, medicine name, dose, big time ────────────────────
              Text(
                context.tr('reminder_its_time'),
                textAlign: TextAlign.center,
                style: AppTextStyles.subheading
                    .copyWith(color: AppColors.tealStart),
              ),
              const SizedBox(height: 8),
              Text(
                medicine.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.displayTitle.copyWith(fontSize: 30),
              ),
              const SizedBox(height: 4),
              Text(
                '${medicine.dose} · $pillsLabel',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatTime(scheduledTime),
                    style: AppTextStyles.displayTitle
                        .copyWith(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Pharmacist note card ─────────────────────────────────────
              if (medicine.pharmacistNote.isNotEmpty) ...[
                SectionCard(
                  title: context.tr('detail_pharmacist'),
                  child: Text(
                    medicine.pharmacistNote,
                    style: AppTextStyles.body,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Big Taken button ─────────────────────────────────────────
              PrimaryButton(
                label: context.tr('reminder_taken_btn'),
                icon: Icons.check_circle_outline_rounded,
                height: 60,
                onPressed: () {
                  context.read<AppState>().markDoseTaken(
                        medicineId: medicine.id,
                        scheduledTime: scheduledTime,
                        date: doseDate,
                      );
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),

              // ── Skip & Listen side by side ───────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<AppState>().skipDose(
                              medicineId: medicine.id,
                              scheduledTime: scheduledTime,
                              date: doseDate,
                            );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.skip_next_rounded),
                      label: Text(context.tr('reminder_skip')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.divider),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(context.tr('reminder_listen_msg'))),
                        );
                      },
                      icon: const Icon(Icons.volume_up_rounded),
                      label: Text(context.tr('reminder_listen_btn')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
