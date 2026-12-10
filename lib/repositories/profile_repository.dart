// Care profiles and which one is selected.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/dummy_data.dart';
import '../data/memory_store.dart';
import '../database/app_database.dart';
import '../models/profile.dart';

abstract class ProfileRepository {
  Future<List<Profile>> fetchProfiles();
  Future<String> fetchActiveId();
  Future<void> saveActiveId(String id);
  Future<void> addProfile(Profile profile);
  Future<void> updateProfile(Profile profile);
}

// Mama is the profile shown on first launch (same as the MVP).
final String defaultActiveProfileId = seedProfiles[1].id;

class SqliteProfileRepository implements ProfileRepository {
  static const _activeKey = 'active_profile_id';
  final AppDatabase _db;

  SqliteProfileRepository(this._db);

  @override
  Future<List<Profile>> fetchProfiles() async {
    final db = await _db.database;
    final rows = await db.query('profiles', orderBy: 'rowid');
    return rows.map(Profile.fromMap).toList();
  }

  // The selected profile is a small setting, so it goes to shared_preferences.
  @override
  Future<String> fetchActiveId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeKey) ?? defaultActiveProfileId;
  }

  @override
  Future<void> saveActiveId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeKey, id);
  }

  @override
  Future<void> addProfile(Profile profile) async {
    final db = await _db.database;
    await db.insert(
      'profiles',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateProfile(Profile profile) async {
    final db = await _db.database;
    await db.update(
      'profiles',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  static Future<void> clearActiveId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeKey);
  }
}

class MemoryProfileRepository implements ProfileRepository {
  final MemoryStore _store;

  MemoryProfileRepository(this._store);

  @override
  Future<List<Profile>> fetchProfiles() async => List.of(_store.profiles);

  @override
  Future<String> fetchActiveId() async =>
      _store.activeProfileId ?? defaultActiveProfileId;

  @override
  Future<void> saveActiveId(String id) async => _store.activeProfileId = id;

  @override
  Future<void> addProfile(Profile profile) async =>
      _store.profiles.add(profile);

  @override
  Future<void> updateProfile(Profile profile) async {
    final i = _store.profiles.indexWhere((p) => p.id == profile.id);
    if (i != -1) _store.profiles[i] = profile;
  }
}
