// lib/screens/notification_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 8: Mock Lock-Screen Notification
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
    final scheduledTime = doseLog?.scheduledTime ??
        medicine.times.firstOrNull ??
        const TimeOfDay(hour: 8, minute: 0);
    final doseDate = doseLog?.date ?? DateTime.now();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.lockScreenGradient,
        ),
        child: Stack(
          children: [
            // Glow circles: 280px top right & 240px bottom left at 42% opacity
            PositionedDirectional(
              top: -60,
              end: -50,
              child: Container(
                width: 280,
                height: 280,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lockGlowBlue,
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -50,
              start: -50,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lockGlowPink,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('app_name'),
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.surface),
                        ),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.signal_cellular_alt_rounded,
                                color: AppColors.surface, size: 16),
                            SizedBox(width: 6),
                            Icon(Icons.wifi_rounded,
                                color: AppColors.surface, size: 16),
                            SizedBox(width: 6),
                            Icon(Icons.battery_full_rounded,
                                color: AppColors.surface, size: 16),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      context.tr('notif_mock_date'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subheading.copyWith(
                        color: AppColors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Clock 72px weight 300
                    const Text(
                      '9:42',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w300,
                        color: AppColors.surface,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Notification card: white at 94% opacity, radius 21, strong shadow
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface94,
                        borderRadius: BorderRadius.circular(21),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 40,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.medication_rounded,
                                    color: AppColors.surface, size: 18),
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
                          Row(
                            children: [
                              // Photo 72px radius 14
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  medicine.photoAsset ??
                                      'assets/images/pills.jpg',
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 72,
                                    height: 72,
                                    color: AppColors.pinkSoft,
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
                                        color: AppColors.primary,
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
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    context.read<AppState>().markDoseTaken(
                                          medicineId: medicine.id,
                                          scheduledTime: scheduledTime,
                                          date: doseDate,
                                        );
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.surface,
                                    minimumSize: const Size.fromHeight(45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    context.tr('reminder_taken_btn'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    context.read<AppState>().skipDose(
                                          medicineId: medicine.id,
                                          scheduledTime: scheduledTime,
                                          date: doseDate,
                                        );
                                    Navigator.pop(context);
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: AppColors.primarySoft,
                                    foregroundColor: AppColors.primaryDark,
                                    minimumSize: const Size.fromHeight(45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    context.tr('reminder_skip'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 60),
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.keyboard_arrow_up_rounded,
                          color: AppColors.surface),
                      label: Text(
                        context.tr('notif_swipe_unlock'),
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.surface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
