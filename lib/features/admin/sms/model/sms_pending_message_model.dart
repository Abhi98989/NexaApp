class SmsPendingMessageModel {
  final String id;
  final String recipientPhone;
  final String message;
  final int? charCount;
  final int? partsCount;

  const SmsPendingMessageModel({
    required this.id,
    required this.recipientPhone,
    required this.message,
    this.charCount,
    this.partsCount,
  });

  factory SmsPendingMessageModel.fromJson(Map<String, dynamic> json) {
    return SmsPendingMessageModel(
      id: json['id']?.toString() ?? '',
      recipientPhone: json['recipient_phone']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      charCount: json['char_count'] is int ? json['char_count'] : null,
      partsCount: json['parts_count'] is int ? json['parts_count'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipient_phone': recipientPhone,
      'message': message,
      if (charCount != null) 'char_count': charCount,
      if (partsCount != null) 'parts_count': partsCount,
    };
  }
}
