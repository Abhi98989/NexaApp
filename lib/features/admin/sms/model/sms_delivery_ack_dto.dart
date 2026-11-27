class SmsDeliveryAckDto {
  final String id;
  final String status; // 'DELIVERED' or 'FAILED'
  final String? error;

  const SmsDeliveryAckDto({
    required this.id,
    required this.status,
    this.error,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      if (error != null) 'error': error,
    };
  }
}
