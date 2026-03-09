import 'package:onesignal_flutter/onesignal_flutter.dart';

class NotificationService {

  static const String _appId = "c5ac6113-6d4f-4cd1-ac3e-11d86272384d";

  static Future<void> initialize() async {

    OneSignal.initialize(_appId);

    // Ask user for notification permission
    await OneSignal.Notifications.requestPermission(true);

    // Show notification when app is open (foreground)
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    // When user taps a notification
    OneSignal.Notifications.addClickListener((event) {
      final data = event.notification.additionalData;
      if (data != null) {
        _handleTap(data);
      }
    });
  }

  // Tag user with role after login
  static Future<void> tagUser({
    required String mobile,
    required String role,
  }) async {
    await OneSignal.User.addTagWithKey("mobile", mobile);
    await OneSignal.User.addTagWithKey("role", role);
  }

  // Clear tags on logout
  static Future<void> clearUser() async {
    await OneSignal.User.removeTag("mobile");
    await OneSignal.User.removeTag("role");
  }

  static void _handleTap(Map<String, dynamic> data) {
    final type = data['type'] ?? '';
    switch (type) {
      case 'poll':
        // navigate to poll screen
        break;
      case 'complaint':
        // navigate to complaints screen
        break;
      case 'menu':
        // navigate to menu screen
        break;
    }
  }
}