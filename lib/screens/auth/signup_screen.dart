import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  bool hidePassword = true;

  // Controllers
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();
  final roomController = TextEditingController();
  final feesController = TextEditingController();

  static const Color primaryDark = Color(0xff0F2854);
  static const Color accentCyan = Color(0xff00D4FF);

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    roomController.dispose();
    feesController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    try {
      String mobile = mobileController.text.trim();

      // Check if user already exists in approved or pending
      final existing = await FirebaseFirestore.instance.collection("approved_users").doc(mobile).get();
      if (existing.exists) {
        _showError("Mobile number already registered.");
        setState(() => loading = false);
        return;
      }

      // Auto-create document using Mobile as ID in 'users_pending'
      await FirebaseFirestore.instance.collection("users_pending").doc(mobile).set({
        "name": nameController.text.trim(),
        "mobile": mobile,
        "password": passwordController.text.trim(),
        "room": roomController.text.trim().toUpperCase(),
        "totalFees": int.parse(feesController.text.trim()),
        "paidFees": 0,
        "role": "student",
        "approved": false,
        "createdAt": FieldValue.serverTimestamp(),
        "pollVote": null,
      });

      _showSuccessDialog();
    } catch (e) {
      _showError("Signup Error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.mark_email_read_rounded, color: Colors.green, size: 50),
        content: const Text(
          "Registration Successful!\n\nYour details have been sent to the Accountant for approval. You can login once verified.",
          textAlign: TextAlign.center,
          style: TextStyle(color: primaryDark, fontWeight: FontWeight.w500),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to Login
              },
              child: const Text("Go to Login", style: TextStyle(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        physics: const ClampingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// ── TOP HEADER (U-CURVE) ──
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: isKeyboardOpen ? screenHeight * 0.22 : screenHeight * 0.35,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff2A4E91), primaryDark],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(60),
                    bottomRight: Radius.circular(60),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(text: "Stay", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                          TextSpan(text: "OS", style: TextStyle(color: accentCyan, fontSize: 32, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const Text("Join our community", style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              ),

              /// ── SIGNUP FORM ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(30, 30, 30, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xff1A2542))),
                    const SizedBox(height: 25),

                    _buildLabel("FULL NAME"),
                    const SizedBox(height: 8),
                    _buildInputField(nameController, "Enter full name", Icons.person_outline_rounded),

                    const SizedBox(height: 15),
                    _buildLabel("MOBILE NUMBER (FOR LOGIN)"),
                    const SizedBox(height: 8),
                    _buildInputField(mobileController, "10-digit number", Icons.phone_android_rounded, type: TextInputType.phone),

                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("ROOM NO"),
                              const SizedBox(height: 8),
                              _buildInputField(roomController, "e.g. B16", Icons.door_front_door_outlined),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("TOTAL FEES"),
                              const SizedBox(height: 8),
                              _buildInputField(feesController, "e.g. 130000", Icons.currency_rupee_rounded, type: TextInputType.number),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),
                    _buildLabel("CREATE PASSWORD"),
                    const SizedBox(height: 8),
                    _buildInputField(passwordController, "At least 6 characters", Icons.lock_outline_rounded, isPassword: true),

                    const SizedBox(height: 40),

                    /// ── REGISTER BUTTON ──
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: loading ? null : _handleSignup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: loading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text("Request Approval", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: RichText(
                          text: const TextSpan(
                            text: "Already a member? ",
                            style: TextStyle(color: Colors.black38, fontSize: 14),
                            children: [
                              TextSpan(text: "Sign In", style: TextStyle(color: primaryDark, fontWeight: FontWeight.bold)),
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
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(color: Colors.black26, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2));
  }

  Widget _buildInputField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false, TextInputType type = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? hidePassword : false,
      keyboardType: type,
      validator: (val) => (val == null || val.isEmpty) ? "Required" : null,
      style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xffF4F7FF),
        prefixIcon: Icon(icon, color: Colors.black26, size: 22),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26, fontWeight: FontWeight.normal),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xff00D4FF), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent, width: 1)),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility, color: Colors.black26, size: 22),
                onPressed: () => setState(() => hidePassword = !hidePassword),
              )
            : null,
      ),
    );
  }
}