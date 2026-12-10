import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';

import '../data/firebase_backend.dart';
import '../data/local_database.dart';
import 'app_state.dart';

enum FirebaseStatus { notInitialized, initializing, ready, error }

class FirebaseState {
  const FirebaseState({
    this.status = FirebaseStatus.notInitialized,
    this.token,
    this.error,
    this.lastNotification,
    this.lastOpenedNotification,
    this.lastSyncAt,
    this.isSyncing = false,
    this.notificationPermissionDenied = false,
  });

  final FirebaseStatus status;
  final String? token;
  final String? error;
  final String? lastNotification;
  final String? lastOpenedNotification;
  final DateTime? lastSyncAt;
  final bool isSyncing;
  final bool notificationPermissionDenied;
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FirebaseCubit extends Cubit<FirebaseState> {
  FirebaseCubit({
    FirebaseBackend? backend,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? notifications,
  })  : _backend = backend ?? FirebaseBackend(),
        _messagingOverride = messaging,
        _notifications =
            notifications ?? FlutterLocalNotificationsPlugin(),
        super(const FirebaseState());

  final FirebaseBackend _backend;
  final FirebaseMessaging? _messagingOverride;
  final FlutterLocalNotificationsPlugin _notifications;
  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenSubscription;

  Future<void> initialize() async {
    if (state.status == FirebaseStatus.ready ||
        state.status == FirebaseStatus.initializing) {
      return;
    }
    emit(const FirebaseState(status: FirebaseStatus.initializing));
    try {
      await Firebase.initializeApp();
      await _backend.signIn();
      await _initializeLocalNotifications();
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      await _foregroundSubscription?.cancel();
      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _handleForegroundMessage,
      );
      await _openedSubscription?.cancel();
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        _handleOpenedMessage,
      );
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) _handleOpenedMessage(initialMessage);
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
      ));
      await _tokenSubscription?.cancel();
      _tokenSubscription = _messaging.onTokenRefresh.listen((token) {
        unawaited(_updateToken(token));
      });
    } on FirebaseException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.error,
        error: error.message ?? error.code,
      ));
    } on PlatformException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.error,
        error: error.message ?? error.code,
      ));
    }
  }

  Future<void> enableNotifications() async {
    if (state.status != FirebaseStatus.ready) await initialize();
    if (state.status != FirebaseStatus.ready) return;

    try {
      final permissions = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (permissions.authorizationStatus == AuthorizationStatus.denied) {
        emit(FirebaseState(
          status: FirebaseStatus.ready,
          lastNotification: state.lastNotification,
          lastOpenedNotification: state.lastOpenedNotification,
          lastSyncAt: state.lastSyncAt,
          notificationPermissionDenied: true,
        ));
        return;
      }
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) {
        emit(FirebaseState(
          status: FirebaseStatus.ready,
          error: 'Firebase did not return a device token.',
          lastNotification: state.lastNotification,
          lastOpenedNotification: state.lastOpenedNotification,
          lastSyncAt: state.lastSyncAt,
        ));
        return;
      }
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: token,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
      await _backend.saveDeviceToken(token);
    } on FirebaseException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: state.token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    } on PlatformException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: state.token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    }
  }

  Future<void> syncLocalData(AppState appState) async {
    if (state.status != FirebaseStatus.ready) await initialize();
    if (state.status != FirebaseStatus.ready) return;

    emit(FirebaseState(
      status: FirebaseStatus.ready,
      token: state.token,
      lastNotification: state.lastNotification,
      lastOpenedNotification: state.lastOpenedNotification,
      lastSyncAt: state.lastSyncAt,
      isSyncing: true,
    ));
    try {
      await _backend.sync(_storedData(appState));
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: state.token,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: DateTime.now(),
      ));
    } on FirebaseException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: state.token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    } on PlatformException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: state.token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    }
  }

  Future<void> _updateToken(String token) async {
    try {
      await _backend.saveDeviceToken(token);
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: token,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    } on PlatformException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    } on FirebaseException catch (error) {
      emit(FirebaseState(
        status: FirebaseStatus.ready,
        token: token,
        error: error.message ?? error.code,
        lastNotification: state.lastNotification,
        lastOpenedNotification: state.lastOpenedNotification,
        lastSyncAt: state.lastSyncAt,
      ));
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    );
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        _handleOpenedPayload(response.payload);
      },
    );
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        'dawini_updates',
        'Dawini updates',
        description: 'Push notifications for Dawini',
        importance: Importance.high,
      ),
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final title = message.notification?.title ?? 'Dawini notification';
    final body = message.notification?.body ?? '';
    final summary = '$title${body.isEmpty ? '' : ': $body'}';
    emit(FirebaseState(
      status: FirebaseStatus.ready,
      token: state.token,
      error: state.error,
      lastNotification: summary,
      lastOpenedNotification: state.lastOpenedNotification,
      lastSyncAt: state.lastSyncAt,
    ));
    await _notifications.show(
      message.messageId.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'dawini_updates',
          'Dawini updates',
          channelDescription: 'Push notifications for Dawini',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handleOpenedMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'Dawini notification';
    final body = message.notification?.body ?? '';
    _markNotificationOpened('$title${body.isEmpty ? '' : ': $body'}');
  }

  void _handleOpenedPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      _markNotificationOpened('Dawini notification opened.');
      return;
    }
    _markNotificationOpened(payload);
  }

  void _markNotificationOpened(String summary) {
    emit(FirebaseState(
      status: FirebaseStatus.ready,
      token: state.token,
      error: state.error,
      lastNotification: state.lastNotification,
      lastOpenedNotification: summary,
      lastSyncAt: state.lastSyncAt,
    ));
  }

  StoredAppData _storedData(AppState appState) => StoredAppData(
        profiles: appState.profiles,
        medicines: appState.medicines,
        doseLogs: appState.doseLogs,
        checkIns: appState.checkIns,
        settings: {
          'active_profile_id': appState.activeProfile.id,
          'locale': appState.locale.languageCode,
          'text_size': appState.textSize.name,
        },
      );

  @override
  Future<void> close() async {
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _tokenSubscription?.cancel();
    await super.close();
  }
}
