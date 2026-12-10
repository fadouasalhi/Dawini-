import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/data/local_database.dart';
import 'package:dawini/models/profile.dart';
import 'package:dawini/providers/app_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hydrates stored records and persists subsequent changes', () async {
    final repository = _MemoryRepository();
    final cubit = AppCubit(database: repository);
    await cubit.initialize();

    expect(cubit.state.profiles, hasLength(seedProfiles.length));
    expect(cubit.state.medicines, hasLength(seedMedicines.length));

    cubit.addProfile(const Profile(
      id: 'p_test',
      name: 'Test caregiver',
      relationship: Relationship.other,
      photoAsset: 'assets/images/nadia.jpg',
      hasConsent: true,
    ));
    await cubit.close();

    expect(repository.savedData, isNotNull);
    expect(
      repository.savedData!.profiles.any((profile) => profile.id == 'p_test'),
      isTrue,
    );
    expect(repository.savedData!.doseLogs, hasLength(seedDoseLogs.length));
  });
}

class _MemoryRepository implements AppLocalRepository {
  StoredAppData? savedData;

  @override
  Future<void> close() async {}

  @override
  Future<StoredAppData> load() async => StoredAppData(
        profiles: List.of(seedProfiles),
        medicines: List.of(seedMedicines),
        doseLogs: List.of(seedDoseLogs),
        checkIns: List.of(seedCheckIns),
        settings: const {
          'active_profile_id': 'p2',
          'locale': 'en',
          'text_size': 'standard',
        },
      );

  @override
  Future<void> save(StoredAppData data) async {
    savedData = data;
  }
}
