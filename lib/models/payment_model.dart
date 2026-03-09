class PaymentModel {

  final String userMobile;
  final double amount;
  final String receiptUrl;
  final String status;

  PaymentModel({
    required this.userMobile,
    required this.amount,
    required this.receiptUrl,
    required this.status,
  });

}