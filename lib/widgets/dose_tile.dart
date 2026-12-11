// widgets\dose_tile.dart

import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../theme/app_theme.dart';
import 'medicine_image.dart';

class DoseTile extends StatelessWidget {
  final Medicine medicine;
  final TimeOfDay scheduledTime;
  final DoseStatus status;
  final VoidCallback? onTake;
  final VoidCallback? onSkip;

  const DoseTile({
    super.key,
    required this.medicine,
    required this.scheduledTime,
    required this.status,
    this.onTake,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final timeLabel = _formatTime(scheduledTime);
    final isPending = status == DoseStatus.pending;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Row(
        children: [
          _MedIcon(medicine: medicine),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(medicine.name, style: AppTextStyles.subheading),
                const SizedBox(height: 2),
                Text(
                  '${medicine.dose} · $timeLabel',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (isPending)
            _ActionButtons(onTake: onTake, onSkip: onSkip)
          else
            _StatusChip(status: status),
        ],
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

class _MedIcon extends StatelessWidget {
  final Medicine medicine;

  const _MedIcon({required this.medicine});

  @override
  Widget build(BuildContext context) {
    if (medicine.photoBytes != null ||
        medicine.photoPath != null ||
        medicine.photoAsset != null) {
      return MedicineImage(
        photoBytes: medicine.photoBytes,
        photoPath: medicine.photoPath,
        photoAsset: medicine.photoAsset,
        width: 42,
        height: 42,
        radius: 13,
      );
    }
    return _pillIcon();
  }

  Widget _pillIcon() => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(Icons.medication_rounded,
            color: AppColors.primaryDark, size: 22),
      );
}

class _StatusChip extends StatelessWidget {
  final DoseStatus status;

  const _StatusChip({required this.status});

  Color get _bg {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.greenSoft;
      case DoseStatus.late:
        return AppColors.pinkSoft;
      case DoseStatus.missed:
        return AppColors.alertSoft;
      case DoseStatus.skipped:
        return AppColors.noDayBg;
      case DoseStatus.pending:
        return AppColors.primarySoft;
    }
  }

  Color get _fg {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.green;
      case DoseStatus.late:
        return AppColors.pinkAccent;
      case DoseStatus.missed:
        return AppColors.red;
      case DoseStatus.skipped:
        return AppColors.noDayText;
      case DoseStatus.pending:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        // status_taken, status_missed... so it follows the language.
        context.tr('status_${status.name}'),
        style: AppTextStyles.body.copyWith(
          color: _fg,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final VoidCallback? onTake;
  final VoidCallback? onSkip;

  const _ActionButtons({this.onTake, this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: AppColors.muted,
          ),
          child: const Text(
            'Skip',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        ElevatedButton(
          onPressed: onTake,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size(0, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Take',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
