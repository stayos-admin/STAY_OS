import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
// Add this import for kIsWeb
import 'package:flutter/foundation.dart' show kIsWeb; 

import 'screens/auth/auth_gate.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'providers/poll_provider.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  await AuthService.loadUser();

  // 2. Initialize OneSignal ONLY if NOT on Web
  if (!kIsWeb) {
    try {
      await NotificationService.initialize();
      
      // This triggers the native "Allow Notifications" popup
      await OneSignal.Notifications.requestPermission(true);

      // Debug: Print the OneSignal ID to verify connection
      final id = await OneSignal.User.getOnesignalId();
      print("✅ OneSignal User ID: $id");
    } catch (e) {
      print("❌ OneSignal Initialization Error: $e");
    }
  } else {
    print("🌐 Running on Web: OneSignal skipped (Mobile only).");
  }

  runApp(const StayOSApp());
}

class StayOSApp extends StatelessWidget {
  const StayOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PollProvider(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        home: AuthGate(),
      ),
    );
  }
}