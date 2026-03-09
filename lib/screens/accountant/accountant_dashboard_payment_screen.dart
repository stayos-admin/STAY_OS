import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'accountant_payment_screen.dart';

class AccountantDashboardPaymentScreen extends StatelessWidget {
  const AccountantDashboardPaymentScreen({super.key});

  static const Color primary = Color(0xff0F2854);

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        title: const Text(
          "Finance Panel",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection("approved_users")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final students = snapshot.data!.docs;

          return ListView.builder(

            padding: const EdgeInsets.all(12),

            itemCount: students.length,

            itemBuilder: (context, index) {

              final data =
                  students[index].data() as Map<String, dynamic>;

              final mobile = data['mobile'];

              double total =
                  (data['totalFees'] ?? 0).toDouble();

              double paid =
                  (data['paidFees'] ?? 0).toDouble();

              double remaining = total - paid;

              return Card(

                elevation: 2,

                margin: const EdgeInsets.only(bottom: 12),

                child: Padding(

                  padding: const EdgeInsets.all(14),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      /// NAME + ROOM

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          Text(
                            data['name'] ?? "",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "Room ${data['room'] ?? ""}",
                            style: const TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// FEES ROW

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          Text("Total: ₹${total.toInt()}"),

                          Text(
                            "Paid: ₹${paid.toInt()}",
                            style:
                                const TextStyle(color: Colors.green),
                          ),

                          Text(
                            "Remaining: ₹${remaining.toInt()}",
                            style:
                                const TextStyle(color: Colors.red),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// PROGRESS BAR

                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(8),

                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : paid / total,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade300,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// ADD PAYMENT BUTTON

                      Align(

                        alignment: Alignment.centerRight,

                        child: ElevatedButton(

                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                          ),

                          onPressed: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AccountantPaymentScreen(
                                  userMobile: mobile,
                                ),
                              ),
                            );

                          },

                          child: const Text(
                            "Add Payment",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}