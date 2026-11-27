enum PaymentStatus {
  paid('Paid'),
  unpaid('Unpaid'),
  partial('Partial');

  const PaymentStatus(this.label);
  final String label;
}
