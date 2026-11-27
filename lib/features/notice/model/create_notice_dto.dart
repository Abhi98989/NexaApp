class CreateNoticeDto {
  final String title;
  final String? subheading;
  final String body;
  final String category; // 'ACADEMIC', 'EVENT', 'EXAM', 'HOLIDAY', 'URGENT', 'GENERAL'
  final String priority; // 'LOW', 'NORMAL', 'HIGH', 'URGENT'
  final String audienceType; // 'ALL', 'STUDENTS', 'TEACHERS', 'CLASS'
  final String? classId;
  final bool isPublic;
  final bool sendSms;
  final String? imageUrl;
  final String? attachmentUrl;

  const CreateNoticeDto({
    required this.title,
    this.subheading,
    required this.body,
    this.category = 'GENERAL',
    this.priority = 'NORMAL',
    this.audienceType = 'ALL',
    this.classId,
    this.isPublic = false,
    this.sendSms = false,
    this.imageUrl,
    this.attachmentUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (subheading != null && subheading!.isNotEmpty) 'subheading': subheading,
      'body': body,
      'category': category,
      'priority': priority,
      'audience_type': audienceType,
      if (classId != null && classId!.isNotEmpty) 'class_id': classId,
      'is_public': isPublic,
      'send_sms': sendSms,
      if (imageUrl != null && imageUrl!.isNotEmpty) 'image_url': imageUrl,
      if (attachmentUrl != null && attachmentUrl!.isNotEmpty) 'attachment_url': attachmentUrl,
    };
  }
}
