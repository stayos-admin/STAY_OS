import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../services/auth_service.dart';
import '../home/home_screen.dart';
import '../warden/warden_dashboard_screen.dart';
import '../mess_coordinator/mess_coordinator_dashboard_screen.dart';
import '../accountant/accountant_dashboard_screen.dart';
import '../warden/warden_exit_manager_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool hidePassword = true;
  bool loading = false;

  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  static const Color primary = Color(0xff0F2854);

  @override
  void dispose() {
    mobileController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _navigateByRole(String role) async {
    if (!mounted) return;

    if (!kIsWeb) {
      try {
        await OneSignal.User.addTagWithKey("role", role);
        await OneSignal.User.addTagWithKey("mobile", mobileController.text.trim());
      } catch (e) {
        debugPrint("OneSignal Tag Error: $e");
      }
    }

    Widget screen;

    switch (role) {
      case 'student':
      case 'pyqHandler':
        screen = const HomeScreen();
        break;
      case 'warden':
        screen = const WardenDashboardScreen();
        break;
      case 'guard':
        screen = const WardenExitManagerScreen();
        break;
      case 'mess_coordinator':
        screen = const MessCoordinatorDashboardScreen();
        break;
      case 'accountant':
        screen = const AccountantDashboardScreen();
        break;
      default:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unknown role. Contact admin.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );
    }
  }

  Future<void> _handleLogin() async {
    final mobile = mobileController.text.trim();
    final password = passwordController.text.trim();

    if (mobile.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter mobile number and password'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final success = await AuthService.login(
        mobile: mobile,
        password: password,
      );

      setState(() => loading = false);

      if (!mounted) return;

      if (success) {
        final role = AuthService.currentRole ?? '';
        await _navigateByRole(role);
      } else {
        _showError('Invalid credentials or account not approved.');
      }
    } catch (e) {
      setState(() => loading = false);
      _showError('Login error: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      // ✅ Key fix: allows scaffold to resize when keyboard appears
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xff0F2854),
      body: SingleChildScrollView(
        // ✅ Entire page scrolls up when keyboard opens — no overflow
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [

            /// ── TOP GRADIENT SECTION ──
            Container(
              // ✅ Fixed height instead of Expanded (works inside SingleChildScrollView)
              height: screenHeight * 0.38,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff5B7BB5),
                    Color(0xff4A6BA3),
                    Color(0xff3A5890),
                    Color(0xff2E4A7E),
                    Color(0xff213D6B),
                    Color(0xff0F2854),
                  ],
                  stops: [0.0, 0.18, 0.36, 0.55, 0.75, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const SizedBox(height: 30),

                  /// LOGO
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.15),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: const Icon(
                      Icons.apartment,
                      color: Colors.white,
                      size: 45,
                    ),
                  ),

                  const SizedBox(height: 18),

                  /// APP NAME
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: "Stay",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: "OS",
                          style: TextStyle(
                            color: Color(0xff00D4FF),
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// TAGLINE
                  const Text(
                    "OPERATING SYSTEM FOR HOSTEL LIFE",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            /// ── LOGIN CARD ──
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(40),
              ),
              child: Container(
                width: double.infinity,
                // ✅ Min height ensures card fills remaining screen even on large phones
                constraints: BoxConstraints(
                  minHeight: screenHeight * 0.62,
                ),
                padding: const EdgeInsets.fromLTRB(30, 35, 30, 40),
                color: const Color(0xffEFEFEF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Log In",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff2A3756),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// MOBILE LABEL
                    const Text(
                      "MOBILE NUMBER",
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// MOBILE FIELD
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: const Color(0xffE2E2E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: mobileController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          icon: Icon(Icons.phone_android),
                          hintText: "Enter your mobile number",
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// PASSWORD LABEL ROW
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "PASSWORD",
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          "Forgot?",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// PASSWORD FIELD
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: const Color(0xffE2E2E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: passwordController,
                        obscureText: hidePassword,
                        decoration: InputDecoration(
                          icon: const Icon(Icons.lock_outline),
                          hintText: "••••••••",
                          border: InputBorder.none,
                          suffix: GestureDetector(
                            onTap: () {
                              setState(() => hidePassword = !hidePassword);
                            },
                            child: Text(
                              hidePassword ? "SHOW" : "HIDE",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    /// LOGIN BUTTON ROW
                    Row(
                      children: [

                        Expanded(
                          child: GestureDetector(
                            onTap: loading ? null : _handleLogin,
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  )
                                ],
                              ),
                              child: Center(
                                child: loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        "Sign In  →",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 15),

                        /// FINGERPRINT BUTTON
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xffE2E2E2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.fingerprint,
                            size: 30,
                            color: Color(0xff2A3756),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    /// BOTTOM TEXT
                    Center(
                      child: RichText(
                        text: const TextSpan(
                          text: "New here? ",
                          style: TextStyle(color: Colors.grey),
                          children: [
                            TextSpan(
                              text: "Contact Admin",
                              style: TextStyle(
                                color: Color(0xff2A3756),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}