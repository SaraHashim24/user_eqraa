import 'dart:convert';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:user_eqraa/firebase_options.dart';
import 'package:user_eqraa/pages/push_notification_page.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  log('Received background push notification: ${message.messageId}');
}

class PushNotificationService {
  PushNotificationService(this.navigatorKey);

  static const _channel = AndroidNotificationChannel(
    'eqraa_notifications',
    'Eqraa notifications',
    description: 'Notifications from the Eqraa library',
    importance: Importance.max,
  );

  final GlobalKey<NavigatorState> navigatorKey;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Map<String, dynamic>? _pendingNotification;

  Future<void> initialize() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
    await _initializeLocalNotifications();

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_openRemoteNotification);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _pendingNotification = _payloadFor(initialMessage);
    } else {
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        _pendingNotification = _decodePayload(
          launchDetails?.notificationResponse?.payload,
        );
      }
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _openPayload(response.payload);
      },
    );

    final androidNotifications = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidNotifications?.createNotificationChannel(_channel);
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final title = _messageText(
      message.notification?.title,
      message.data['title'],
    );
    final body = _messageText(message.notification?.body, message.data['body']);
    if (title == null && body == null) return;

    await _localNotifications.show(
      id: message.hashCode,
      title: title ?? 'Eqraa',
      body: body ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'eqraa_notifications',
          'Eqraa notifications',
          channelDescription: 'Notifications from the Eqraa library',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(_payloadFor(message)),
    );
  }

  void _openRemoteNotification(RemoteMessage message) {
    _openNotification(_payloadFor(message));
  }

  void _openPayload(String? payload) {
    final notification = _decodePayload(payload);
    if (notification != null) _openNotification(notification);
  }

  Map<String, dynamic>? _decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) {
        throw const FormatException('Notification payload must be an object.');
      }
      final data = decoded['data'];
      return {
        'title': decoded['title'] is String ? decoded['title'] : null,
        'body': decoded['body'] is String ? decoded['body'] : null,
        'data': data is Map
            ? Map<String, dynamic>.from(data)
            : <String, dynamic>{},
      };
    } on FormatException catch (error, stackTrace) {
      log(
        'Could not read notification payload.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Map<String, dynamic> _payloadFor(RemoteMessage message) => {
    'title': _messageText(message.notification?.title, message.data['title']),
    'body': _messageText(message.notification?.body, message.data['body']),
    'data': message.data,
  };

  String? _messageText(String? notificationText, dynamic dataText) {
    if (notificationText?.isNotEmpty == true) return notificationText;
    if (dataText is String && dataText.isNotEmpty) return dataText;
    return null;
  }

  void _openNotification(Map<String, dynamic> notification) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _pendingNotification = notification;
      return;
    }

    final data = notification['data'];
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PushNotificationPage(
          title: notification['title'] as String?,
          body: notification['body'] as String?,
          data: data is Map<String, dynamic> ? data : const {},
        ),
      ),
    );
  }

  void openPendingNotification() {
    final notification = _pendingNotification;
    _pendingNotification = null;
    if (notification != null) _openNotification(notification);
  }
}
