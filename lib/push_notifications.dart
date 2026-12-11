import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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

      final token = await messaging.getToken(vapidKey: kIsWeb ? _webVapidKey : null);
      if (token != null && token.isNotEmpty) await _registerToken(token);
      messaging.onTokenRefresh.listen(_registerToken);
      FirebaseMessaging.onMessageOpenedApp.listen((_) => _onNotificationTap?.call());
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) _onNotificationTap?.call();
    } catch (error, stack) {
      debugPrint('Initialisation FCM impossible: $error');
      debugPrintStack(stackTrace: stack);
    }
  }

  static Future<void> _registerToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    final tokenId = sha256.convert(utf8.encode(token)).toString();
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('pushTokens')
          .doc(tokenId)
          .set({
        'token': token,
        'platform': platform,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Enregistrement du jeton FCM impossible: $error');
    }
  }
}
