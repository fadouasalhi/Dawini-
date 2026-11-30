// lib/screens/home_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 4: Home
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dose_tile.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/section_card.dart';
import 'add_medicine_screen.dart';
import 'medicine_details_screen.dart';
import 'notification_screen.dart';
import 'reminder_screen.dart';

/// Home tab showing today's schedule and alerts for the active profile.
class HomeScreen extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const HomeScreen({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profile = state.activeProfile;
    final medicines = state.activeMedicines;
    final todayDoses = state.todayDoses;
    final nextDose = state.nextPendingDose;
    final takenCount = state.todayTakenCount;
    final expiring = state.expiringSoon(days: 30);
    final lowStock = state.lowStockMedicines(threshold: 10);

    Medicine? findMed(String id) =>
        medicines.where((m) => m.id == id).firstOrNull;

    final nextMed = nextDose != null ? findMed(nextDose.medicineId) : null;
    final demoMed = nextMed ?? medicines.firstOrNull;
    final demoLog = nextDose ?? todayDoses.firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Home header: avatar 52px with 3px primarySoft ring, greeting 15px muted, name 22px w800
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primarySoft,
                        ),
                        child: ProfileAvatar(
                          profile: profile,
                          size: 52,
                          showBadge: true,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(context),
                              style: AppTextStyles.body.copyWith(
                                fontSize: 15,
                                color: AppColors.muted,
                              ),
                            ),
                            Text(
                              profile.name,
                              style: AppTextStyles.heading.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (nextDose != null && nextMed != null) ...[
                _NextDoseCard(
                  medicine: nextMed,
                  doseLog: nextDose,
                  onTap: () => _openDetails(context, nextMed),
                ),
                const SizedBox(height: 18),
              ],

              for (final med in expiring) ...[
                _ExpiryAlertBanner(
                  title: context.tr('home_expiring_soon'),
                  subtitle: context.trArgs('home_expires_in_days', {
                    'name': med.name,
                    'days': '${med.daysUntilExpiry.clamp(0, 999)}',
                  }),
                  onTap: () => _openDetails(context, med),
                ),
                const SizedBox(height: 12),
              ],

              for (final med in lowStock) ...[
                _LowStockBanner(
                  title: context.tr('home_running_low_title'),
                  subtitle: context.trArgs('home_running_low_body', {
                    'name': med.name,
                    'count': '${med.pillsLeft}',
                  }),
                  onTap: () => _openDetails(context, med),
                ),
                const SizedBox(height: 12),
              ],

              SectionCard(
                title: context.tr('home_todays_doses'),
                trailing: todayDoses.isEmpty
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Text(
                          context.trArgs('home_doses_progress', {
                            'taken': '$takenCount',
                            'total': '${todayDoses.length}',
                          }),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                child: todayDoses.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            context.tr('home_no_meds'),
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Column(
                        children: todayDoses.map((log) {
                          final med = findMed(log.medicineId);
                          if (med == null) return const SizedBox.shrink();
                          return GestureDetector(
                            onTap: () => _openDetails(context, med),
                            child: DoseTile(
                              medicine: med,
                              scheduledTime: log.scheduledTime,
                              status: log.status,
                              onTake: () =>
                                  context.read<AppState>().markDoseTaken(
                                        medicineId: med.id,
                                        scheduledTime: log.scheduledTime,
                                        date: log.date,
                                      ),
                              onSkip: () => context.read<AppState>().skipDose(
                                    medicineId: med.id,
                                    scheduledTime: log.scheduledTime,
                                    date: log.date,
                                  ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddMedicineScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 24),
                label: Text(context.tr('home_add_medicine')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (demoMed != null)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReminderScreen(
                              medicine: demoMed,
                              doseLog: demoLog,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_active_outlined,
                          size: 18),
                      label: Text(context.tr('home_sim_reminder')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.buttonStart,
                        side: const BorderSide(color: AppColors.buttonStart),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationScreen(
                              medicine: demoMed,
                              doseLog: demoLog,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.lock_clock_outlined, size: 18),
                      label: Text(context.tr('home_sim_lockscreen')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, Medicine med) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MedicineDetailsScreen(medicine: med),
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

class _NextDoseCard extends StatelessWidget {
  final Medicine medicine;
  final DoseLog doseLog;
  final VoidCallback onTap;

  const _NextDoseCard({
    required this.medicine,
    required this.doseLog,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final periodKey = doseLog.scheduledTime.hour < 12
        ? 'home_morning_med'
        : doseLog.scheduledTime.hour < 17
            ? 'home_afternoon_med'
            : 'home_evening_med';
    final pillsLabel = medicine.pillsPerDose == 1
        ? context.tr('home_tablet_single')
        : context.trArgs(
            'home_tablet_plural', {'count': '${medicine.pillsPerDose}'});

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.nextDoseGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.nextDoseBorder, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                medicine.photoAsset ?? 'assets/images/pills.jpg',
                height: 155,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 155,
                  color: AppColors.surface,
                  child: const Icon(Icons.medication_rounded,
                      color: AppColors.primary, size: 48),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr(periodKey).toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.pinkSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _formatTime(doseLog.scheduledTime),
                    style: AppTextStyles.subheading.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textOnPink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              medicine.name,
              style: AppTextStyles.displayTitle.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${medicine.dose} · $pillsLabel',
              style: AppTextStyles.body.copyWith(color: AppColors.primaryDark),
            ),
          ],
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

class _ExpiryAlertBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExpiryAlertBanner({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.alertSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_busy_rounded,
                  color: AppColors.pinkAccent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.subheading
                          .copyWith(color: AppColors.textOnAlert)),
                  Text(subtitle,
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textOnAlert)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textOnAlert),
          ],
        ),
      ),
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LowStockBanner({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.pinkSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.inventory_2_outlined,
                color: AppColors.textOnPinkDark, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.subheading
                          .copyWith(color: AppColors.textOnPinkDark)),
                  Text(subtitle,
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textOnPinkDark)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textOnPinkDark),
          ],
        ),
      ),
    );
  }
}
