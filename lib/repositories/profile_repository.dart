// Gives the Cubit the care profiles. Still the dummy data in memory,
// the sqflite version will keep the same methods.

import '../data/dummy_data.dart';
import '../models/profile.dart';

class ProfileRepository {
  final List<Profile> _profiles = List.of(seedProfiles);

  Future<List<Profile>> fetchProfiles() async => List.of(_profiles);

  // Mama is the profile shown when the app opens (same as the MVP).
  Future<String> fetchDefaultActiveId() async => seedProfiles[1].id;

  Future<void> addProfile(Profile profile) async => _profiles.add(profile);

  Future<void> updateProfile(Profile profile) async {
    final i = _profiles.indexWhere((p) => p.id == profile.id);
    if (i != -1) _profiles[i] = profile;
  }
}
