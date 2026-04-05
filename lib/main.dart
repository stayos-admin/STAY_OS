import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb; 
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 👈 Essential for secrets
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'screens/auth/auth_gate.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/auth_service.dart';
import 'providers/poll_provider.dart';

void main() async {
  // 1. Core initialization
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Load secrets first! 
  // This ensures OneSignal and Firebase have access to keys immediately.
  await dotenv.load(fileName: ".env");

  // 3. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // 4. Load User Session for StayOS
  await AuthService.loadUser();

  // 5. Initialize OneSignal (Mobile Only)
  if (!kIsWeb) {
    try {
      // NotificationService should handle OneSignal.Debug.setLogLevel 
      // and OneSignal.initialize(dotenv.env['ONESIGNAL_APP_ID'])
      await NotificationService.initialize();
      
      // Opt-in to notifications (triggers the native popup)
      await OneSignal.Notifications.requestPermission(true);

      // Verify the device is registered in OneSignal dashboard
      final id = await OneSignal.User.getOnesignalId();
      debugPrint("✅ OneSignal User ID: $id"); 
    } catch (e) {
      debugPrint("❌ OneSignal Initialization Error: $e");
    }
  } else {
    debugPrint("🌐 Running on Web: OneSignal skipped (Mobile only).");
  }

  runApp(const StayOSApp());
}

class StayOSApp extends StatelessWidget {
  const StayOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider( // Changed to MultiProvider in case you add more later
      providers: [
        ChangeNotifierProvider(create: (_) => PollProvider()),
      ],
      child: MaterialApp(
        title: 'StayOS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          primarySwatch: Colors.blue,
        ),
        home: const AuthGate(),
      ),
    );
  }
}