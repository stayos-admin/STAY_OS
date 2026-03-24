import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:onesignal_flutter/onesignal_flutter.dart';

// Your existing service/screen imports
import '../../services/auth_service.dart';
import '../home/home_screen.dart';
import '../warden/warden_dashboard_screen.dart';
import '../mess_coordinator/mess_coordinator_dashboard_screen.dart';
import '../accountant/accountant_dashboard_screen.dart';
import '../warden/warden_exit_manager_screen.dart';
import 'signup_screen.dart'; // Ensure this import is here

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool hidePassword = true;
  bool loading = false;

  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  static const Color primaryDark = Color(0xff0F2854);
  static const Color cardBg = Color(0xffEFEFEF);

  final Map<String, Widget> roleScreens = {
    'student': const HomeScreen(),
    'pyqHandler': const HomeScreen(),
    'warden': const WardenDashboardScreen(),
    'guard': const WardenExitManagerScreen(),
    'mess_coordinator': const MessCoordinatorDashboardScreen(),
    'accountant': const AccountantDashboardScreen(),
  };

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

    final Widget? screen = roleScreens[role];
    if (screen != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => screen));
    } else {
      _showError('Unknown role: $role. Contact admin.');
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      final success = await AuthService.login(
        mobile: mobileController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (!mounted) return;
      setState(() => loading = false);
      if (success) {
        _navigateByRole(AuthService.currentRole ?? '');
      } else {
        _showError('Invalid credentials or account not approved.');
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
      _showError('Login error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: primaryDark,
      resizeToAvoidBottomInset: false, 
      body: Stack(
        children: [
          Positioned.fill(
            top: screenHeight * 0.4,
            child: Container(color: cardBg),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            physics: const ClampingScrollPhysics(),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: isKeyboardOpen ? screenHeight * 0.22 : screenHeight * 0.38,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xff5B7BB5), primaryDark],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 15),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: isKeyboardOpen ? 60 : 100,
                          width: isKeyboardOpen ? 60 : 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            'assets/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.apartment, color: primaryDark, size: 40),
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(text: "Stay", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                              TextSpan(text: "OS", style: TextStyle(color: Color(0xff00D4FF), fontSize: 32, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      minHeight: screenHeight * 0.62, 
                    ),
                    decoration: const BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                    ),
                    padding: const EdgeInsets.fromLTRB(30, 40, 30, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome Back",
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xff2A3756)),
                        ),
                        const SizedBox(height: 30),
                        _buildLabel("MOBILE NUMBER"),
                        const SizedBox(height: 8),
                        _buildInputField(
                          controller: mobileController,
                          hint: "Mobile number",
                          icon: Icons.phone_android,
                          type: TextInputType.phone,
                          validator: (val) => (val == null || val.length < 10) ? "Enter a 10-digit number" : null,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildLabel("PASSWORD"),
                            const Text("Forgot?", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildInputField(
                          controller: passwordController,
                          hint: "Password",
                          icon: Icons.lock_outline,
                          isPassword: true,
                          validator: (val) => (val == null || val.isEmpty) ? "Password required" : null,
                        ),
                        const SizedBox(height: 35),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: loading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryDark,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: loading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text("Sign In", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SignupScreen()),
                              );
                            },
                            child: RichText(
                              text: const TextSpan(
                                text: "New here? ",
                                style: TextStyle(color: Colors.black45, fontSize: 15),
                                children: [
                                  TextSpan(text: "Sign Up", style: TextStyle(color: primaryDark, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(color: Colors.black38, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8));
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? hidePassword : false,
      keyboardType: type,
      validator: validator,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: Colors.black87),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: Colors.black26, size: 20),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26, fontWeight: FontWeight.normal),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.1), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility, color: Colors.black26, size: 20),
                onPressed: () => setState(() => hidePassword = !hidePassword),
              )
            : null,
      ),
    );
  }
}