// Push notifications with Firebase Cloud Messaging. Firebase is used for this
// only: accounts and data are on Supabase, medicines stay on the phone.

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../repositories/device_token_repository.dart';

abstract class PushNotifications {
  Future<void> init();

  // Called when the signed-in Supabase user changes (patient or doctor),
  // the token has to be saved again for the new user.
  void userChanged(String? userId);
}

class NoPushNotifications implements PushNotifications {
  @override
  Future<void> init() async {}

  @override
  void userChanged(String? userId) {}
}

class FirebasePushNotifications implements PushNotifications {
  final DeviceTokenRepository _tokens;
  // Android does not show a push by itself while the app is open,
  // so we show it with the local notifications plugin.
  final void Function(String title, String body) _showInApp;

  // Every phone listens to this topic, so a test push can be sent from
  // Firebase console > Messaging without copying a token.
  static const topic = 'dawini';

  String? _token;
  String? _userId;
  bool _ready = false;

  FirebasePushNotifications(this._tokens, this._showInApp);

  @override
  Future<void> init() async {
    try {
      // Uses android/app/google-services.json, nothing hardcoded here.
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n != null) _showInApp(n.title ?? 'Dawini', n.body ?? '');
      });

      await messaging.subscribeToTopic(topic);
      // The FCM token is what the server (Supabase function) sends pushes to.
      // getToken is marked deprecated for a newer id, but the FCM HTTP v1
      // API still sends to this token, so we keep it.
      // ignore: deprecated_member_use
      _token = await messaging.getToken();
      debugPrint('FCM token: $_token');
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((t) {
        _token = t;
        _save();
      });
      _ready = true;
      _save();
    } catch (e) {
      // No Google Play services or no internet: the app works without push.
      debugPrint('FCM not available: $e');
    }
  }

  @override
  void userChanged(String? userId) {
    _userId = userId;
    _save();
  }

  void _save() {
    final token = _token;
    if (!_ready || token == null || _userId == null) return;
    unawaited(
      _tokens
          .saveToken(token, defaultTargetPlatform.name)
          .catchError((Object e) => debugPrint('Token not saved: $e')),
    );
  }
}
