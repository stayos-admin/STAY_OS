import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AccountantPaymentScreen extends StatefulWidget {
  final String userMobile;

  const AccountantPaymentScreen({
    super.key,
    required this.userMobile,
  });

  @override
  State<AccountantPaymentScreen> createState() =>
      _AccountantPaymentScreenState();
}

class _AccountantPaymentScreenState
    extends State<AccountantPaymentScreen> {

  final TextEditingController amountController =
      TextEditingController();

  bool isSaving = false;

  /// ADD PAYMENT BY ACCOUNTANT
  Future<void> addPayment() async {

    final amount =
        double.tryParse(amountController.text);

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter amount")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final db = FirebaseFirestore.instance;

    final userRef =
        db.collection("approved_users").doc(widget.userMobile);

    final userDoc = await userRef.get();

    final userData = userDoc.data()!;

    double paid =
        (userData['paidFees'] ?? 0).toDouble();

    /// UPDATE USER PAID FEES
    await userRef.update({
      "paidFees": paid + amount
    });

    /// ADD HISTORY RECORD
    await db.collection("payment_requests").add({

      "userMobile": widget.userMobile,
      "amount": amount,
      "status": "approved",
      "timestamp": FieldValue.serverTimestamp(),
      "addedBy": "accountant"

    });

    amountController.clear();

    setState(() {
      isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment Added")),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF2F3F7),

      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),

        title: const Text(
          "Student Payments",
          style: TextStyle(color: Colors.white),
        ),

        iconTheme:
            const IconThemeData(color: Colors.white),
      ),

      body: StreamBuilder<DocumentSnapshot>(

        stream: FirebaseFirestore.instance
            .collection("approved_users")
            .doc(widget.userMobile)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>;

          double totalFees =
              (data['totalFees'] ?? 0).toDouble();

          double paidFees =
              (data['paidFees'] ?? 0).toDouble();

          double remaining = totalFees - paidFees;

          double progress =
              totalFees == 0 ? 0 : paidFees / totalFees;

          return SingleChildScrollView(

            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                /// SUMMARY CARD

                Container(
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(14),
                  ),

                  child: Column(
                    children: [

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceAround,

                        children: [

                          _summary(
                              "₹ ${totalFees.toInt()}",
                              "Total",
                              Colors.black),

                          _summary(
                              "₹ ${paidFees.toInt()}",
                              "Paid",
                              Colors.green),

                          _summary(
                              "₹ ${remaining.toInt()}",
                              "Remaining",
                              Colors.red),
                        ],
                      ),

                      const SizedBox(height: 15),

                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(10),

                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor:
                              Colors.grey.shade300,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Add Payment",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                /// AMOUNT INPUT

                TextField(
                  controller: amountController,
                  keyboardType:
                      TextInputType.number,

                  decoration: InputDecoration(
                    hintText: "Enter Amount",
                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(8)),
                  ),
                ),

                const SizedBox(height: 20),

                /// ADD PAYMENT BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(

                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xff0F2854),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(25),
                      ),
                    ),

                    onPressed:
                        isSaving ? null : addPayment,

                    child: isSaving
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : const Text(
                            "Add Payment",
                            style: TextStyle(
                                color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Recent Payments",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                /// PAYMENT HISTORY

                StreamBuilder<QuerySnapshot>(

                  stream: FirebaseFirestore.instance
                      .collection("payment_requests")
                      .where("userMobile",
                          isEqualTo:
                              widget.userMobile)
                      .orderBy("timestamp",
                          descending: true)
                      .limit(5)
                      .snapshots(),

                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const SizedBox();
                    }

                    final docs =
                        snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Text(
                          "No payments yet");
                    }

                    return Column(
                      children: docs.map((doc) {

                        final data =
                            doc.data()
                                as Map<String,
                                    dynamic>;

                        Color color = Colors.orange;

                        if (data['status'] ==
                            "approved") {
                          color = Colors.green;
                        }

                        if (data['status'] ==
                            "rejected") {
                          color = Colors.red;
                        }

                        return Card(
                          child: ListTile(

                            leading:
                                const Icon(Icons.payment),

                            title: Text(
                                "₹ ${data['amount']}"),

                            subtitle: Text(
                              data['status'],
                              style:
                                  TextStyle(
                                      color:
                                          color),
                            ),
                          ),
                        );

                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summary(
      String amount, String label, Color color) {

    return Column(
      children: [

        Text(
          amount,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color),
        ),

        const SizedBox(height: 4),

        Text(label),
      ],
    );
  }
}