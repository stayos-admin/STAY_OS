import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class OneSignalService {
  // 🔐 Pulling secrets from .env (NOT hardcoded)
  static final String _appId = dotenv.env['ONESIGNAL_APP_ID'] ?? "";
  static final String _apiKey = dotenv.env['ONESIGNAL_API_KEY'] ?? "";
  static const String _url = "https://onesignal.com/api/v1/notifications";

  /// 🎓 1. Send Notification to Specific Roles (e.g., ['student', 'staff'])
  static Future<void> sendToRoles({
    required List<String> roles,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    // Construct filters: {"field": "tag", "key": "role", "relation": "=", "value": "student"}
    final List<Map<String, dynamic>> filters = [];
    
    for (int i = 0; i < roles.length; i++) {
      if (i > 0) filters.add({"operator": "OR"});
      filters.add({
        "field": "tag",
        "key": "role",
        "relation": "=",
        "value": roles[i],
      });
    }

    await _executeSend(
      filters: filters,
      title: title,
      message: message,
      data: data,
    );
  }

  /// 📱 2. Send Notification to a Single User by Mobile Number
  static Future<void> sendToUser({
    required String mobile,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    final List<Map<String, dynamic>> filters = [
      {
        "field": "tag", 
        "key": "mobile", 
        "relation": "=", 
        "value": mobile
      },
    ];

    await _executeSend(
      filters: filters,
      title: title,
      message: message,
      data: data,
    );
  }

  /// 🚀 3. Core REST API Logic
  static Future<void> _executeSend({
    required List<Map<String, dynamic>> filters,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    // Validation
    if (_appId.isEmpty || _apiKey.isEmpty) {
      debugPrint("❌ OneSignal Error: API Keys are missing in .env file!");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          "Content-Type": "application/json; charset=utf-8",
          "Authorization": "Basic $_apiKey", // Server API Key
        },
        body: jsonEncode({
          "app_id": _appId,
          "filters": filters,
          "headings": {"en": title},
          "contents": {"en": message},
          "data": data ?? {},
          "android_accent_color": "FF0000FF", // Optional: StayOS Brand Color
          "small_icon": "ic_stat_onesignal_default",
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Notification Sent Successfully: ${response.body}");
      } else {
        debugPrint("⚠️ OneSignal API Failure (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Network Error sending notification: $e");
    }
  }
}