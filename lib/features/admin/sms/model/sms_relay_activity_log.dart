class SmsRelayActivityLog {
  final DateTime time;
  final String phone;
  final String status; // 'DELIVERED', 'FAILED', 'LAUNCHED_APP'
  final String note;

  const SmsRelayActivityLog({
    required this.time,
    required this.phone,
    required this.status,
    required this.note,
  });

  bool get isDelivered => status == 'DELIVERED';
}
