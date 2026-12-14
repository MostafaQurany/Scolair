import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../errors/app_logger.dart';

abstract final class FcmService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Initializes FCM permissions, retrieves and logs the device registration token,
  /// and listens for token refresh events.
  static Future<void> initialize() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      AppLogger.info(
        'FCM Permission authorization status: ${settings.authorizationStatus}',
      );

      final token = await _messaging.getToken();
      _logToken(token);

      _messaging.onTokenRefresh.listen((newToken) {
        AppLogger.info('FCM Token refreshed:');
        _logToken(newToken);
      });
    } catch (e, stackTrace) {
      AppLogger.error('Error during FCM initialization', e, stackTrace);
    }
  }

  /// Returns the current FCM token.
  static Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to retrieve FCM token', e, stackTrace);
      return null;
    }
  }

  static void _logToken(String? token) {
    final message = '''
==================================================
[FCM TOKEN]
$token
==================================================''';
    AppLogger.info(message);
    debugPrint(message);
  }
}
