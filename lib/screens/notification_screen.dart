// lib/screens/notification_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 8: Mock Lock-Screen Notification
// Simulates a phone lock screen with a Dawini medicine reminder notification
// card and Taken / Skip quick actions.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Mock phone lock screen displaying an interactive Dawini notification.
class NotificationScreen extends StatelessWidget {
  final Medicine medicine;
  final DoseLog? doseLog;

  const NotificationScreen({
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

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.tealEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Mock status bar ────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('app_name'),
                      style:
                          AppTextStyles.caption.copyWith(color: Colors.white),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.signal_cellular_alt_rounded,
                            color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Icon(Icons.wifi_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Icon(Icons.battery_full_rounded,
                            color: Colors.white, size: 16),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Date & large lock-screen clock ─────────────────────────
                Text(
                  context.tr('notif_mock_date'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subheading.copyWith(
                    color: Colors.white.withAlpha(220),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '9:42',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 36),

                // ── Notification card ──────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(45),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // App header row
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: AppColors.tealGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.medication_rounded,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.tr('app_name'),
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Text(
                            context.tr('notif_now'),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Medicine details row
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              medicine.photoAsset ?? 'assets/images/pills.jpg',
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 56,
                                height: 56,
                                color: AppColors.softPink,
                                child: const Icon(Icons.medication_rounded,
                                    color: AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.trArgs('notif_header_for',
                                      {'name': profileName}),
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.tealStart,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${medicine.name} ${medicine.dose}',
                                  style: AppTextStyles.heading,
                                ),
                                Text(
                                  context.trArgs('notif_take_tablet',
                                      {'count': '${medicine.pillsPerDose}'}),
                                  style: AppTextStyles.body,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Quick actions: Taken / Skip
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.read<AppState>().markDoseTaken(
                                      medicineId: medicine.id,
                                      scheduledTime: scheduledTime,
                                      date: doseDate,
                                    );
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: Text(context.tr('reminder_taken_btn')),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.taken,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                context.read<AppState>().skipDose(
                                      medicineId: medicine.id,
                                      scheduledTime: scheduledTime,
                                      date: doseDate,
                                    );
                                Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                                side: const BorderSide(color: AppColors.divider),
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(context.tr('reminder_skip')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                // ── Swipe up to unlock footer ──────────────────────────────
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.keyboard_arrow_up_rounded,
                      color: Colors.white),
                  label: Text(
                    context.tr('notif_swipe_unlock'),
                    style: AppTextStyles.body.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
