import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  static const Color primary = Color(0xff0F2854);

  /// CALL CONTACT
  Future<void> callNumber(String phone) async {
    final Uri callUri = Uri.parse("tel:$phone");
    try {
      if (await canLaunchUrl(callUri)) {
        await launchUrl(callUri);
      }
    } catch (e) {
      debugPrint("Could not launch call: $e");
    }
  }

  /// SEND EMERGENCY REQUEST
  Future<void> sendEmergency(BuildContext context, String type) async {
    // 1. Safe access to user data (Avoiding the '!' crash)
    final user = AuthService.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: User session not found. Please re-login.")),
      );
      return;
    }

    try {
      // 2. Extract data with fallback values to prevent null errors in Firestore
      final String userMobile = (user['mobile'] ?? "Unknown").toString();
      final String name = (user['name'] ?? "Unknown User").toString();
      final String room = (user['room'] ?? "N/A").toString();

      await FirebaseFirestore.instance.collection("emergency_requests").add({
        "userMobile": userMobile,
        "name": name,
        "room": room,
        "type": type, // normal or critical
        "status": "pending",
        "timestamp": FieldValue.serverTimestamp(),
      });

      debugPrint("Emergency request saved for $userMobile");

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(type == "critical" ? "Emergency alert sent!" : "Medical help requested"),
            backgroundColor: type == "critical" ? Colors.red : Colors.orange,
          ),
        );
      }
    } catch (e) {
      debugPrint("Firestore Error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send request: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        title: const Text(
          "Emergency",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Important Contacts",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            /// CONTACT LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("emergency_contacts")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text("Error loading contacts"));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final contacts = snapshot.data!.docs;

                  if (contacts.isEmpty) {
                    return const Center(child: Text("No emergency contacts found"));
                  }

                  return ListView(
                    children: contacts.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xffFFEBEE),
                            child: Icon(Icons.local_hospital, color: Colors.red),
                          ),
                          title: Text(data['name'] ?? "No Name", 
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(data['phone'] ?? "No Phone"),
                          trailing: IconButton(
                            icon: const Icon(Icons.call, color: Colors.green),
                            onPressed: () => callNumber(data['phone'] ?? ""),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Request Medical Help",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// NORMAL HELP BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => sendEmergency(context, "normal"),
                child: const Text(
                  "Normal Medical Help",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// CRITICAL HELP BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => sendEmergency(context, "critical"),
                child: const Text(
                  "🚨 VERY EMERGENCY",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}