// lib/widgets/dose_tile.dart
// ─────────────────────────────────────────────────────────────────────────────
// DoseTile – a card row representing one scheduled dose for a medicine.
// Shows medicine name, time, status chip, and Take / Skip actions.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../models/dose_log.dart';
import '../theme/app_theme.dart';

/// A single dose reminder row.
///
/// [medicine]      – the medicine this dose belongs to.
/// [scheduledTime] – the time-of-day this specific dose is due.
/// [status]        – current outcome of this dose.
/// [onTake]        – callback when the user taps "Take".
/// [onSkip]        – callback when the user taps "Skip".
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
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _statusColor.withAlpha(60),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Medicine icon / photo ─────────────────────────────────────
          _MedIcon(medicine: medicine),
          const SizedBox(width: 12),

          // ── Name + time ───────────────────────────────────────────────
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

          // ── Status chip or action buttons ─────────────────────────────
          if (isPending)
            _ActionButtons(onTake: onTake, onSkip: onSkip)
          else
            _StatusChip(status: status),
        ],
      ),
    );
  }

  /// Colour that represents the current status.
  Color get _statusColor {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.taken;
      case DoseStatus.late:
        return Colors.orange;
      case DoseStatus.missed:
        return AppColors.missed;
      case DoseStatus.skipped:
        return AppColors.textSecondary;
      case DoseStatus.pending:
        return AppColors.primary;
    }
  }

  /// Formats a [TimeOfDay] into "8:00 AM" style.
  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _MedIcon extends StatelessWidget {
  final Medicine medicine;

  const _MedIcon({required this.medicine});

  @override
  Widget build(BuildContext context) {
    if (medicine.photoAsset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          medicine.photoAsset!,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _pillIcon(),
        ),
      );
    }
    return _pillIcon();
  }

  Widget _pillIcon() => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.softPink,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.medication_rounded,
            color: AppColors.primary, size: 26),
      );
}

class _StatusChip extends StatelessWidget {
  final DoseStatus status;

  const _StatusChip({required this.status});

  Color get _bg {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.taken.withAlpha(25);
      case DoseStatus.late:
        return Colors.orange.withAlpha(25);
      case DoseStatus.missed:
        return AppColors.missed.withAlpha(25);
      case DoseStatus.skipped:
        return AppColors.textSecondary.withAlpha(20);
      case DoseStatus.pending:
        return AppColors.primary.withAlpha(20);
    }
  }

  Color get _fg {
    switch (status) {
      case DoseStatus.taken:
        return AppColors.taken;
      case DoseStatus.late:
        return Colors.orange;
      case DoseStatus.missed:
        return AppColors.missed;
      case DoseStatus.skipped:
        return AppColors.textSecondary;
      case DoseStatus.pending:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.emoji,
        style: TextStyle(fontSize: 16, color: _fg),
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
        // Skip button
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: AppColors.textSecondary,
          ),
          child: const Text('Skip', style: TextStyle(fontSize: 13)),
        ),
        // Take button
        ElevatedButton(
          onPressed: onTake,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.taken,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Take', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}
