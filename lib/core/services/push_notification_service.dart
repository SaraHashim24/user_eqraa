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
    await requestPermission();
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
    await getToken();
    await setupLocalNotifications();
    listenToMessages();
    await checkForInitialMessage();
  }

  Future<void> requestPermission() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<String?> getToken() async {
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on FirebaseException catch (error, stackTrace) {
      log(
        'Could not retrieve Firebase Messaging token.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> setupLocalNotifications() async {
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
        final notification = _decodePayload(response.payload);
        if (notification != null) {
          handleNotificationTap(data: notification);
        }
      },
    );

    final androidNotifications = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidNotifications?.createNotificationChannel(_channel);
  }

  void listenToMessages() {
    FirebaseMessaging.onMessage.listen(showLocalNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => handleNotificationTap(message: message),
    );
  }

  Future<void> checkForInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _pendingNotification = _payloadFor(initialMessage);
      return;
    }

    final launchDetails = await _localNotifications
        .getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _pendingNotification = _decodePayload(
        launchDetails?.notificationResponse?.payload,
      );
    }
  }

  Future<void> showLocalNotification(RemoteMessage message) async {
    final title = _messageText(
      message.notification?.title,
      message.data['title'],
    );
    final body = _messageText(message.notification?.body, message.data['body']);
    if (title == null && body == null) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'eqraa_notifications',
          'Eqraa notifications',
          channelDescription: 'Notifications from the Eqraa library',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _localNotifications.show(
      id: message.hashCode,
      title: title ?? 'Eqraa',
      body: body ?? '',
      notificationDetails: platformDetails,
      payload: jsonEncode(_payloadFor(message)),
    );
  }
 
  void handleNotificationTap({
    Map<String, dynamic>? data,
    RemoteMessage? message,
  }) {
    final notification = message != null ? _payloadFor(message) : data;
    if (notification == null) return;

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _pendingNotification = notification;
      return;
    }

    final notificationData = notification['data'];
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PushNotificationPage(
          title: notification['title'] as String?,
          body: notification['body'] as String?,
          data: notificationData is Map<String, dynamic>
              ? notificationData
              : const {},
        ),
      ),
    );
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

  void openPendingNotification() {
    final notification = _pendingNotification;
    _pendingNotification = null;
    if (notification != null) handleNotificationTap(data: notification);
  }
}
