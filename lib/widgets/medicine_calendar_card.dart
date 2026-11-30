// lib/widgets/medicine_calendar_card.dart
// ─────────────────────────────────────────────────────────────────────────────
// MedicineCalendarCard – month-style grid of colored day circles + legend.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

/// A calendar-style grid showing daily medicine adherence over a period.
class MedicineCalendarCard extends StatelessWidget {
  final List<({DateTime date, DoseStatus? status})> days;

  const MedicineCalendarCard({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: SectionCard(
        title: context.tr('history_calendar_title'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, i) {
                final item = days[i];
                final color = _colorFor(item.status);
                final hasStatus = item.status != null;

                return Tooltip(
                  message: '${item.date.day}/${item.date.month}',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                    child: Text(
                      '${item.date.day}',
                      style: AppTextStyles.caption.copyWith(
                        color:
                            hasStatus ? AppColors.surface : AppColors.noDayText,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _LegendDot(
                  color: AppColors.green,
                  label: context.tr('status_taken'),
                ),
                _LegendDot(
                  color: AppColors.pinkAccent,
                  label: context.tr('status_late'),
                ),
                _LegendDot(
                  color: AppColors.red,
                  label: context.tr('status_missed'),
                ),
                _LegendDot(
                  color: AppColors.noDayBg,
                  label: context.tr('history_no_dose'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(DoseStatus? status) {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.green;
      case DoseStatus.late:
        return AppColors.pinkAccent;
      case DoseStatus.missed:
        return AppColors.red;
      case DoseStatus.skipped:
      case DoseStatus.pending:
      case null:
        return AppColors.noDayBg;
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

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
