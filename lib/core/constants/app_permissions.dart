/// Canonical permission codes matching backend `src/lib/permissions/rbac.ts`.
class AppPermissions {
  static const teachersView = 'teachers.view';
  static const teachersManage = 'teachers.manage';
  static const studentsView = 'students.view';
  static const studentsManage = 'students.manage';
  static const attendanceView = 'attendance.view';
  static const attendanceManage = 'attendance.manage';
  static const leaveReviewAll = 'leave.review_all';
  static const leaveReviewClass = 'leave.review_class';
  static const examsManage = 'exams.manage';
  static const noticesManage = 'notices.manage';
  static const libraryManage = 'library.manage';
  static const financeView = 'finance.view';
  static const financeManage = 'finance.manage';
  static const smsRelay = 'sms.relay';
  static const settingsManage = 'settings.manage';

  static const Set<String> all = {
    teachersView,
    teachersManage,
    studentsView,
    studentsManage,
    attendanceView,
    attendanceManage,
    leaveReviewAll,
    leaveReviewClass,
    examsManage,
    noticesManage,
    libraryManage,
    financeView,
    financeManage,
    smsRelay,
    settingsManage,
  };

  /// Fallback role defaults used when a cached session predates server-supplied
  /// `permissions[]`. Always mirrors backend `ROLE_DEFAULT_PERMISSIONS`.
  static Set<String> defaultsForRole(String? roleCode) {
    final normalized = (roleCode ?? '').toUpperCase().trim();
    switch (normalized) {
      case 'SUPER_ADMIN':
      case 'PLATFORM_USER':
      case 'SCHOOL_ADMIN':
      case 'ADMIN':
        return all;
      case 'PRINCIPAL':
        return const {
          teachersView,
          teachersManage,
          studentsView,
          studentsManage,
          attendanceView,
          attendanceManage,
          leaveReviewAll,
          examsManage,
          noticesManage,
          libraryManage,
          financeView,
          smsRelay,
        };
      case 'VICE_PRINCIPAL':
        return const {
          teachersView,
          studentsView,
          studentsManage,
          attendanceView,
          attendanceManage,
          leaveReviewAll,
          examsManage,
          noticesManage,
          libraryManage,
        };
      case 'COORDINATOR':
      case 'HEAD_TEACHER':
        return const {
          teachersView,
          studentsView,
          attendanceView,
          leaveReviewClass,
          examsManage,
          noticesManage,
        };
      case 'TEACHER':
        return const {studentsView, attendanceView, leaveReviewClass};
      case 'ACCOUNTANT':
        return const {studentsView, financeView, financeManage};
      case 'LIBRARIAN':
        return const {studentsView, libraryManage};
      case 'RECEPTIONIST':
      case 'STAFF':
        return const {studentsView, attendanceView};
      default:
        return const {};
    }
  }
}
