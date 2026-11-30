// lib/screens/medicine_details_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 6: Medicine Details
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'add_medicine_screen.dart';

/// Displays full details and 7-day history for a single [Medicine].
class MedicineDetailsScreen extends StatelessWidget {
  final Medicine medicine;

  const MedicineDetailsScreen({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final med =
        state.medicines.where((m) => m.id == medicine.id).firstOrNull ??
            medicine;
    final profileName = state.activeProfile.name;
    final locale = state.locale.languageCode;
    final last7 = state.last7DaysStatus(med.id);

    final totalDoses = last7.fold<int>(0, (sum, d) => sum + d.total);
    final takenDoses = last7.fold<int>(0, (sum, d) => sum + d.taken);

    final pillsLabel = med.pillsPerDose == 1
        ? context.tr('home_tablet_single')
        : context.trArgs(
            'home_tablet_plural', {'count': '${med.pillsPerDose}'});

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('detail_title'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero photo height 190, radius 20, white "For <name>" pill with primaryDark text
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      med.photoAsset ?? 'assets/images/pills.jpg',
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 190,
                        color: AppColors.pinkTint,
                        child: const Center(
                          child: Icon(Icons.medication_rounded,
                              size: 64, color: AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.trArgs(
                            'detail_for_profile', {'name': profileName}),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('detail_daily_med'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(med.name, style: AppTextStyles.displayTitle),
              const SizedBox(height: 4),
              Text(
                '${med.dose} · $pillsLabel',
                style: AppTextStyles.heading.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),

              // Info tiles: surfaceSoft, 1px line border, radius 13, primary icon
              _StyledInfoBox(
                child: InfoTile(
                  icon: Icons.access_time_rounded,
                  iconColor: AppColors.primary,
                  label: context.tr('med_times'),
                  value: med.times.map(_formatTime).join(' · '),
                ),
              ),
              const SizedBox(height: 10),
              _StyledInfoBox(
                child: InfoTile(
                  icon: Icons.calendar_view_week_rounded,
                  iconColor: AppColors.primary,
                  label: context.tr('detail_schedule'),
                  value: _weekdaysText(context, med.weekdays),
                ),
              ),
              const SizedBox(height: 10),
              _StyledInfoBox(
                child: InfoTile(
                  icon: Icons.inventory_2_outlined,
                  iconColor: AppColors.primary,
                  label: context.tr('detail_stock'),
                  value: context.trArgs(
                      'home_pills_left', {'count': '${med.pillsLeft}'}),
                ),
              ),
              const SizedBox(height: 10),
              _StyledInfoBox(
                child: InfoTile(
                  icon: Icons.event_outlined,
                  iconColor: AppColors.primary,
                  label: context.tr('detail_expiry'),
                  value: DateFormat.yMMMd(locale).format(med.expiryDate),
                ),
              ),
              const SizedBox(height: 18),

              SectionCard(
                title: context.tr('detail_last_7_days'),
                trailing: Text(
                  context.trArgs('detail_taken_of_total', {
                    'taken': '$takenDoses',
                    'total': '$totalDoses',
                  }),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      children: last7.map((day) {
                        final isMissed = day.missed > 0;
                        final isTaken = !isMissed && day.taken > 0;
                        return _DayStatusCircle(
                          date: day.date,
                          locale: locale,
                          isTaken: isTaken,
                          isMissed: isMissed,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LegendItem(
                          color: AppColors.takenDot,
                          label: context.tr('status_taken'),
                        ),
                        const SizedBox(width: 20),
                        _LegendItem(
                          color: AppColors.red,
                          label: context.tr('status_missed'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              PrimaryButton(
                label: context.tr('detail_edit_btn'),
                icon: Icons.edit_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddMedicineScreen(existingMedicine: med),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Delete: white, 1.5px deleteBorder, red 15px w900 text, radius 15
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, med),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(
                  context.tr('detail_delete_btn'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.red,
                  side:
                      const BorderSide(color: AppColors.deleteBorder, width: 1.5),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Medicine med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(context.tr('detail_delete_title')),
        content: Text(
          context.trArgs('detail_delete_msg', {'name': med.name}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AppState>().deleteMedicine(med.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('med_deleted'))),
      );
      Navigator.pop(context);
    }
  }

  String _weekdaysText(BuildContext context, List<bool> weekdays) {
    if (weekdays.every((w) => w)) return context.tr('detail_everyday');
    const keys = [
      'day_mon',
      'day_tue',
      'day_wed',
      'day_thu',
      'day_fri',
      'day_sat',
      'day_sun',
    ];
    final active = <String>[];
    for (int i = 0; i < 7; i++) {
      if (weekdays[i]) active.add(context.tr(keys[i]));
    }
    return active.join(', ');
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _StyledInfoBox extends StatelessWidget {
  final Widget child;

  const _StyledInfoBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: child,
    );
  }
}

class _DayStatusCircle extends StatelessWidget {
  final DateTime date;
  final String locale;
  final bool isTaken;
  final bool isMissed;

  const _DayStatusCircle({
    required this.date,
    required this.locale,
    required this.isTaken,
    required this.isMissed,
  });

  @override
  Widget build(BuildContext context) {
    final color = isMissed
        ? AppColors.red
        : isTaken
            ? AppColors.takenDot
            : AppColors.noDayBg;
    final icon = isMissed
        ? Icons.close_rounded
        : isTaken
            ? Icons.check_rounded
            : Icons.schedule_rounded;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          child: Icon(
            icon,
            size: 16,
            color:
                isTaken || isMissed ? AppColors.surface : AppColors.noDayText,
          ),
        ),
        const SizedBox(height: 4),
        Text(DateFormat.E(locale).format(date), style: AppTextStyles.caption),
        Text('${date.day}', style: AppTextStyles.caption),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
