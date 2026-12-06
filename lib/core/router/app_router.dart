import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../constants/app_permissions.dart';
import '../../shared/enums/user_role.dart';
import '../../features/auth/provider/auth_provider.dart';
import '../../features/auth/presentation/screens/explore_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/homework/presentation/screens/homework_screen.dart';
import '../../features/homework/presentation/screens/student_assignment_screen.dart';
import '../../features/teachers/myclasses/presentation/screens/my_classes_screen.dart';
import '../../features/attendance/presentation/screens/attendance_screen.dart';
import '../../features/attendance/presentation/screens/student_attendance_screen.dart';
import '../../features/homework/presentation/screens/create_homework_screen.dart';
import '../../features/teachers/myclasses/presentation/screens/view_class_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/student_profile_screen.dart';
import '../../features/teachers/studentlist/model/student_model.dart';
import '../../features/profile/model/student_profile_model.dart';
import '../../features/exams/presentation/screens/exam_dashboard_screen.dart';
import '../../features/exams/presentation/screens/student_exam_screen.dart';
import '../../features/teachers/myclasses/presentation/screens/class_chapter_list_screen.dart';
import '../../features/teachers/myclasses/presentation/screens/syllabus_overview_screen.dart';
import '../../features/timetable/presentation/screens/teacher_timetable_screen.dart';
import '../../features/notice/presentation/screens/notice_home_screen.dart';
import '../../features/notification/presentation/screens/notifications_screen.dart';
import '../../features/savedata/presentation/screens/saved_notices_screen.dart';
import '../../features/notice/presentation/screens/notice_details_screen.dart';
import '../../features/notice/presentation/screens/comments_screen.dart';
import '../../features/view_image/presentation/screens/view_image_screen.dart';
import '../../features/resources/presentaion/screens/resources_screen.dart';
import '../../features/timetable/presentation/screens/student_timetable_screen.dart';
import '../../features/academic_progress/presentation/screens/academic_progress_screen.dart';
import '../../features/students/teachers/presentation/screens/student_teachers_screen.dart';
import '../../features/students/teachers/presentation/screens/teacher_profile_screen.dart';
import '../../features/students/teachers/model/teacher_directory_model.dart';
import '../../features/fees/presentation/screens/student_fees_screen.dart';
import '../../features/teachers/studentlist/presentation/screens/student_list_screen.dart';
import '../../features/leave/presentation/screens/leave_history_screen.dart';
import '../../features/leave/presentation/screens/apply_leave_screen.dart';
import '../../features/leave/presentation/screens/manage_leave_screen.dart';
import '../../features/feedback/presentation/screens/feedback_list_screen.dart';
import '../../features/library/presentation/screens/library_screen.dart';
import '../../features/study_planner/presentation/screens/study_planner_screen.dart';
import '../../features/meetings/presentation/screens/meetings_list_screen.dart';

import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/register_school_screen.dart';
import '../../features/admin/teachers/model/admin_teacher_model.dart';
import '../../features/admin/teachers/screens/admin_teachers_screen.dart';
import '../../features/admin/teachers/screens/admin_teacher_profile_screen.dart';
import '../../features/admin/attendance/screens/admin_attendance_screen.dart';
import '../../features/admin/sms/screens/sms_gateway_relay_screen.dart';
import '../../features/notice/model/notice_model.dart';

class AppRouter {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const explore = '/explore';
  static const login = '/login';
  static const signup = '/signup';
  static const registerSchool = '/register-school';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/dashboard';
  static const homework = '/homework';
  static const studentAssignments = '/student-assignments';
  static const myClasses = '/myclasses';
  static const attendance = '/attendance';
  static const studentAttendance = '/student-attendance';
  static const createHomework = '/create-homework';
  static const viewClass = '/view-class';
  static const profile = '/profile';
  static const studentProfile = '/student-profile';
  static const resources = '/resources';
  static const studentProgress = '/student/progress';
  static const studentTeachers = '/student-teachers';
  static const teacherProfile = '/teacher-profile';
  static const studentFees = '/student-fees';
  static const teacherStudents = '/teacher-students';

  static const examModule = '/exam-module';
  static const studentExams = '/student-exams';

  static const classChapters = '/class-chapters';
  static const chapterDetails = '/chapter-details';
  static const syllabusOverview = '/syllabus-overview';
  static const teacherTimetable = '/teacher/timetable';
  static const studentTimetable = '/student/timetable';
  static const noticeFeed = '/notice-feed';
  static const noticeDetails = '/notice-details';
  static const noticeComments = '/notice-comments';
  static const notifications = '/notifications';
  static const savedNotices = '/saved-notices';
  static const viewImage = '/view-image';
  static const leaveHistory = '/leave-history';
  static const applyLeave = '/apply-leave';
  static const manageLeave = '/manage-leave';
  static const feedbackList = '/feedback';
  static const library = '/library';
  static const meetings = '/meetings';
  static const studyPlanner = '/study-planner';
  static const adminTeachers = '/admin/teachers';
  static const adminTeacherProfile = '/admin/teacher-profile';
  static const adminAttendance = '/admin/attendance';
  static const smsGatewayRelay = '/admin/sms-gateway-relay';

  static const Set<String> _publicRoutes = {
    splash,
    onboarding,
    explore,
    login,
    signup,
    registerSchool,
    forgotPassword,
  };

  static final Set<UserRole> _adminOnlyRoles = {
    UserRole.superAdmin,
    UserRole.schoolAdmin,
  };

  static final Set<UserRole> _adminTeacherRoles = {
    UserRole.superAdmin,
    UserRole.schoolAdmin,
    UserRole.teacher,
  };

  static final Set<UserRole> _staffRoles = {
    UserRole.superAdmin,
    UserRole.schoolAdmin,
    UserRole.teacher,
    UserRole.librarian,
    UserRole.accountant,
  };

  static final Set<UserRole> _studentParentRoles = {
    UserRole.student,
    UserRole.parent,
  };

  static final Map<String, Set<UserRole>> _routeRoleGuards = {
    adminTeachers: _adminTeacherRoles,
    adminTeacherProfile: _adminTeacherRoles,
    adminAttendance: _adminTeacherRoles,
    smsGatewayRelay: _adminOnlyRoles,
    manageLeave: _adminTeacherRoles,
    createHomework: _adminTeacherRoles,
    teacherTimetable: _adminTeacherRoles,
    examModule: _staffRoles,
    teacherStudents: _staffRoles,
    myClasses: _staffRoles,
    attendance: _staffRoles,
    viewClass: _staffRoles,
    classChapters: _staffRoles,
    chapterDetails: _staffRoles,
    syllabusOverview: _staffRoles,
    homework: _staffRoles,
    studentFees: _studentParentRoles,
    studentTimetable: _studentParentRoles,
    studentProgress: _studentParentRoles,
    studentAssignments: _studentParentRoles,
    studentAttendance: _studentParentRoles,
    studentExams: _studentParentRoles,
    studentTeachers: _studentParentRoles,
  };

  static const Map<String, String> _routePermissionGuards = {
    adminTeachers: AppPermissions.teachersView,
    adminTeacherProfile: AppPermissions.teachersView,
    adminAttendance: AppPermissions.attendanceView,
    smsGatewayRelay: AppPermissions.smsRelay,
  };

  static bool _isRouteAllowedForRole(String? routeName, UserRole role) {
    final allowedRoles = _routeRoleGuards[routeName];
    if (allowedRoles == null) return true;
    if (allowedRoles.contains(role)) return true;
    // Dynamic custom staff roles from backend DB (e.g. HOSTEL_WARDEN, EXAM_CONTROLLER)
    // automatically satisfy generic staff route guards; fine-grained access is enforced
    // by `_routePermissionGuards` via backend `permissions[]`.
    if (identical(allowedRoles, _staffRoles) && role.isStaffOrAdmin) return true;
    if (identical(allowedRoles, _adminTeacherRoles) &&
        role.isStaffOrAdmin &&
        _routePermissionGuards.containsKey(routeName)) {
      return true;
    }
    if (identical(allowedRoles, _adminOnlyRoles) && role.isAdmin) return true;
    return false;
  }

  static bool _isRouteAllowedForPermissions(
    String? routeName,
    AuthProvider authProvider,
  ) {
    final requiredPerm = _routePermissionGuards[routeName];
    if (requiredPerm == null) return true;
    return authProvider.hasPermission(requiredPerm);
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (!_publicRoutes.contains(settings.name)) {
      final context = appNavigatorKey.currentContext;
      if (context == null) {
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: const RouteSettings(name: login),
        );
      }
      try {
        final authProvider = Provider.of<AuthProvider>(
          context,
          listen: false,
        );
        if (!authProvider.isAuthenticated) {
          return MaterialPageRoute(
            builder: (_) => const LoginScreen(),
            settings: const RouteSettings(name: login),
          );
        }
        if (!_isRouteAllowedForRole(settings.name, authProvider.userRole) ||
            !_isRouteAllowedForPermissions(settings.name, authProvider)) {
          return MaterialPageRoute(
            builder: (_) => const DashboardScreen(),
            settings: const RouteSettings(name: dashboard),
          );
        }
      } catch (e) {
        debugPrint('[AppRouter] Auth guard check failed (failing closed): $e');
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: const RouteSettings(name: login),
        );
      }
    }

    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case explore:
        return MaterialPageRoute(builder: (_) => const ExploreScreen());
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
          settings: settings,
        );
      case registerSchool:
        return MaterialPageRoute(
          builder: (_) => const RegisterSchoolScreen(),
          settings: settings,
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
          settings: settings,
        );
      case homework:
        return MaterialPageRoute(
          builder: (_) => const HomeworkScreen(),
          settings: settings,
        );
      case studentAssignments:
        return MaterialPageRoute(
          builder: (_) => const StudentAssignmentScreen(),
          settings: settings,
        );
      case myClasses:
        return MaterialPageRoute(
          builder: (_) => const MyClassesScreen(),
          settings: settings,
        );
      case attendance:
        return MaterialPageRoute(
          builder: (_) => const AttendanceScreen(),
          settings: settings,
        );
      case studentAttendance:
        return MaterialPageRoute(
          builder: (_) => const StudentAttendanceScreen(),
          settings: settings,
        );
      case createHomework:
        return MaterialPageRoute(
          builder: (_) => const CreateHomeworkScreen(),
          settings: settings,
        );
      case viewClass:
        return MaterialPageRoute(
          builder: (_) => const ViewClassScreen(),
          settings: settings,
        );
      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      case studentProfile:
        StudentProfileModel? studentModel;
        if (settings.arguments is StudentProfileModel) {
          studentModel = settings.arguments as StudentProfileModel;
        } else if (settings.arguments is TeacherStudentModel) {
          final t = settings.arguments as TeacherStudentModel;
          studentModel = StudentProfileModel(
            id: t.id,
            fullName: t.name,
            rollNumber: t.rollNumber,
            className: t.className,
            sectionName: t.sectionName,
            fatherName: t.fatherName,
            fatherContact: t.parentPhone,
            motherName: t.motherName,
            motherContact: t.motherPhone,
            email: t.email,
            permanentAddress: t.permanentAddress,
            currentAddress: t.temporaryAddress,
            dob: t.dateOfBirth,
            bloodGroup: t.bloodGroup,
            gender: t.gender,
            registrationNumber: t.admissionNumber,
            profileImageUrl: t.avatarUrl.isNotEmpty ? t.avatarUrl : null,
            contactNo: t.phone.isNotEmpty ? t.phone : t.parentPhone,
            status: t.userStatus,
            isActive: t.enrollmentStatus.toUpperCase() == 'ACTIVE',
          );
        }
        return MaterialPageRoute(
          builder: (_) => StudentProfileScreen(
            student: studentModel,
            isOwnProfile: studentModel == null,
          ),
          settings: settings,
        );
      case examModule:
        return MaterialPageRoute(
          builder: (_) => const ExamDashboardScreen(),
          settings: settings,
        );
      case studentExams:
        final examArgs = settings.arguments is Map
            ? settings.arguments as Map
            : null;
        final initialTab =
            examArgs?['initialTabIndex'] as int? ??
            examArgs?['initialTab'] as int? ??
            (examArgs?['tab'] == 'admit_card' || examArgs?['tab'] == 'admit'
                ? 1
                : 0);
        return MaterialPageRoute(
          builder: (_) => StudentExamScreen(initialTabIndex: initialTab),
          settings: settings,
        );
      case classChapters:
        return MaterialPageRoute(
          builder: (_) => const ClassChapterListScreen(),
          settings: settings,
        );
      case chapterDetails:
        return MaterialPageRoute(
          builder: (_) => const ClassChapterListScreen(),
          settings: settings,
        );
      case syllabusOverview:
        return MaterialPageRoute(
          builder: (_) => const SyllabusOverviewScreen(),
          settings: settings,
        );
      case teacherTimetable:
        return MaterialPageRoute(
          builder: (_) => const TeacherTimetableScreen(),
          settings: settings,
        );
      case studentTimetable:
        return MaterialPageRoute(
          builder: (_) => const StudentTimetableScreen(),
          settings: settings,
        );
      case studentProgress:
        return MaterialPageRoute(
          builder: (_) => const AcademicProgressScreen(),
          settings: settings,
        );
      case studentTeachers:
        return MaterialPageRoute(
          builder: (_) => const StudentTeachersScreen(),
          settings: settings,
        );
      case teacherProfile:
        if (settings.arguments is TeacherDirectoryItem) {
          final teacher = settings.arguments as TeacherDirectoryItem;
          return MaterialPageRoute(
            builder: (_) => TeacherProfileScreen(teacher: teacher),
            settings: settings,
          );
        }
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case studentFees:
        return MaterialPageRoute(
          builder: (_) => const StudentFeesScreen(),
          settings: settings,
        );
      case teacherStudents:
        return MaterialPageRoute(
          builder: (_) => const StudentListScreen(),
          settings: settings,
        );
      case resources:
        return MaterialPageRoute(
          builder: (_) => const ResourcesScreen(),
          settings: settings,
        );
      case studyPlanner:
        int initialTab = 0;
        String? subject;
        if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          initialTab = args['initialTab'] as int? ?? 0;
          subject = args['subject'] as String?;
        } else if (settings.arguments is int) {
          initialTab = settings.arguments as int;
        }
        return MaterialPageRoute(
          builder: (_) => StudyPlannerScreen(
            initialTabIndex: initialTab,
            initialSubject: subject,
          ),
          settings: settings,
        );
      case noticeFeed:
        return MaterialPageRoute(
          builder: (_) => const NoticeHomeScreen(),
          settings: settings,
        );
      case notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );
      case savedNotices:
        return MaterialPageRoute(
          builder: (_) => const SavedNoticesScreen(),
          settings: settings,
        );
      case viewImage:
        return MaterialPageRoute(
          builder: (_) => const ViewImageScreen(),
          settings: settings,
        );
      case noticeDetails:
        final args = settings.arguments;
        final nId = args is String
            ? args
            : (args is NoticeModel ? args.id : '');
        return MaterialPageRoute(
          builder: (_) => NoticeDetailsScreen(noticeId: nId),
          settings: settings,
        );
      case noticeComments:
        final nId = settings.arguments is String
            ? settings.arguments as String
            : '';
        return MaterialPageRoute(
          builder: (_) => CommentsScreen(noticeId: nId),
          settings: settings,
        );
      case leaveHistory:
        return MaterialPageRoute(
          builder: (_) => const LeaveHistoryScreen(),
          settings: settings,
        );
      case applyLeave:
        return MaterialPageRoute(
          builder: (_) => const ApplyLeaveScreen(),
          settings: settings,
        );
      case manageLeave:
        return MaterialPageRoute(
          builder: (_) => const ManageLeaveScreen(),
          settings: settings,
        );
      case feedbackList:
        final bool isTeacher;
        if (settings.arguments is bool) {
          isTeacher = settings.arguments as bool;
        } else if (settings.arguments is Map &&
            (settings.arguments as Map)['isTeacher'] != null) {
          isTeacher = (settings.arguments as Map)['isTeacher'] == true;
        } else {
          isTeacher = false;
        }
        return MaterialPageRoute(
          builder: (_) => FeedbackListScreen(isTeacher: isTeacher),
          settings: settings,
        );
      case library:
        return MaterialPageRoute(
          builder: (_) => const LibraryScreen(),
          settings: settings,
        );
      case meetings:
        final args = settings.arguments is Map ? settings.arguments as Map : {};
        return MaterialPageRoute(
          builder: (_) => MeetingsListScreen(
            userId: args['userId']?.toString() ?? '',
            canSchedule: args['canSchedule'] == true,
          ),
          settings: settings,
        );
      case adminTeachers:
        return MaterialPageRoute(
          builder: (_) => const AdminTeachersScreen(),
          settings: settings,
        );
      case adminTeacherProfile:
        final arg = settings.arguments;
        if (arg is AdminTeacherSummary) {
          return MaterialPageRoute(
            builder: (_) => AdminTeacherProfileScreen(
              teacherId: arg.userId,
              initialSummary: arg,
            ),
            settings: settings,
          );
        }
        if (arg is String && arg.isNotEmpty) {
          return MaterialPageRoute(
            builder: (_) => AdminTeacherProfileScreen(teacherId: arg),
            settings: settings,
          );
        }
        return MaterialPageRoute(builder: (_) => const AdminTeachersScreen());
      case adminAttendance:
        final initialTab = settings.arguments is int
            ? settings.arguments as int
            : 0;
        return MaterialPageRoute(
          builder: (_) => AdminAttendanceScreen(initialTab: initialTab),
          settings: settings,
        );
      case smsGatewayRelay:
        return MaterialPageRoute(
          builder: (_) => const SmsGatewayRelayScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
