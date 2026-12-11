// Saves this phone's FCM token in Supabase (device_tokens table), so the
// backend knows where to send a push. Only the token, no health data.

import 'package:supabase_flutter/supabase_flutter.dart';

abstract class DeviceTokenRepository {
  Future<void> saveToken(String token, String platform);
}

class SupabaseDeviceTokenRepository implements DeviceTokenRepository {
  SupabaseClient get _db => Supabase.instance.client;

  @override
  Future<void> saveToken(String token, String platform) async {
    // user_id is filled by the database with auth.uid().
    await _db.from('device_tokens').upsert({
      'token': token,
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,token');
  }
}

class MemoryDeviceTokenRepository implements DeviceTokenRepository {
  final saved = <String>[];

  @override
  Future<void> saveToken(String token, String platform) async {
    saved.add(token);
  }
}
