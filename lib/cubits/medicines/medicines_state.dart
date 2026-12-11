// Medicines and dose logs of all profiles, plus the helpers the screens need.
// The "active" helpers only look at the profile selected in ProfilesCubit.

import 'package:equatable/equatable.dart';

import '../../models/dose_log.dart';
import '../../models/medicine.dart';

class MedicinesState extends Equatable {
  final List<Medicine> medicines;
  final List<DoseLog> doseLogs;
  final String profileId;

  const MedicinesState({
    this.medicines = const [],
    this.doseLogs = const [],
    this.profileId = '',
  });

  MedicinesState copyWith({
    List<Medicine>? medicines,
    List<DoseLog>? doseLogs,
    String? profileId,
  }) {
    return MedicinesState(
      medicines: medicines ?? this.medicines,
      doseLogs: doseLogs ?? this.doseLogs,
      profileId: profileId ?? this.profileId,
    );
  }

  @override
  List<Object?> get props => [medicines, doseLogs, profileId];

  Medicine? medicineById(String id) =>
      medicines.where((m) => m.id == id).firstOrNull;

  List<Medicine> get activeMedicines =>
      medicines.where((m) => m.profileId == profileId).toList();

  List<DoseLog> get activeDoseLogs {
    final ids = activeMedicines.map((m) => m.id).toSet();
    return doseLogs.where((l) => ids.contains(l.medicineId)).toList();
  }

  static bool _isToday(DateTime d) {
    final today = DateTime.now();
    return d.year == today.year && d.month == today.month && d.day == today.day;
  }

  static bool _isTaken(DoseLog l) =>
      l.status == DoseStatus.taken || l.status == DoseStatus.late;

  List<DoseLog> get todayPendingLogs => activeDoseLogs
      .where((l) => l.status == DoseStatus.pending && _isToday(l.date))
      .toList();

  // Today's doses sorted by time of day.
  List<DoseLog> get todayDoses {
    final list = activeDoseLogs.where((l) => _isToday(l.date)).toList();
    list.sort((a, b) {
      final aMins = a.scheduledTime.hour * 60 + a.scheduledTime.minute;
      final bMins = b.scheduledTime.hour * 60 + b.scheduledTime.minute;
      return aMins.compareTo(bMins);
    });
    return list;
  }

  DoseLog? get nextPendingDose =>
      todayDoses.where((l) => l.status == DoseStatus.pending).firstOrNull;

  int get todayTakenCount => todayDoses.where(_isTaken).length;

  List<Medicine> lowStockMedicines({int threshold = 10}) =>
      activeMedicines.where((m) => m.pillsLeft <= threshold).toList();

  List<Medicine> expiringSoon({int days = 14}) =>
      activeMedicines.where((m) => m.expiresWithin(days)).toList();

  // Taken (or late) doses over all finished doses, in percent.
  double adherencePercent({int days = 30}) {
    final stats = doseStatsForPeriod(days);
    if (stats.total == 0) return 0;
    return stats.taken / stats.total * 100;
  }

  ({int taken, int total}) doseStatsForPeriod(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final relevant = activeDoseLogs
        .where((l) => l.date.isAfter(cutoff) && l.status != DoseStatus.pending)
        .toList();
    return (taken: relevant.where(_isTaken).length, total: relevant.length);
  }

  // One status per day for the calendar: missed wins over late, late over taken.
  List<({DateTime date, DoseStatus? status})> dailyStatusForPeriod(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <({DateTime date, DoseStatus? status})>[];

    for (int offset = days - 1; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final logs = activeDoseLogs.where(
        (l) =>
            l.date.year == day.year &&
            l.date.month == day.month &&
            l.date.day == day.day &&
            l.status != DoseStatus.pending,
      );
      DoseStatus? dayStatus;
      if (logs.any((l) => l.status == DoseStatus.missed)) {
        dayStatus = DoseStatus.missed;
      } else if (logs.any((l) => l.status == DoseStatus.late)) {
        dayStatus = DoseStatus.late;
      } else if (logs.any((l) => l.status == DoseStatus.taken)) {
        dayStatus = DoseStatus.taken;
      }
      result.add((date: day, status: dayStatus));
    }
    return result;
  }

  // Used by the Medicine details chart.
  List<({DateTime date, int taken, int missed, int total})> last7DaysStatus(
    String medicineId,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <({DateTime date, int taken, int missed, int total})>[];

    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final logs = doseLogs.where((l) => l.matches(medicineId, day)).toList();
      final taken = logs.where(_isTaken).length;
      final missed = logs.where((l) => l.status == DoseStatus.missed).length;
      result.add((date: day, taken: taken, missed: missed, total: logs.length));
    }
    return result;
  }
}
