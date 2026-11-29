// lib/screens/home_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 4: Home
// Shows the active profile header, Next Dose card, Today's Doses list,
// expiry & low-stock alerts, Add Medicine button, and demo simulation buttons.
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

    // Helper to look up a Medicine by id safely.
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
              // ── Header: avatar + greeting + profile name ─────────────────
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      ProfileAvatar(
                        profile: profile,
                        size: 54,
                        showBadge: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(context),
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              profile.name,
                              style: AppTextStyles.displayTitle,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Next dose large card ─────────────────────────────────────
              if (nextDose != null && nextMed != null) ...[
                _NextDoseCard(
                  medicine: nextMed,
                  doseLog: nextDose,
                  onTap: () => _openDetails(context, nextMed),
                ),
                const SizedBox(height: 18),
              ],

              // ── Expiry alerts (within 30 days) ───────────────────────────
              for (final med in expiring) ...[
                _AlertBanner(
                  icon: Icons.event_busy_rounded,
                  color: Colors.orange.shade800,
                  background: Colors.orange.shade50,
                  title: context.tr('home_expiring_soon'),
                  subtitle: context.trArgs('home_expires_in_days', {
                    'name': med.name,
                    'days': '${med.daysUntilExpiry.clamp(0, 999)}',
                  }),
                  onTap: () => _openDetails(context, med),
                ),
                const SizedBox(height: 12),
              ],

              // ── Running low alerts (<= 10 pills left) ────────────────────
              for (final med in lowStock) ...[
                _AlertBanner(
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.missed,
                  background: AppColors.softPink,
                  title: context.tr('home_running_low_title'),
                  subtitle: context.trArgs('home_running_low_body', {
                    'name': med.name,
                    'count': '${med.pillsLeft}',
                  }),
                  onTap: () => _openDetails(context, med),
                ),
                const SizedBox(height: 12),
              ],

              // ── Today's doses list + counter ─────────────────────────────
              SectionCard(
                title: context.tr('home_todays_doses'),
                trailing: todayDoses.isEmpty
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(22),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          context.trArgs('home_doses_progress', {
                            'taken': '$takenCount',
                            'total': '${todayDoses.length}',
                          }),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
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

              // ── Big blue "+ Add medicine" button ─────────────────────────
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
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Demo simulation buttons ──────────────────────────────────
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
                        foregroundColor: AppColors.tealStart,
                        side: const BorderSide(color: AppColors.tealStart),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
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
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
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

// ── Sub-widgets ───────────────────────────────────────────────────────────────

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
        : context.trArgs('home_tablet_plural', {'count': '${medicine.pillsPerDose}'});

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.tealGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.tealStart.withAlpha(70),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('home_next_dose'),
                  style: AppTextStyles.subheading.copyWith(color: Colors.white70),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _formatTime(doseLog.scheduledTime),
                    style: AppTextStyles.subheading.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    medicine.photoAsset ?? 'assets/images/pills.jpg',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 64,
                      height: 64,
                      color: Colors.white24,
                      child: const Icon(Icons.medication_rounded,
                          color: Colors.white, size: 34),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(periodKey),
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        medicine.name,
                        style: AppTextStyles.displayTitle.copyWith(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                      ),
                      Text(
                        '${medicine.dose} · $pillsLabel',
                        style: AppTextStyles.body.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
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

class _AlertBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AlertBanner({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.subheading.copyWith(color: color)),
                  Text(subtitle, style: AppTextStyles.body),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
