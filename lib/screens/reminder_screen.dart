// lib/screens/reminder_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 7: Full-screen Reminder
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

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
    final scheduledTime = doseLog?.scheduledTime ??
        medicine.times.firstOrNull ??
        const TimeOfDay(hour: 8, minute: 0);
    final doseDate = doseLog?.date ?? DateTime.now();

    final pillsLabel = medicine.pillsPerDose == 1
        ? context.tr('home_tablet_single')
        : context.trArgs(
            'home_tablet_plural', {'count': '${medicine.pillsPerDose}'});

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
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
                          child: const Icon(Icons.medication_rounded,
                              color: AppColors.surface, size: 22),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.tr('app_name'),
                        style: AppTextStyles.heading
                            .copyWith(color: AppColors.primaryDark),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.pinkSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      context.trArgs(
                          'reminder_for_profile', {'name': profileName}),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textOnPinkDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Photo 250x250, radius 28, 8px primarySoft frame
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.primarySoft, width: 8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      medicine.photoAsset ?? 'assets/images/pills.jpg',
                      width: 250,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.pinkTint,
                        child: const Center(
                          child: Icon(Icons.medication_rounded,
                              size: 72, color: AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                context.tr('reminder_its_time'),
                textAlign: TextAlign.center,
                style: AppTextStyles.subheading
                    .copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              // Title 36px w900
              Text(
                medicine.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.displayTitle.copyWith(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${medicine.dose} · $pillsLabel',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              // Time 26px w900 primaryDark
              Text(
                _formatTime(scheduledTime),
                textAlign: TextAlign.center,
                style: AppTextStyles.displayTitle.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 20),

              if (medicine.pharmacistNote.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('detail_pharmacist'),
                        style: AppTextStyles.subheading,
                      ),
                      const SizedBox(height: 4),
                      Text(medicine.pharmacistNote, style: AppTextStyles.body),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Reminder "Taken" button: solid green, min height 62, 21px
              ElevatedButton.icon(
                onPressed: () {
                  context.read<AppState>().markDoseTaken(
                        medicineId: medicine.id,
                        scheduledTime: scheduledTime,
                        date: doseDate,
                      );
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.check_circle_outline_rounded, size: 24),
                label: Text(
                  context.tr('reminder_taken_btn'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.surface,
                  minimumSize: const Size.fromHeight(62),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Skip and Listen: white buttons, 1.5px line border, radius 13, min height 49, w800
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
                      label: Text(
                        context.tr('reminder_skip'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.muted,
                        side: const BorderSide(color: AppColors.line, width: 1.5),
                        minimumSize: const Size.fromHeight(49),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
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
                      label: Text(
                        context.tr('reminder_listen_btn'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.line, width: 1.5),
                        minimumSize: const Size.fromHeight(49),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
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
