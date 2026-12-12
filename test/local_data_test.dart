// Checks the database row format and the "new day" schedule fixes.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/cubits/medicines/medicines_cubit.dart';
import 'package:dawini/cubits/profiles/profiles_cubit.dart';
import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/data/memory_store.dart';
import 'package:dawini/models/check_in.dart';
import 'package:dawini/models/dose_log.dart';
import 'package:dawini/models/medicine.dart';
import 'package:dawini/models/profile.dart';
import 'package:dawini/repositories/demo_data_repository.dart';
import 'package:dawini/repositories/medicine_repository.dart';
import 'package:dawini/repositories/profile_repository.dart';

void main() {
  test('models survive toMap/fromMap', () {
    final med = seedMedicines.first.copyWith(photoPath: '/tmp/x.jpg');
    final back = Medicine.fromMap(med.toMap());
    expect(back.times, med.times);
    expect(back.weekdays, med.weekdays);
    expect(back.expiryDate, med.expiryDate);
    expect(back.photoPath, '/tmp/x.jpg');
    expect(back.pillsLeft, med.pillsLeft);

    final log = DoseLog(
      medicineId: 'm1',
      scheduledTime: const TimeOfDay(hour: 8, minute: 5),
      status: DoseStatus.skipped,
      date: DateTime(2026, 3, 4),
    );
    final logBack = DoseLog.fromMap(log.toMap());
    expect(logBack.isSameSlot('m1', log.scheduledTime, log.date), true);
    expect(logBack.status, DoseStatus.skipped);

    final checkIn = seedCheckIns.first;
    final checkBack = CheckIn.fromMap(checkIn.toMap());
    expect(checkBack.symptoms, checkIn.symptoms);
    expect(checkBack.glucose, checkIn.glucose);
    expect(checkBack.date, checkIn.date);

    final profile = seedProfiles.first;
    final profileBack = Profile.fromMap(profile.toMap());
    expect(profileBack.relationship, profile.relationship);
    expect(profileBack.hasConsent, profile.hasConsent);
  });

  test(
    'opening on a new day: old pending is missed, today is created',
    () async {
      final store = MemoryStore();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      // Pretend the app was last opened yesterday.
      store.doseLogs = [
        DoseLog(
          medicineId: 'm1',
          scheduledTime: const TimeOfDay(hour: 8, minute: 0),
          status: DoseStatus.pending,
          date: yesterday,
        ),
      ];

      final profiles = ProfilesCubit(MemoryProfileRepository(store));
      await profiles.load();
      final medicines = MedicinesCubit(
        MemoryMedicineRepository(store),
        profiles,
      );
      await medicines.load();

      final old = medicines.state.doseLogs.firstWhere(
        (l) =>
            l.isSameSlot('m1', const TimeOfDay(hour: 8, minute: 0), yesterday),
      );
      expect(old.status, DoseStatus.missed);
      for (final m in store.medicines) {
        for (final t in m.times) {
          expect(
            medicines.state.doseLogs.any((l) => l.isSameSlot(m.id, t, today)),
            true,
          );
        }
      }
      // saved through the repository too, not only in the state
      expect(store.doseLogs.length, medicines.state.doseLogs.length);

      await medicines.close();
      await profiles.close();
    },
  );

  test('"I take medicines" selects my own profile', () async {
    final store = MemoryStore();
    final profiles = ProfilesCubit(MemoryProfileRepository(store));
    await profiles.load();
    expect(profiles.state.activeProfile.relationship, Relationship.mother);

    await profiles.switchToMe();
    expect(profiles.state.activeProfile.relationship, Relationship.me);
    expect(store.activeProfileId, profiles.state.activeProfileId);

    await profiles.close();
  });

  test('active profile is remembered and reset puts the seed back', () async {
    final store = MemoryStore();
    final profiles = ProfilesCubit(MemoryProfileRepository(store));
    await profiles.load();
    await profiles.switchProfile(seedProfiles.first);

    final reopened = ProfilesCubit(MemoryProfileRepository(store));
    await reopened.load();
    expect(reopened.state.activeProfileId, seedProfiles.first.id);

    store.medicines.clear();
    await MemoryDemoDataRepository(store).resetToSeed();
    expect(store.medicines.length, seedMedicines.length);
    expect(
      await MemoryProfileRepository(store).fetchActiveId(),
      defaultActiveProfileId,
    );

    await profiles.close();
    await reopened.close();
  });
}
