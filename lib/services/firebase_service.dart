import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:educonnect/firebase_options.dart';

class FirebaseService {
  static Future<void> initialize() async {
    await Firebase.initializeApp(options: currentPlatform);
    FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
  }

  static Future<String?> requestPermissionAndGetToken() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    return messaging.getToken();
  }

  static void listenForegroundMessages(void Function(String title, String body) onMessage) {
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        onMessage(notification.title ?? 'اعلان جدید', notification.body ?? '');
      }
    });
  }

  @pragma('vm:entry-point')
  static Future<void> _backgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp(options: currentPlatform);
    debugPrint('Background message: ${message.messageId}');
  }
}
