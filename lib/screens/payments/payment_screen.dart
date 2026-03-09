import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/auth_service.dart';
import '../../services/cloudinary_service.dart';
import 'payment_history_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {

  final TextEditingController amountController = TextEditingController();

  File? receiptImage;
  final picker = ImagePicker();

  bool isUploading = false;

  /// PICK IMAGE
  Future<void> pickImage() async {

    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        receiptImage = File(picked.path);
      });
    }
  }

  /// SUBMIT PAYMENT
  Future<void> submitPayment() async {

    final amount = double.tryParse(amountController.text);
final userMobile = AuthService.currentUser?['mobile'].toString();

    if (amount == null || receiptImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter amount and upload receipt")),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {

      final receiptUrl =
          await CloudinaryService.uploadReceipt(receiptImage!);

      await FirebaseFirestore.instance
          .collection("payment_requests")
          .add({
        "userMobile": userMobile,
        "amount": amount,
        "receiptUrl": receiptUrl,
        "status": "pending",
        "timestamp": FieldValue.serverTimestamp(),
      });

      amountController.clear();

      setState(() {
        receiptImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment submitted")),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );

    }

    setState(() {
      isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    final userMobile = AuthService.currentUser?['mobile'];

    return Scaffold(

      backgroundColor: const Color(0xFFF2F3F7),

      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        title: const Text(
          "Payments",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("approved_users")
            .doc(userMobile)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          double totalFees = (data['totalFees'] ?? 0).toDouble();
          double paidFees = (data['paidFees'] ?? 0).toDouble();

          double remaining = totalFees - paidFees;
          double progress = totalFees == 0 ? 0 : paidFees / totalFees;

          return SingleChildScrollView(

            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// SUMMARY CARD

                Container(
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Column(
                    children: [

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [

                          _buildSummary("₹ ${totalFees.toInt()}", "Total", Colors.black),

                          _buildSummary("₹ ${paidFees.toInt()}", "Paid", Colors.green),

                          _buildSummary("₹ ${remaining.toInt()}", "Remaining", Colors.red),
                        ],
                      ),

                      const SizedBox(height: 15),

                      /// PROGRESS BAR

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade300,
                          color: Colors.green,
                        ),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Upload Payment Receipt",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                /// AMOUNT FIELD

                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,

                  decoration: InputDecoration(
                    hintText: "Paid Amount",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),

                const SizedBox(height: 15),

                /// RECEIPT PICKER

                GestureDetector(
                  onTap: pickImage,

                  child: Container(
                    height: 120,
                    width: double.infinity,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue),
                      color: Colors.white,
                    ),

                    child: receiptImage == null
                        ? const Center(child: Text("Upload Receipt"))
                        : Image.file(receiptImage!, fit: BoxFit.cover),
                  ),
                ),

                const SizedBox(height: 20),

                /// SUBMIT BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0F2854),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),

                    onPressed: isUploading ? null : submitPayment,

                    child: isUploading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            "Submit for Verification",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 25),

                /// RECENT PAYMENTS HEADER

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    const Text(
                      "Recent Payments",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),

                    TextButton(
                      onPressed: () {

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const PaymentHistoryScreen(),
                          ),
                        );

                      },
                      child: const Text("View More"),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// RECENT 4 PAYMENTS

                StreamBuilder<QuerySnapshot>(

                  stream: FirebaseFirestore.instance
                      .collection("payment_requests")
                      .where("userMobile", isEqualTo: userMobile)
                      .orderBy("timestamp", descending: true)
                      .limit(4)
                      .snapshots(),

                  builder: (context, snapshot) {

                    if (snapshot.hasError) {
                      return Text("Error: ${snapshot.error}");
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Text("No payments yet");
                    }

                    return Column(
                      children: docs.map((doc) {

                        final data =
                            doc.data() as Map<String, dynamic>;

                        Color statusColor = Colors.orange;

                        if (data['status'] == "approved") {
                          statusColor = Colors.green;
                        }

                        if (data['status'] == "rejected") {
                          statusColor = Colors.red;
                        }

                        return Card(

                          child: ListTile(

                            leading: const Icon(Icons.payment),

                            title: Text("₹ ${data['amount']}"),

                            subtitle: Text(
                              data['status'],
                              style: TextStyle(
                                  color: statusColor),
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

  Widget _buildSummary(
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