import 'package:flutter/material.dart';

class PaymentSummaryCard extends StatelessWidget {

  final double total;
  final double paid;

  const PaymentSummaryCard({
    super.key,
    required this.total,
    required this.paid,
  });

  @override
  Widget build(BuildContext context) {

    double remaining = total - paid;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [

          _build("₹${total.toInt()}", "Total", Colors.black),

          _build("₹${paid.toInt()}", "Paid", Colors.green),

          _build("₹${remaining.toInt()}", "Remaining", Colors.red),

        ],
      ),
    );
  }

  Widget _build(String amount, String label, Color color) {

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