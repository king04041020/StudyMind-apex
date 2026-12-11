import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

const String _webVapidKey = String.fromEnvironment('FCM_WEB_VAPID_KEY');

class PushNotifications {
  PushNotifications._();

  static bool _initialized = false;
  static VoidCallback? _onNotificationTap;

  static Future<void> initialize({required VoidCallback onNotificationTap}) async {
    _onNotificationTap = onNotificationTap;
    if (_initialized || FirebaseAuth.instance.currentUser == null) return;
    _initialized = true;

    try {
      final messaging = FirebaseMessaging.instance;
      final permission = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (permission.authorizationStatus == AuthorizationStatus.denied) return;

      if (kIsWeb && _webVapidKey.isEmpty) {
        debugPrint('FCM Web: configure FCM_WEB_VAPID_KEY pour activer les notifications push.');
        return;
      }

      final token = await messaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
      if (token != null && token.isNotEmpty) {
        await _registerToken(token);
      }
      messaging.onTokenRefresh.listen((token) {
        _registerToken(token);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((_) {
        _onNotificationTap?.call();
      });
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _onNotificationTap?.call();
      }
    } catch (error, stack) {
      debugPrint('Initialisation FCM impossible: $error');
      debugPrintStack(stackTrace: stack);
    }
  }

  static Future<void> _registerToken(String token) async {
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    try {
      await FirebaseFunctions.instance.httpsCallable('registerPushToken').call({
        'token': token,
        'platform': platform,
      });
    } catch (error) {
      debugPrint('Enregistrement du jeton FCM impossible: $error');
    }
  }
}
