import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentDetailsScreen extends StatelessWidget {
  final String mobile;
  const StudentDetailsScreen({super.key, required this.mobile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Details"),
        backgroundColor: const Color(0xff0F2854),
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('approved_users')
            .doc(mobile)
            .get(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Name: ${data['name']}"),
                Text("Mobile: ${data['mobile']}"),
                Text("Room: ${data['room']}"),
                Text("Role: ${data['role']}"),
                Text("Approved: ${data['approved']}"),
              ],
            ),
          );
        },
      ),
    );
  }
}
