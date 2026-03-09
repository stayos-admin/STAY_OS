import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../warden/warden_dashboard_screen.dart';
import '../mess_coordinator/mess_coordinator_dashboard_screen.dart';
import '../accountant/accountant_dashboard_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {

  @override
  void initState() {
    super.initState();

    // Run after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLogin();
    });
  }

  Future<void> _checkLogin() async {

    final hasSession = await AuthService.loadUser();

    if (!mounted) return;

    if (!hasSession) {
      _navigate(const LoginScreen());
      return;
    }

    _navigateByRole(AuthService.currentRole ?? '');
  }

  void _navigateByRole(String role) {

    Widget screen;

    switch (role) {
      case 'student':
      case 'pyqHandler':
        screen = const HomeScreen();
        break;

      case 'warden':
        screen = const WardenDashboardScreen();
        break;

      case 'mess_coordinator':
        screen = const MessCoordinatorDashboardScreen();
        break;

      case 'accountant':
        screen = const AccountantDashboardScreen();
        break;

      default:
        screen = const LoginScreen();
    }

    _navigate(screen);
  }

  void _navigate(Widget screen) {

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}