import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cloudinary_service.dart';

class PaymentService {

  final FirebaseFirestore db = FirebaseFirestore.instance;

  /// STUDENT SUBMIT PAYMENT
  Future<void> submitPayment({
    required String mobile,
    required double amount,
    required File receipt,
  }) async {

    /// Upload receipt to Cloudinary
    final receiptUrl = await CloudinaryService.uploadReceipt(receipt);

    if (receiptUrl == null) {
      throw Exception("Upload failed");
    }

    /// Save request in Firestore
    await db.collection("payment_requests").add({
      "amount": amount,
      "receiptUrl": receiptUrl,
      "status": "pending",
      "timestamp": FieldValue.serverTimestamp(),
      "userMobile": mobile,
    });
  }

  /// ACCOUNTANT APPROVE PAYMENT
  Future<void> approvePayment(DocumentSnapshot doc) async {

    final data = doc.data() as Map<String, dynamic>;

    final String mobile = data['userMobile'];
    final double amount = (data['amount'] as num).toDouble();

    final userRef = db.collection("approved_users").doc(mobile);

    final user = await userRef.get();

    double paid = (user.data()?['paidFees'] ?? 0).toDouble();

    /// Update paid fees
    await userRef.update({
      "paidFees": paid + amount
    });

    /// Mark request approved
    await doc.reference.update({
      "status": "approved"
    });
  }
}