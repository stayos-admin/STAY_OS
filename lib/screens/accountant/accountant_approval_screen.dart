import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AccountantApprovalScreen extends StatefulWidget {
  const AccountantApprovalScreen({super.key});

  @override
  State<AccountantApprovalScreen> createState() => _AccountantApprovalScreenState();
}

class _AccountantApprovalScreenState extends State<AccountantApprovalScreen> {
  static const Color primaryDark = Color(0xff0F2854);
  static const Color accentBlue = Color(0xff3D63FF);

  // ── APPROVE LOGIC ──
  Future<void> _approveUser(DocumentSnapshot userDoc) async {
    final data = userDoc.data() as Map<String, dynamic>;
    try {
      await FirebaseFirestore.instance.collection("approved_users").doc(userDoc.id).set({
        ...data,
        "approved": true,
        "approvedAt": FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance.collection("users_pending").doc(userDoc.id).delete();
      _showToast("Student Approved!");
    } catch (e) {
      _showToast("Error: $e");
    }
  }

  // ── REJECT LOGIC ──
  Future<void> _rejectUser(DocumentSnapshot userDoc) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Reject Registration?"),
        content: const Text("This will permanently delete this request. The student will not be able to login."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("Reject", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection("users_pending").doc(userDoc.id).delete();
      _showToast("Registration Deleted.");
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Pending Approvals",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("users_pending").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: primaryDark));
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  const Text("No pending registrations", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final user = docs[index];
              final data = user.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔵 HEADER STRIP (Matching Students UI)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xffEEF4FB),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xffD6E4F5),
                            child: Icon(Icons.person_add, color: Color(0xff5C6F91)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'] ?? 'New Student',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryDark),
                                ),
                                Text("Room ${data['room']} • ID: ${user.id}", 
                                  style: const TextStyle(fontSize: 12, color: Colors.black45)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _rejectUser(user),
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🏷️ INFO ROW
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("TOTAL FEES", style: TextStyle(color: Colors.black26, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                            Text("₹${data['totalFees']}", 
                              style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        
                        // APPROVE BUTTON
                        ElevatedButton.icon(
                          onPressed: () => _approveUser(user),
                          icon: const Icon(Icons.check_circle_rounded, size: 18),
                          label: const Text("Approve"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}