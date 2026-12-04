class MeetingModel {
  final String id;
  final String title;
  final String description;
  final String meetingType; // 'PTM', 'ONLINE_CLASS', 'STAFF_MEETING', 'GENERAL'
  final String meetingMode; // 'ONLINE', 'IN_PERSON'
  final String meetingLink;
  final DateTime startTime;
  final DateTime endTime;
  final String hostId;
  final String hostName;
  final String? hostEmail;
  final String? classId;
  final String? className;
  final String? sectionId;
  final String? sectionName;
  final String targetRole;
  final String status; // 'SCHEDULED', 'COMPLETED', 'CANCELLED'
  final int participantCount;
  final String? myRsvpStatus;

  MeetingModel({
    required this.id,
    required this.title,
    required this.description,
    this.meetingType = 'PTM',
    this.meetingMode = 'ONLINE',
    required this.meetingLink,
    required this.startTime,
    required this.endTime,
    required this.hostId,
    this.hostName = 'Faculty',
    this.hostEmail,
    this.classId,
    this.className,
    this.sectionId,
    this.sectionName,
    this.targetRole = 'ALL',
    this.status = 'SCHEDULED',
    this.participantCount = 0,
    this.myRsvpStatus,
  });

  bool get isOnline =>
      meetingMode.toUpperCase() == 'ONLINE' ||
      meetingLink.startsWith('http://') ||
      meetingLink.startsWith('https://');

  bool get isLive {
    final now = DateTime.now();
    return status != 'CANCELLED' && now.isAfter(startTime) && now.isBefore(endTime);
  }

  bool get isPast => DateTime.now().isAfter(endTime) || status == 'COMPLETED';

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic d) {
      if (d == null) return DateTime.now();
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString()) ?? DateTime.now();
    }

    return MeetingModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      meetingType: json['meeting_type']?.toString() ?? json['meetingType']?.toString() ?? 'PTM',
      meetingMode: json['meeting_mode']?.toString() ?? json['meetingMode']?.toString() ?? 'ONLINE',
      meetingLink: json['meeting_link']?.toString() ?? json['meetingLink']?.toString() ?? '',
      startTime: parseDate(json['start_time'] ?? json['startTime']),
      endTime: parseDate(json['end_time'] ?? json['endTime']),
      hostId: json['host_id']?.toString() ?? json['hostId']?.toString() ?? '',
      hostName: json['host_name']?.toString() ?? json['hostName']?.toString() ?? 'Faculty Host',
      hostEmail: json['host_email']?.toString() ?? json['hostEmail']?.toString(),
      classId: json['class_id']?.toString() ?? json['classId']?.toString(),
      className: json['class_name']?.toString() ?? json['className']?.toString(),
      sectionId: json['section_id']?.toString() ?? json['sectionId']?.toString(),
      sectionName: json['section_name']?.toString() ?? json['sectionName']?.toString(),
      targetRole: json['target_role']?.toString() ?? json['targetRole']?.toString() ?? 'ALL',
      status: json['status']?.toString() ?? 'SCHEDULED',
      participantCount: int.tryParse(json['participant_count']?.toString() ?? json['participantCount']?.toString() ?? '0') ?? 0,
      myRsvpStatus: json['my_rsvp_status']?.toString() ?? json['myRsvpStatus']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'meeting_type': meetingType,
      'meeting_mode': meetingMode,
      'meeting_link': meetingLink,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'host_id': hostId,
      'host_name': hostName,
      if (hostEmail != null) 'host_email': hostEmail,
      'class_id': classId,
      if (className != null) 'class_name': className,
      'section_id': sectionId,
      if (sectionName != null) 'section_name': sectionName,
      'target_role': targetRole,
      'status': status,
      'participant_count': participantCount,
      if (myRsvpStatus != null) 'my_rsvp_status': myRsvpStatus,
    };
  }
}
