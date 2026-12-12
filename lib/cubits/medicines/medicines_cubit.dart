// Medicines and doses: add, edit, delete, take and skip.
// It listens to ProfilesCubit so the "active" lists follow the selected profile.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/dose_log.dart';
import '../../models/medicine.dart';
import '../../repositories/medicine_repository.dart';
import '../profiles/profiles_cubit.dart';
import 'medicines_state.dart';

class MedicinesCubit extends Cubit<MedicinesState> {
  final MedicineRepository _repository;
  late final StreamSubscription _profileSub;

  MedicinesCubit(this._repository, ProfilesCubit profilesCubit)
    : super(MedicinesState(profileId: profilesCubit.state.activeProfile.id)) {
    _profileSub = profilesCubit.stream.listen((profiles) {
      final id = profiles.activeProfile.id;
      if (id != state.profileId) emit(state.copyWith(profileId: id));
    });
  }

  Future<void> load() async {
    final medicines = await _repository.fetchMedicines();
    var logs = await _repository.fetchDoseLogs();

    final fixes = _scheduleFixes(medicines, logs);
    if (fixes.isNotEmpty) {
      await _repository.saveDoseLogs(fixes);
      for (final log in fixes) {
        logs = _withLog(logs, log);
      }
    }
    emit(state.copyWith(medicines: medicines, doseLogs: logs));
  }

  // Data is saved now, so when the app opens on a new day we have to create
  // today's pending doses. Doses nobody answered on an earlier day are missed.
  List<DoseLog> _scheduleFixes(List<Medicine> medicines, List<DoseLog> logs) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (final l in logs)
        if (l.status == DoseStatus.pending && l.date.isBefore(today))
          l.copyWith(status: DoseStatus.missed),
      for (final m in medicines)
        if (m.weekdays[today.weekday - 1])
          for (final t in m.times)
            if (!logs.any((l) => l.isSameSlot(m.id, t, today)))
              DoseLog(
                medicineId: m.id,
                scheduledTime: t,
                status: DoseStatus.pending,
                date: today,
              ),
    ];
  }

  Future<void> addMedicine(Medicine medicine) async {
    // If the medicine is scheduled today, create today's pending doses.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayLogs = <DoseLog>[
      // weekday in Dart is 1 (Mon) .. 7 (Sun), index 0 .. 6
      if (medicine.weekdays[today.weekday - 1])
        for (final t in medicine.times)
          DoseLog(
            medicineId: medicine.id,
            scheduledTime: t,
            status: DoseStatus.pending,
            date: today,
          ),
    ];
    emit(
      state.copyWith(
        medicines: [...state.medicines, medicine],
        doseLogs: [...state.doseLogs, ...todayLogs],
      ),
    );
    // The saved copy has the photo as a file path instead of bytes.
    final saved = await _repository.addMedicine(medicine, todayLogs);
    _replaceIfPresent(saved);
  }

  Future<void> updateMedicine(Medicine updated) async {
    if (state.medicineById(updated.id) == null) return;
    emit(state.copyWith(medicines: _replaceMedicine(updated)));
    final saved = await _repository.updateMedicine(updated);
    _replaceIfPresent(saved);
  }

  // Skip if the medicine was deleted while it was being saved.
  void _replaceIfPresent(Medicine saved) {
    if (isClosed || state.medicineById(saved.id) == null) return;
    emit(state.copyWith(medicines: _replaceMedicine(saved)));
  }

  Future<void> deleteMedicine(String medicineId) async {
    emit(
      state.copyWith(
        medicines: state.medicines.where((m) => m.id != medicineId).toList(),
        doseLogs: state.doseLogs
            .where((l) => l.medicineId != medicineId)
            .toList(),
      ),
    );
    await _repository.deleteMedicine(medicineId);
  }

  // Before a profile is deleted. One by one, so the photo files go too.
  Future<void> deleteMedicinesOf(String profileId) async {
    final ids = [
      for (final m in state.medicines)
        if (m.profileId == profileId) m.id,
    ];
    for (final id in ids) {
      await deleteMedicine(id);
    }
  }

  // Taking a dose also lowers the pills left (never below 0).
  Future<void> markDoseTaken({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) async {
    final log = _findOrCreateLog(
      medicineId,
      scheduledTime,
      date,
    ).copyWith(status: DoseStatus.taken);

    var medicines = state.medicines;
    final med = state.medicineById(medicineId);
    Medicine? updatedMed;
    if (med != null && med.pillsLeft > 0) {
      final nextLeft = (med.pillsLeft - med.pillsPerDose).clamp(
        0,
        med.pillsLeft,
      );
      updatedMed = med.copyWith(pillsLeft: nextLeft);
      medicines = _replaceMedicine(updatedMed);
    }

    emit(
      state.copyWith(
        medicines: medicines,
        doseLogs: _withLog(state.doseLogs, log),
      ),
    );
    await _repository.saveDoseLogs([log]);
    if (updatedMed != null) await _repository.updateMedicine(updatedMed);
  }

  Future<void> skipDose({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) async {
    final log = _findOrCreateLog(
      medicineId,
      scheduledTime,
      date,
    ).copyWith(status: DoseStatus.skipped);
    emit(state.copyWith(doseLogs: _withLog(state.doseLogs, log)));
    await _repository.saveDoseLogs([log]);
  }

  DoseLog _findOrCreateLog(
    String medicineId,
    TimeOfDay scheduledTime,
    DateTime date,
  ) {
    return state.doseLogs
            .where((l) => l.isSameSlot(medicineId, scheduledTime, date))
            .firstOrNull ??
        DoseLog(
          medicineId: medicineId,
          scheduledTime: scheduledTime,
          status: DoseStatus.pending,
          date: date,
        );
  }

  // New list with this log replacing the old one for the same slot (or added).
  List<DoseLog> _withLog(List<DoseLog> logs, DoseLog log) {
    final copy = List.of(logs);
    final i = copy.indexWhere(
      (l) => l.isSameSlot(log.medicineId, log.scheduledTime, log.date),
    );
    if (i == -1) {
      copy.add(log);
    } else {
      copy[i] = log;
    }
    return copy;
  }

  List<Medicine> _replaceMedicine(Medicine updated) => [
    for (final m in state.medicines) m.id == updated.id ? updated : m,
  ];

  @override
  Future<void> close() {
    _profileSub.cancel();
    return super.close();
  }
}
