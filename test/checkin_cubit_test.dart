// Checks that check-ins follow the active profile and replace same-day entries.

import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/cubits/checkin/checkin_cubit.dart';
import 'package:dawini/cubits/profiles/profiles_cubit.dart';
import 'package:dawini/data/memory_store.dart';
import 'package:dawini/models/check_in.dart';
import 'package:dawini/repositories/checkin_repository.dart';
import 'package:dawini/repositories/profile_repository.dart';

void main() {
  late ProfilesCubit profiles;
  late CheckInCubit checkIns;

  setUp(() async {
    final store = MemoryStore();
    profiles = ProfilesCubit(MemoryProfileRepository(store));
    await profiles.load();
    checkIns = CheckInCubit(MemoryCheckInRepository(store), profiles);
    await checkIns.load();
  });

  tearDown(() async {
    await checkIns.close();
    await profiles.close();
  });

  test('a second check-in on the same day replaces the first', () async {
    final id = checkIns.state.profileId;
    final before = checkIns.state.activeCheckIns.length;

    await checkIns.addCheckIn(
      CheckIn(profileId: id, date: DateTime.now(), mood: 2),
    );
    await checkIns.addCheckIn(
      CheckIn(profileId: id, date: DateTime.now(), mood: 5),
    );

    expect(checkIns.state.activeCheckIns.length, before + 1);
    expect(checkIns.state.activeCheckIns.first.mood, 5);
  });

  test('period list is oldest first and only for the active profile', () async {
    final list = checkIns.state.checkInsForPeriod(30);
    expect(list, isNotEmpty);
    for (var i = 1; i < list.length; i++) {
      expect(list[i].date.isAfter(list[i - 1].date), true);
    }

    final other = profiles.state.profiles.firstWhere(
      (p) => p.id != profiles.state.activeProfileId,
    );
    profiles.switchProfile(other);
    await Future<void>.delayed(Duration.zero);
    expect(
      checkIns.state
          .checkInsForPeriod(30)
          .every((c) => c.profileId == other.id),
      true,
    );
  });
}
