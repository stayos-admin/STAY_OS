import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/auth_service.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  
  // --- 1. HELPER: DIAL NUMBER ---
  Future<void> _dialNumber(String number) async {
    final Uri uri = Uri.parse("tel:$number");
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Dial error: $e");
    }
  }

  // --- 2. HELPER: ADD CONTACT DIALOG ---
  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final positionController = TextEditingController();
    final mobileController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add New Contact"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: positionController,
                  decoration: const InputDecoration(labelText: "Position (e.g. Warden)"),
                ),
                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Mobile Number"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0F2854)),
              onPressed: () async {
                if (nameController.text.isNotEmpty && mobileController.text.isNotEmpty) {
                  await FirebaseFirestore.instance.collection('contacts').add({
                    "name": nameController.text.trim(),
                    "position": positionController.text.trim(),
                    "mobile": mobileController.text.trim(),
                    "createdAt": FieldValue.serverTimestamp(),
                  });
                  if (mounted) Navigator.pop(context);
                }
              },
              child: const Text("Add", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      },
    );
  }

  // --- 3. HELPER: CONFIRM & DELETE ---
  void _confirmDelete(String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete the contact for '$name'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close dialog
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await FirebaseFirestore.instance
                  .collection('contacts')
                  .doc(docId)
                  .delete();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("$name deleted")),
                );
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine Role Permissions
    final user = AuthService.currentUser;
    final String role = user?['role'] ?? 'student';

    // Logic: Only Warden, Mess Coordinator, Accountant, or Admin can edit
    final bool canManage = role == 'warden' || 
                           role == 'mess_coordinator' || 
                           role == 'accountant' || 
                           role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Staff Contacts", style: TextStyle(color: Colors.white)),
      ),

      floatingActionButton: canManage
          ? FloatingActionButton(
              backgroundColor: const Color(0xff0F2854),
              onPressed: _showAddContactDialog,
              child: const Icon(Icons.person_add, color: Colors.white),
            )
          : null,

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('contacts')
              .orderBy('name')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text("No contacts found."));
            }

            final docs = snapshot.data!.docs;

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;

                final name = data['name'] ?? 'Unknown';
                final position = data['position'] ?? 'Staff';
                final mobile = data['mobile'] ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xffE8F0FA),
                        child: Icon(Icons.person, color: Color(0xff5C6F91)),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff0F2854),
                              ),
                            ),
                            Text(
                              position,
                              style: const TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      // CALL ICON
                      IconButton(
                        onPressed: () => _dialNumber(mobile),
                        icon: const Icon(Icons.phone_in_talk, color: Colors.green),
                      ),
                      // DELETE ICON (Conditional)
                      if (canManage)
                        IconButton(
                          onPressed: () => _confirmDelete(doc.id, name),
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}