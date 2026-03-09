import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool showPassword = false;

  static const Color primary = Color(0xff0F2854);

  /// CHANGE PASSWORD FUNCTION
  Future<void> updatePassword(String newPassword) async {

    final mobile = AuthService.currentUser?['mobile'];

    if (mobile == null) return;

    await FirebaseFirestore.instance
        .collection("approved_users")
        .doc(mobile)
        .update({
      "password": newPassword,
    });

    /// Update local cache
    AuthService.currentUser?['password'] = newPassword;
  }

  /// CHANGE PASSWORD DIALOG
  void showChangePasswordDialog() {

    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Change Password"),

          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: "Enter new password",
            ),
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                final newPassword = controller.text.trim();

                if (newPassword.length < 4) {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Password too short")),
                  );

                  return;
                }

                await updatePassword(newPassword);

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Password updated")),
                );
              },
              child: const Text("Update"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final user = AuthService.currentUser;

    final name = user?['name'] ?? "";
    final mobile = user?['mobile'] ?? "";

    final room = user?['room'] ?? "";

    String floor = "";

    if (room.startsWith("A")) {
      floor = "1st Floor";
    }
    else if (room.startsWith("B")) {
      floor = "2nd Floor";
    }
    else if (room.startsWith("C")) {
      floor = "3rd Floor";
    }
    else if (room.startsWith("D")) {
      floor = "4th Floor";
    }
    else {
      floor = "Unknown";
    }

    final password = user?['password'] ?? "";
    final paidFees = user?['paidFees'] ?? 0;
    final totalFees = user?['totalFees'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const CircleAvatar(
              radius: 50,
              backgroundColor: primary,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),

            const SizedBox(height: 20),

            buildTile("Name", name),
            buildTile("Mobile", mobile),
            buildTile("Room", room),
            buildTile("Floor", floor),
            buildTile("Payments", "₹$paidFees / ₹$totalFees"),

            const SizedBox(height: 10),

            /// PASSWORD TILE

            GestureDetector(

              onTap: showChangePasswordDialog,

              child: Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Row(
                  children: [

                    const Icon(Icons.lock, color: primary),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Text(
                        showPassword ? password : "••••••••",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),

                    IconButton(
                      icon: Icon(
                        showPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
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

  Widget buildTile(String title, String value) {

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [

          Text(
            "$title: ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          Text(value),
        ],
      ),
    );
  }
}