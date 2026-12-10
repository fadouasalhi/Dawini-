// screens\history_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/checkin/checkin_cubit.dart';
import '../cubits/checkin/checkin_state.dart';
import '../cubits/medicines/medicines_cubit.dart';
import '../cubits/medicines/medicines_state.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../cubits/profiles/profiles_state.dart';
import '../l10n/strings.dart';
import '../models/profile.dart';
import '../theme/app_theme.dart';
import '../widgets/glucose_chart_card.dart';
import '../widgets/medicine_calendar_card.dart';
import 'export_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedDays = 30;

  String _periodLabel(BuildContext context) {
    if (_selectedDays == 7) return context.tr('history_7_days');
    if (_selectedDays == 30) return context.tr('history_30_days');
    return context.tr('history_3_months');
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProfilesCubit, ProfilesState, Profile>(
      selector: (profiles) => profiles.activeProfile,
      builder: (context, profile) =>
          BlocBuilder<MedicinesCubit, MedicinesState>(
        builder: (context, state) => BlocBuilder<CheckInCubit, CheckInState>(
          builder: (context, checkInState) =>
              _buildPage(context, profile, state, checkInState),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, Profile profile, MedicinesState state,
      CheckInState checkInState) {
    final locale = context.langCode;
    final stats = state.doseStatsForPeriod(_selectedDays);
    final calendarDays = state.dailyStatusForPeriod(_selectedDays);
    final checkIns = checkInState.checkInsForPeriod(_selectedDays);

    final now = DateTime.now();
    final start = now.subtract(Duration(days: _selectedDays - 1));
    final dateRangeText =
        '${DateFormat.MMMd(locale).format(start)} – ${DateFormat.MMMd(locale).format(now)}';

    final progress = stats.total == 0 ? 0.0 : stats.taken / stats.total;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.trArgs(
                              'history_records_for', {'name': profile.name}),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          context.tr('history_title'),
                          style: AppTextStyles.displayTitle,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExportScreen(
                            periodLabel: _periodLabel(context),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.file_upload_outlined),
                    tooltip: context.tr('export_title'),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.primaryDark,
                      side: const BorderSide(color: AppColors.line),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _PeriodTabs(
                selectedDays: _selectedDays,
                onChanged: (d) => setState(() => _selectedDays = d),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateRangeText,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.white70),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${stats.taken}',
                      style: AppTextStyles.displayTitle.copyWith(
                        color: AppColors.surface,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      context.trArgs('history_doses_taken_summary', {
                        'taken': '${stats.taken}',
                        'total': '${stats.total}',
                      }),
                      style: AppTextStyles.subheading
                          .copyWith(color: AppColors.white70),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: AppColors.whiteOverlay,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.progressFill),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              MedicineCalendarCard(days: calendarDays),
              const SizedBox(height: 18),
              GlucoseChartCard(checkIns: checkIns, locale: locale),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  final int selectedDays;
  final ValueChanged<int> onChanged;

  const _PeriodTabs({
    required this.selectedDays,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      (7, context.tr('history_7_days')),
      (30, context.tr('history_30_days')),
      (90, context.tr('history_3_months')),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.$1 == selectedDays;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(opt.$1),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.surface
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: AppColors.shadowSoft,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  opt.$2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color:
                        isSelected ? AppColors.primaryDark : AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
