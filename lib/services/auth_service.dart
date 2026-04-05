import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';
// 1. Import for platform detection
import 'package:flutter/foundation.dart' show kIsWeb; 

class AuthService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static Map<String, dynamic>? currentUser;

  /// LOGIN
  static Future<bool> login({
    required String mobile,
    required String password,
  }) async {
    try {
      final doc = await _db.collection('approved_users').doc(mobile).get();

      if (!doc.exists) return false;

      final data = doc.data()!;

      if (data['approved'] != true) return false;
      if (data['password'] != password) return false;

      /// Save user in memory
      currentUser = data;

      /// Tag user for notifications (ONLY IF NOT WEB)
      if (!kIsWeb) {
        try {
          await NotificationService.tagUser(
            mobile: mobile,
            role: data['role'] ?? '',
          );
        } catch (e) {
          print("OneSignal Tagging failed: $e");
        }
      }

      /// Save login locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("logged_mobile", mobile);

      return true;
    } catch (e) {
      print("Login error: $e");
      return false;
    }
  }

  /// LOAD USER FROM STORAGE (AUTO LOGIN WHEN APP STARTS)
  static Future<bool> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mobile = prefs.getString("logged_mobile");

      if (mobile == null) return false;

      final doc = await _db.collection('approved_users').doc(mobile).get();

      if (!doc.exists) {
        await prefs.remove("logged_mobile");
        return false;
      }

      currentUser = doc.data();

      /// Restore notification tags (ONLY IF NOT WEB)
      if (!kIsWeb) {
        try {
          await NotificationService.tagUser(
            mobile: mobile,
            role: currentUser?['role'] ?? '',
          );
        } catch (e) {
          print("OneSignal Restore failed: $e");
        }
      }

      return true;
    } catch (e) {
      print("Session load error: $e");
      return false;
    }
  }

  /// ROLE
  static String? get currentRole {
    return currentUser?['role'];
  }

  static String? get currentUserName {
    return currentUser?['name'];
  }

  static String? get currentUserMobile {
    return currentUser?['mobile'];
  }

  /// ROLE HELPERS
 
  static bool isWarden() {
    return currentRole == 'warden';
  }
  static bool isGuard() {
    return currentRole == 'guard';
  }
  static bool isAccountant() {
    return currentRole == 'accountant';
  }
  static bool isStudent() {
    return currentRole == 'student';
  }

  static bool isMessCoordinator() {
    return currentRole == 'mess_coordinator';
  }

  static bool isPyqHandler() {
    return currentRole == 'pyqHandler';
  }

  /// LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    /// Remove saved login
    await prefs.remove("logged_mobile");

    currentUser = null;

    /// Remove notification tags (ONLY IF NOT WEB)
    if (!kIsWeb) {
      try {
        await NotificationService.clearUser();
      } catch (e) {
        print("OneSignal Clear failed: $e");
      }
    }
  }
}