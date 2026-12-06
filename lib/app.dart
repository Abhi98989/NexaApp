import 'package:material_ui/material_ui.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'features/exams/provider/exam_provider.dart';
import 'features/exams/provider/student_exam_provider.dart';
import 'features/notice/provider/notice_provider.dart';
import 'features/notification/provider/notification_provider.dart';
import 'features/gallery/provider/gallery_provider.dart';
import 'features/leave/provider/leave_provider.dart';
import 'features/academics/provider/academics_provider.dart';
import 'features/chat/provider/chat_provider.dart';
import 'features/payroll/provider/payroll_provider.dart';
import 'features/meetings/provider/meeting_provider.dart';
import 'features/feedback/provider/feedback_provider.dart';
import 'features/auth/provider/auth_provider.dart';
import 'features/profile/provider/profile_provider.dart';
import 'features/attendance/provider/attendance_provider.dart';
import 'features/attendance/provider/student_attendance_provider.dart';
import 'features/homework/provider/homework_provider.dart';
import 'features/homework/provider/student_assignment_provider.dart';
import 'features/fees/provider/student_fee_provider.dart';
import 'features/students/teachers/provider/student_teacher_provider.dart';
import 'features/teachers/studentlist/provider/student_provider.dart';
import 'features/timetable/provider/teacher_timetable_provider.dart';
import 'features/timetable/provider/student_timetable_provider.dart';
import 'features/teachers/myclasses/provider/my_class_provider.dart';
import 'features/library/provider/library_provider.dart';
import 'features/resources/provider/resource_provider.dart';
import 'features/academic_progress/provider/student_progress_provider.dart';
import 'features/study_planner/provider/study_planner_provider.dart';
import 'features/admin/sms/provider/sms_gateway_relay_provider.dart';
import 'features/admin/teachers/provider/admin_teacher_provider.dart';
import 'features/admin/attendance/provider/admin_attendance_provider.dart';
import 'core/services/network_connectivity_service.dart';
import 'core/services/session_cleanup_service.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class NexaEduApp extends StatelessWidget {
  const NexaEduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SessionCleanupService.sessionEpoch,
      builder: (context, epoch, _) {
        return MultiProvider(
          key: ValueKey<String>('session_$epoch'),
          providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ExamProvider()),
        ChangeNotifierProvider(create: (_) => StudentExamProvider()),
        ChangeNotifierProvider(create: (_) => NoticeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => AcademicsProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => PayrollProvider()),
        ChangeNotifierProvider(create: (_) => MeetingProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => StudentAttendanceProvider()),
        ChangeNotifierProvider(create: (_) => HomeworkProvider()),
        ChangeNotifierProvider(create: (_) => StudentAssignmentProvider()),
        ChangeNotifierProvider(create: (_) => StudentTeacherProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => StudentFeeProvider()),
        ChangeNotifierProvider(create: (_) => TeacherTimetableProvider()),
        ChangeNotifierProvider(create: (_) => StudentTimetableProvider()),
        ChangeNotifierProvider(create: (_) => MyClassProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => ResourceProvider()),
        ChangeNotifierProvider(create: (_) => StudentProgressProvider()),
        ChangeNotifierProvider(create: (_) => StudyPlannerProvider()),
        ChangeNotifierProvider(create: (_) => NetworkConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => SmsGatewayRelayProvider()),
        ChangeNotifierProvider(create: (_) => AdminTeacherProvider()),
        ChangeNotifierProvider(create: (_) => AdminAttendanceProvider()),
      ],
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.splash,
      ),
        );
      },
    );
  }
}

typedef SikshyaNexaApp = NexaEduApp;
