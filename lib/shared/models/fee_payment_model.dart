class FeePaymentModel {
  const FeePaymentModel({
    required this.student,
    required this.category,
    required this.amount,
    required this.status,
  });

  final String student;
  final String category;
  final int amount;
  final String status;
}
