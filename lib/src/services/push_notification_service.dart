import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../firebase_options.dart';
import 'push_navigation.dart';
import 'quotepro_api_client.dart';

const _androidChannelId = 'quotepro_alerts';
const _androidChannelName = 'Quote and payment alerts';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

QuoteProApiClient? _sessionApi;
String? _sessionBearer;

String? _lastRegisteredFcmToken;
final StreamController<Map<String, dynamic>> _pushEventController =
    StreamController<Map<String, dynamic>>.broadcast();

Stream<Map<String, dynamic>> get pushNotificationEvents =>
    _pushEventController.stream;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> bootstrapPushNotifications() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization skipped: $error\n$stackTrace');
    if (Firebase.apps.isEmpty) {
      return;
    }
  }

  await _localNotifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
    onDidReceiveNotificationResponse: _onLocalNotificationResponse,
  );

  await _ensureAndroidChannel();

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    await _registerTokenWithBackend(newToken);
  });

  FirebaseMessaging.onMessage.listen(_onForegroundRemoteMessage);

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    _handleMessageNavigation(message.data);
  });

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
}

Future<void> _ensureAndroidChannel() async {
  final androidImpl = _localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  await androidImpl?.createNotificationChannel(
    const AndroidNotificationChannel(
      _androidChannelId,
      _androidChannelName,
      importance: Importance.high,
    ),
  );
}

void _onLocalNotificationResponse(NotificationResponse response) {
  final payload = response.payload;
  if (payload == null || payload.isEmpty) {
    return;
  }
  try {
    final map = jsonDecode(payload) as Map<String, dynamic>;
    _handleMessageNavigation(map);
  } catch (_) {}
}

void _handleMessageNavigation(Map<String, dynamic> data) {
  final quoteId = data['quoteId'] as String?;
  if (quoteId != null && quoteId.isNotEmpty) {
    PushNavigation.goToQuoteTracking(quoteId);
  }
}

Future<void> _onForegroundRemoteMessage(RemoteMessage message) async {
  final notification = message.notification;
  final title = notification?.title ?? message.data['title'] as String?;
  final body = notification?.body ?? message.data['body'] as String?;
  _pushEventController.add(message.data);
  if (title == null || body == null) {
    return;
  }

  await _localNotifications.show(
    id: message.hashCode,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: jsonEncode(message.data),
  );
}

Future<void> bindPushSession({
  required QuoteProApiClient api,
  required String? bearerToken,
}) async {
  _sessionApi = api;
  _sessionBearer = bearerToken;
}

Future<void> syncPushNotifications({
  required QuoteProApiClient api,
  required String? bearerToken,
  required bool showPermissionPrompt,
}) async {
  await bindPushSession(api: api, bearerToken: bearerToken);

  if (bearerToken == null || bearerToken.isEmpty) {
    await unregisterPushToken(api);
    return;
  }

  if (Firebase.apps.isEmpty) {
    return;
  }

  if (Platform.isAndroid && showPermissionPrompt) {
    await Permission.notification.request();
  }

  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission(provisional: true);

  final authorizedIos =
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;
  if (!Platform.isAndroid && !authorizedIos) {
    return;
  }

  final fcmToken = await messaging.getToken();
  if (fcmToken == null || fcmToken.isEmpty) {
    return;
  }

  await _registerTokenWithBackend(fcmToken);
}

Future<void> promptPushNotificationsAfterOnboarding({
  required QuoteProApiClient api,
  required String bearerToken,
}) async {
  await syncPushNotifications(
    api: api,
    bearerToken: bearerToken,
    showPermissionPrompt: true,
  );
}

Future<void> refreshPushRegistrationQuiet({
  required QuoteProApiClient api,
  required String bearerToken,
}) async {
  await syncPushNotifications(
    api: api,
    bearerToken: bearerToken,
    showPermissionPrompt: false,
  );
}

Future<void> _registerTokenWithBackend(String fcmToken) async {
  final api = _sessionApi;
  final bearer = _sessionBearer;
  if (api == null || bearer == null || bearer.isEmpty) {
    return;
  }

  try {
    await api.upsertPushToken(
      token: bearer,
      fcmToken: fcmToken,
      platform: Platform.isIOS ? 'ios' : 'android',
    );
    _lastRegisteredFcmToken = fcmToken;
  } catch (error, stackTrace) {
    debugPrint('Push token registration failed: $error\n$stackTrace');
  }
}

Future<void> unregisterPushToken(QuoteProApiClient api) async {
  final bearer = _sessionBearer;

  if (Firebase.apps.isEmpty) {
    _sessionBearer = null;
    _sessionApi = null;
    _lastRegisteredFcmToken = null;
    return;
  }

  final token =
      _lastRegisteredFcmToken ?? await FirebaseMessaging.instance.getToken();

  if (bearer != null &&
      bearer.isNotEmpty &&
      token != null &&
      token.isNotEmpty) {
    try {
      await api.deletePushToken(token: bearer, fcmToken: token);
    } catch (_) {}
  }

  _lastRegisteredFcmToken = null;
  _sessionBearer = null;
  _sessionApi = null;
  try {
    await FirebaseMessaging.instance.deleteToken();
  } catch (_) {}
}

Future<void> handleInitialPushMessage() async {
  if (Firebase.apps.isEmpty) {
    return;
  }
  final initial = await FirebaseMessaging.instance.getInitialMessage();
  if (initial != null) {
    _handleMessageNavigation(initial.data);
  }
}
