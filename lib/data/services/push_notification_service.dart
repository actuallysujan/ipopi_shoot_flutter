import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import 'api_service.dart';

const AndroidNotificationChannel _shootNotificationChannel =
    AndroidNotificationChannel(
  'ipopi_shoot_high_importance',
  'Shoot Notifications',
  description: 'Shoot assignments, schedule updates, and reminders.',
  importance: Importance.max,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {}
}

/// Centralized FCM + Foreground Local Notification Service.
///
/// Uses standard FCM registration tokens (`getToken` / `onTokenRefresh`) to match
/// `ipopi-shoot` backend's `firebase-admin` `sendEachForMulticast({ tokens })`.
class PushNotificationService {
  final ApiService apiService;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isFirebaseReady = false;
  bool _isLocalNotificationsReady = false;
  String? _latestFcmToken;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;

  final StreamController<RemoteMessage> _foregroundController =
      StreamController<RemoteMessage>.broadcast();

  PushNotificationService({required this.apiService});

  bool get isFirebaseReady => _isFirebaseReady;

  String? get latestFcmToken => _latestFcmToken;

  Stream<RemoteMessage> get onForegroundMessage => _foregroundController.stream;

  /// Resolves platform string matching `ipopi-shoot` `DEVICE_PLATFORMS` (`web`, `android`, `ios`, `other`).
  String get _platformName {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'other',
    };
  }

  String get _deviceName {
    if (kIsWeb) return 'Flutter Web Browser';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'Android Device',
      TargetPlatform.iOS => 'iOS Device',
      TargetPlatform.windows => 'Windows Desktop',
      TargetPlatform.macOS => 'macOS Desktop',
      TargetPlatform.linux => 'Linux Desktop',
      _ => 'Flutter Client',
    };
  }

  Future<void> _initLocalNotifications() async {
    if (_isLocalNotificationsReady || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }

    try {
      const initSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _localNotifications.initialize(settings: initSettings);

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin
            ?.createNotificationChannel(_shootNotificationChannel);
      }

      _isLocalNotificationsReady = true;
    } catch (e) {
      debugPrint('[FCM] Local notifications init skipped: $e');
    }
  }

  Future<void> _showForegroundLocalNotification(RemoteMessage message) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    if (!_isLocalNotificationsReady) {
      await _initLocalNotifications();
    }
    if (!_isLocalNotificationsReady) return;

    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    try {
      await _localNotifications.show(
        id: message.hashCode & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _shootNotificationChannel.id,
            _shootNotificationChannel.name,
            channelDescription: _shootNotificationChannel.description,
            icon: notification?.android?.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
      );
    } catch (e) {
      debugPrint('[FCM] Foreground notification display error: $e');
    }
  }

  Future<String?> _fetchDeviceFcmToken() async {
    try {
      // Standard FCM registration token required by firebase-admin sendEachForMulticast({ tokens })
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        _latestFcmToken = token.trim();
        final preview = _latestFcmToken!.length > 16
            ? '${_latestFcmToken!.substring(0, 16)}...'
            : _latestFcmToken!;
        debugPrint('[FCM] Obtained FCM registration token ($preview)');
      }
      return _latestFcmToken;
    } catch (e) {
      debugPrint('[FCM] Failed to fetch FCM registration token: $e');
      return null;
    }
  }

  Future<void> _pushTokenToServerIfAuthenticated(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;

    final jwt = await apiService.getToken();
    if (jwt == null || jwt.isEmpty) return;

    try {
      await apiService.saveFcmToken(
        fcmToken: trimmed,
        platform: _platformName,
        deviceName: _deviceName,
      );
      debugPrint(
        '[FCM] Synced FCM token with ipopi-shoot backend (POST /notifications/fcm-token).',
      );
    } catch (e) {
      debugPrint('[FCM] Failed to sync FCM token: $e');
    }
  }

  /// Safe startup initialization using [DefaultFirebaseOptions.currentPlatform].
  Future<void> init() async {
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      debugPrint(
        '[FCM] Skipping native FirebaseMessaging init on $defaultTargetPlatform.',
      );
      return;
    }

    if (!_isFirebaseReady) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        }
        _isFirebaseReady = true;
      } catch (e) {
        _isFirebaseReady = false;
        debugPrint('[FCM] Firebase.initializeApp failed: $e');
        return;
      }
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (_) {}

    await _initLocalNotifications();

    final messaging = FirebaseMessaging.instance;

    try {
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      debugPrint('[FCM] Permission setup warning: $e');
    }

    // Listen for rotated FCM registration tokens
    // ignore: deprecated_member_use
    _tokenRefreshSub ??= messaging.onTokenRefresh.listen((newToken) async {
      _latestFcmToken = newToken.trim();
      await _pushTokenToServerIfAuthenticated(_latestFcmToken!);
    });

    // Display native heads-up banner & forward foreground messages to UI
    _foregroundMessageSub ??=
        FirebaseMessaging.onMessage.listen((message) async {
      await _showForegroundLocalNotification(message);
      _foregroundController.add(message);
    });

    final token = await _fetchDeviceFcmToken();
    if (token != null) {
      await _pushTokenToServerIfAuthenticated(token);
    }
  }

  /// Sends the device's FCM token to `POST /api/v1/notifications/fcm-token`
  /// immediately after login or session restoration.
  Future<void> syncTokenToBackend() async {
    if (!_isFirebaseReady) {
      await init();
    }
    if (!_isFirebaseReady) {
      debugPrint(
        '[FCM] Skipping POST /notifications/fcm-token — Firebase is not available on this platform.',
      );
      return;
    }

    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {}

    final token = (_latestFcmToken != null && _latestFcmToken!.isNotEmpty)
        ? _latestFcmToken
        : await _fetchDeviceFcmToken();

    if (token != null && token.isNotEmpty) {
      await _pushTokenToServerIfAuthenticated(token);
    }
  }

  /// Removes this device's FCM token via `DELETE /api/v1/notifications/fcm-token`
  /// BEFORE the auth JWT is cleared on logout.
  Future<void> removeTokenFromBackend() async {
    try {
      await apiService.deleteFcmToken(_latestFcmToken);
    } catch (e) {
      debugPrint('[FCM] Failed to remove FCM token on logout: $e');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _foregroundMessageSub?.cancel();
    await _foregroundController.close();
  }
}
