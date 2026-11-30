// lib/widgets/glucose_chart_card.dart
// ─────────────────────────────────────────────────────────────────────────────
// GlucoseChartCard – blood glucose line chart using fl_chart.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/strings.dart';
import '../models/check_in.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

/// Card containing an fl_chart line chart of blood glucose readings.
class GlucoseChartCard extends StatelessWidget {
  final List<CheckIn> checkIns;
  final String locale;

  const GlucoseChartCard({
    super.key,
    required this.checkIns,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final readings = checkIns.where((c) => c.glucose != null).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: SectionCard(
        title: context.tr('history_glucose_title'),
        trailing: Text(
          context.tr('history_glucose_unit'),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: readings.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Icon(Icons.show_chart_rounded,
                        size: 44, color: AppColors.muted),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('history_glucose_empty'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              )
            : SizedBox(
                height: 200,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12, top: 8),
                  child: LineChart(
                    LineChartData(
                      minY: 60,
                      maxY: 200,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 40,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: AppColors.chartGrid,
                          strokeWidth: 1,
                          dashArray: [5, 5],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            interval: 40,
                            getTitlesWidget: (value, meta) => SideTitleWidget(
                              meta: meta,
                              child: Text(
                                '${value.toInt()}',
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= readings.length) {
                                return const SizedBox.shrink();
                              }
                              final label = DateFormat.Md(locale)
                                  .format(readings[idx].date);
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  label,
                                  style: AppTextStyles.caption
                                      .copyWith(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            readings.length,
                            (i) => FlSpot(i.toDouble(), readings[i].glucose!),
                          ),
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.primarySoft.withAlpha(140),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
