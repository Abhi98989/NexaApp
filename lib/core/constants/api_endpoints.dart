class ApiEndpoints {
  static const baseUrl = 'https://edu.thenexaedu.com/api/v1';

  static String get origin {
    final uri = Uri.parse(baseUrl);
    return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
  }

  /// Resolves a relative or absolute media/API path against the configured origin.
  static String resolveUrl(String? rawUrl) {
    if (rawUrl == null) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed == 'null') return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalized = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$origin$normalized';
  }

  // Auth Endpoints
  static const login = '/auth/login';
  static const logout = '/auth/logout';
  static const refresh = '/auth/refresh';
  static const profile = '/auth/profile';
  static const changePassword = '/auth/change-password';
  static const forgotPassword = '/auth/forgot-password';

  // Student Endpoints
  static const studentDashboard = '/student/dashboard';
  static const studentProfile = '/student/profile';
  static const studentAttendance = '/student/attendance';
  static const studentExams = '/student/exams';
  static const studentExamDocuments = '/student/exams/documents';
  static String studentExamDocumentDetail(String termId, String documentType) =>
      '/student/exams/documents?termId=$termId&documentType=$documentType';
  static const studentAssignments = '/student/assignments';
  static String studentSubmitAssignment(String id) =>
      '/student/assignments/$id/submit';
  static const studentResources = '/student/resources';
  static const studentTimetable = '/student/timetable';
  static const studentProgress = '/student/progress';
  static const studentNotices = '/student/notices';
  static const studentTeachers = '/student/teachers';
  static const studentFees = '/student/fees';

  // Teacher Endpoints
  static const teacherDashboard = '/teacher/dashboard';
  static const teacherProfile = '/teacher/profile';
  static const teacherClasses = '/teacher/classes';
  static String teacherClassLessonPlan(String assignmentId) =>
      '/teacher/classes/$assignmentId/lesson-plan';
  static const teacherAddTopic = '/teacher/classes/topics';
  static const teacherStudents = '/teacher/students';
  static const teacherAttendance = '/teacher/attendance/records';
  static const teacherAttendanceAssignments = '/teacher/attendance/assignments';
  static const teacherAttendanceRecords = '/teacher/attendance/records';
  static const teacherAttendanceCheckIn = '/teacher/attendance/check-in';
  static const teacherAssignments = '/teacher/assignments';
  static String teacherAssignmentDetail(String id) =>
      '/teacher/assignments/$id';
  static String teacherAssignmentSubmissions(String id) =>
      '/teacher/assignments/$id/submissions';
  static String teacherEvaluateSubmission(String id, String submissionId) =>
      '/teacher/assignments/$id/submissions/$submissionId';
  static const teacherExams = '/teacher/exams';
  static String teacherExamMarksEntry(String examId) =>
      '/teacher/exams?examId=$examId';
  static const teacherResources = '/teacher/resources';
  static const teacherTimetable = '/teacher/timetable';
  static const teacherNotices = '/teacher/notices';

  // Notice & Feed Endpoints (Shared Across Roles)
  static const adminNotices = '/school-admin/notices';
  static String adminNoticeDetail(String id) => '/school-admin/notices/$id';
  static String noticeReact(String id) => '/notices/$id/react';
  static String noticeComments(String id) => '/notices/$id/comments';
  static String noticeShare(String id) => '/notices/$id/share';
  static String noticeAttachments(String id) => '/notices/$id/attachments';
  static const fileUpload = '/upload';

  // Resources Endpoints (Shared Across Roles)
  static const resources = '/resources';
  static const resourceCategories = '/resources/categories';
  static String resourceDetail(String id) => '/resources/$id';
  static String resourceInteract(String id) => '/resources/$id/interact';
  static const resourceRecommended = '/resources/recommended';

  // School Admin Endpoints
  static const adminDashboard = '/school-admin/dashboard';
  static const adminStudents = '/school-admin/students';
  static const adminTeachers = '/school-admin/teachers';
  static String adminTeacherDetail(String id) => '/school-admin/teachers/$id';
  static const adminTeacherAttendance = '/school-admin/teachers/attendance';
  static const adminAttendanceFilters = '/school-admin/attendance/filters';
  static const adminTimetable = '/school-admin/timetable';
  static const adminAssignments = '/school-admin/assignments';
  static String adminAssignmentDetail(String id) =>
      '/school-admin/assignments/$id';
  static const adminExams = '/school-admin/exams';
  static String adminExamTermDetails(String termId) =>
      '/school-admin/exams?termId=$termId';
  static String adminExamDocumentPreview(
    String termId,
    String studentId, {
    String documentType = 'ADMIT_CARD',
  }) =>
      '/school-admin/exams?termId=$termId&documentStudentId=$studentId&documentType=$documentType';
  static const adminResources = '/school-admin/resources';
  static const adminResourceOptions = '/school-admin/resources/options';
  static const adminResourceCategories = '/school-admin/resources/categories';
  static const adminAttendance = '/school-admin/attendance';
  static const adminAttendanceDashboard = '/school-admin/attendance/dashboard';
  static const adminAttendanceOverview = '/school-admin/attendance/dashboard';
  static const adminStudentAttendanceReport =
      '/school-admin/students/attendance/report';
  static const adminTeacherAttendanceReport =
      '/school-admin/teachers/attendance/report';
  static const adminFinanceDashboard = '/school-admin/finance/dashboard';
  static const academicSetup = '/school-admin/academic/setup';

  // Gallery Endpoints
  static const studentGallery = '/student/gallery';
  static const teacherGallery = '/teacher/gallery';
  static const adminGallery = '/school-admin/gallery';

  // Leave Management Endpoints
  static const studentLeave = '/student/leave';
  static const teacherLeave = '/teacher/leave';
  static const teacherClassStudentsLeave = '/teacher/leave?view=class_students';
  static const teacherPendingLeaveCount = '/teacher/leave?view=pending_count';
  static const adminLeave = '/school-admin/leave';
  static const leaveCategories = '/leave/categories';

  // Feedback & Complaints Endpoints
  static const feedbacks = '/feedbacks';
  static String feedbackDetail(String id) => '/feedbacks/$id';
  static String feedbackReplies(String id) => '/feedbacks/$id/replies';
  static const feedbackOptions = '/feedbacks/options';

  // In-App Chat & Messaging Endpoints
  static const chatConversations = '/chat/conversations';
  static String chatMessages(String id) => '/chat/conversations/$id/messages';
  static const chatRecipients = '/chat/recipients';
  static const chatUnreadCount = '/chat/unread-count';

  // File Storage Uploads
  static const fileUploadResource = '/files/resources';
  static const fileUploadHomework = '/files/homework';
  static const uploadsBase = '/uploads';

  // Library LMS Endpoints
  static const libraryBooks = '/library/books';
  static const libraryTransactions = '/library/transactions';
  static const libraryIssue = '/library/issue';
  static const libraryReturn = '/library/return';
  static const libraryFines = '/library/fines';
  static const libraryFineCollect = '/library/fines/collect';
  static const libraryRenew = '/library/renew';
  static const libraryReservations = '/library/reservations';
  static const librarySettings = '/library/settings';
  static const libraryMyBooks = '/library/my-books';
  static const libraryMembers = '/library/members';
  static const libraryReminders = '/library/reminders';
  static const librarySuppliers = '/library/suppliers';
  static const libraryAcquisitions = '/library/acquisitions';
  static const libraryAnalyticsOverview = '/library/analytics/overview';
  static const libraryAnalyticsExport = '/library/analytics/export';

  // Meetings & PTM Endpoints
  static const meetings = '/meetings';
  static String meetingDetails(String id) => '/meetings/$id';
  static String meetingRsvp(String id) => '/meetings/$id/rsvp';

  // Notifications Endpoints
  static const notifications = '/notifications';
  static const registerFcmToken = '/platform/notifications/register-token';
  static const platformNotifications = '/platform/notifications';

  // School / Institution Details
  static String schoolDetails(String id) => '$origin/api/schools/$id';
}
