import 'dart:convert';
import 'package:http/http.dart' as http;

class OneSignalService {

  static const String _appId  = "c5ac6113-6d4f-4cd1-ac3e-11d86272384d";
  static const String _apiKey = "os_v2_app_ywwgce3nj5gndlb6chmge4ryjv4tby7qxzhu6cv6pncbfr4jpi4k24adb4666ltyrhdpsp2qhkaejov2yq37ht7klj5n3ns5ygdscqy";

  static const String _url = "https://onesignal.com/api/v1/notifications";

  // ── Send to multiple roles ─────────────────────────
  static Future<void> sendToRoles({
    required List<String> roles,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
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
    await _send(filters: filters, title: title, message: message, data: data);
  }

  // ── Send to specific user ──────────────────────────
  static Future<void> sendToUser({
    required String mobile,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    await _send(
      filters: [
        {"field": "tag", "key": "mobile", "relation": "=", "value": mobile},
      ],
      title: title,
      message: message,
      data: data,
    );
  }

  // ── Core sender ────────────────────────────────────
  static Future<void> _send({
    required List<Map<String, dynamic>> filters,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Basic $_apiKey",
        },
        body: jsonEncode({
          "app_id": _appId,
          "filters": filters,
          "headings": {"en": title},
          "contents": {"en": message},
          "data": data ?? {},
        }),
      );
      print('Notification sent: ${response.statusCode}');
    } catch (e) {
      print('Notification error: $e');
    }
  }
}