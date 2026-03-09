import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class PaymentHistoryScreen extends StatelessWidget {

  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final userMobile = AuthService.currentUser?['mobile'];

    return Scaffold(

      appBar: AppBar(
        title: const Text("Payment History",style: TextStyle(color: Colors.white),),
        backgroundColor: const Color(0xff0F2854),
         iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection("payment_requests")
            .where("userMobile", isEqualTo: userMobile)
            .orderBy("timestamp", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No payments yet"));
          }

          return ListView.builder(

            itemCount: docs.length,

            itemBuilder: (context, index) {

              final data = docs[index].data() as Map<String, dynamic>;

              return Card(

                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

                child: ListTile(

                  leading: const Icon(Icons.payment),

                  title: Text("₹ ${data['amount']}"),

                  subtitle: Text(data['status']),

                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),

                ),
              );
            },
          );
        },
      ),
    );
  }
}