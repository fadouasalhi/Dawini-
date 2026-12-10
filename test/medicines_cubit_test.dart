// Checks the main medicine actions on the dummy data.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/cubits/medicines/medicines_cubit.dart';
import 'package:dawini/cubits/profiles/profiles_cubit.dart';
import 'package:dawini/data/memory_store.dart';
import 'package:dawini/models/dose_log.dart';
import 'package:dawini/models/medicine.dart';
import 'package:dawini/repositories/medicine_repository.dart';
import 'package:dawini/repositories/profile_repository.dart';

void main() {
  late ProfilesCubit profiles;
  late MedicinesCubit medicines;

  setUp(() async {
    final store = MemoryStore();
    profiles = ProfilesCubit(MemoryProfileRepository(store));
    await profiles.load();
    medicines = MedicinesCubit(MemoryMedicineRepository(store), profiles);
    await medicines.load();
  });

  tearDown(() async {
    await medicines.close();
    await profiles.close();
  });

  test('taking a pending dose marks it taken and lowers pills left', () async {
    final dose = medicines.state.nextPendingDose!;
    final before = medicines.state.medicineById(dose.medicineId)!;

    await medicines.markDoseTaken(
      medicineId: dose.medicineId,
      scheduledTime: dose.scheduledTime,
      date: dose.date,
    );

    final after = medicines.state.medicineById(dose.medicineId)!;
    final log = medicines.state.doseLogs.firstWhere(
      (l) => l.isSameSlot(dose.medicineId, dose.scheduledTime, dose.date),
    );
    expect(log.status, DoseStatus.taken);
    expect(after.pillsLeft, before.pillsLeft - before.pillsPerDose);
    // the old log object is left untouched (immutable)
    expect(dose.status, DoseStatus.pending);
  });

  test('skipping a dose does not change pills left', () async {
    final dose = medicines.state.nextPendingDose!;
    final before = medicines.state.medicineById(dose.medicineId)!.pillsLeft;

    await medicines.skipDose(
      medicineId: dose.medicineId,
      scheduledTime: dose.scheduledTime,
      date: dose.date,
    );

    expect(medicines.state.medicineById(dose.medicineId)!.pillsLeft, before);
    expect(
      medicines.state.doseLogs
          .firstWhere(
            (l) => l.isSameSlot(dose.medicineId, dose.scheduledTime, dose.date),
          )
          .status,
      DoseStatus.skipped,
    );
  });

  test('add creates today doses, delete removes medicine and logs', () async {
    final med = Medicine(
      id: 'm_test',
      profileId: medicines.state.profileId,
      name: 'Test',
      dose: '10 mg',
      pillsPerDose: 1,
      times: const [TimeOfDay(hour: 9, minute: 0)],
      weekdays: const [true, true, true, true, true, true, true],
      expiryDate: DateTime.now().add(const Duration(days: 100)),
      pillsLeft: 20,
    );

    await medicines.addMedicine(med);
    expect(medicines.state.activeMedicines.any((m) => m.id == 'm_test'), true);
    expect(
      medicines.state.todayDoses.any((l) => l.medicineId == 'm_test'),
      true,
    );

    await medicines.deleteMedicine('m_test');
    expect(medicines.state.medicineById('m_test'), isNull);
    expect(
      medicines.state.doseLogs.any((l) => l.medicineId == 'm_test'),
      false,
    );
  });

  test('active lists follow the selected profile', () async {
    final other = profiles.state.profiles.firstWhere(
      (p) => p.id != profiles.state.activeProfileId,
    );

    profiles.switchProfile(other);
    await Future<void>.delayed(Duration.zero);

    expect(medicines.state.profileId, other.id);
    expect(
      medicines.state.activeMedicines.every((m) => m.profileId == other.id),
      true,
    );
  });
}
