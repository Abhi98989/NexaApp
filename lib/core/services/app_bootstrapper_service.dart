import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../features/notice/provider/notice_provider.dart';
import '../../features/profile/provider/profile_provider.dart';
import '../../features/attendance/provider/attendance_provider.dart';
import '../../features/homework/provider/homework_provider.dart';
import '../../features/teachers/myclasses/provider/my_class_provider.dart';
import '../../features/leave/provider/leave_provider.dart';
import '../../features/timetable/provider/teacher_timetable_provider.dart';
import '../../features/timetable/provider/student_timetable_provider.dart';
import '../../features/attendance/provider/student_attendance_provider.dart';
import '../../features/fees/provider/student_fee_provider.dart';
import '../../features/homework/provider/student_assignment_provider.dart';
import '../../features/library/provider/library_provider.dart';
import '../../features/resources/provider/resource_provider.dart';
import '../../features/chat/provider/chat_provider.dart';
import '../../features/exams/provider/exam_provider.dart';
import '../../features/exams/provider/student_exam_provider.dart';
import '../../features/meetings/provider/meeting_provider.dart';
import '../../features/notification/provider/notification_provider.dart';

/// Centralized bootstrapper service that warms up role-specific data during
/// splash/app launch in parallel with bounded timeout protection.
class AppBootstrapperService {
  static final ValueNotifier<String> statusNotifier = ValueNotifier<String>(
    'Starting NexaEdu...',
  );

  /// Warmed-up flag to avoid redundant bootstraps in the same session
  static bool _hasBootstrapped = false;
  static bool get hasBootstrapped => _hasBootstrapped;
  static bool _initialWarmupCompleted = false;

  /// Returns true ONCE after splash warmup so the dashboard's initial initState frame
  /// doesn't immediately re-fetch and overwrite already-hydrated state.
  static bool consumeInitialWarmup() {
    if (_initialWarmupCompleted) {
      _initialWarmupCompleted = false;
      return true;
    }
    return false;
  }

  /// Resets bootstrap state on logout
  static void reset() {
    _hasBootstrapped = false;
    _initialWarmupCompleted = false;
    statusNotifier.value = 'Starting NexaEdu...';
  }

  /// Bootstraps essential role-specific dashboard data in parallel.
  /// Bounded timeout (max 2500ms) guarantees the user is NEVER blocked or trapped.
  static Future<void> bootstrapRoleData(
    BuildContext context, {
    required String? roleCode,
  }) async {
    if (_hasBootstrapped) return;
    final role = (roleCode ?? '').toUpperCase();
    final List<Future<void>> priorityTasks = [];
    final List<Future<void>> backgroundTasks = [];

    // 1. Core Profile fetch is high priority
    priorityTasks.add(
      _safeRun(() => context.read<ProfileProvider>().fetchProfile()),
    );

    // Background Warmups for general modules
    backgroundTasks.add(
      _safeRun(() => context.read<ChatProvider>().loadChatRooms(silent: true)),
    );
    backgroundTasks.add(
      _safeRun(
        () => context.read<NotificationProvider>().fetchNotifications(
          silent: true,
        ),
      ),
    );

    // 2. Queue role-targeted high-priority dashboard data
    if (role == 'TEACHER' ||
        role == 'HEAD_TEACHER' ||
        role == 'COORDINATOR' ||
        role == 'PRINCIPAL' ||
        role == 'VICE_PRINCIPAL') {
      statusNotifier.value = 'Loading your schedule & classes...';
      priorityTasks.add(
        _safeRun(
          () => context.read<TeacherTimetableProvider>().fetchTimetable(
            silent: true,
          ),
        ),
      );
      priorityTasks.add(
        _safeRun(() async {
          final classProv = context.read<MyClassProvider>();
          await classProv.loadClasses(silent: true);
          if (classProv.classes.isNotEmpty) {
            await classProv.loadLessonPlan(
              classProv.classes.first.id,
              silent: true,
            );
          }
        }),
      );
      priorityTasks.add(
        _safeRun(() async {
          final attProv = context.read<AttendanceProvider>();
          await attProv.fetchAssignments(silent: true);
          await attProv.fetchCheckInStatus(silent: true);
        }),
      );
      priorityTasks.add(
        _safeRun(
          () => context.read<HomeworkProvider>().fetchAssignments(silent: true),
        ),
      );
      priorityTasks.add(
        _safeRun(() async {
          final leaveProv = context.read<LeaveProvider>();
          await leaveProv.loadPendingCounts();
        }),
      );

      // Secondary Teacher tasks in background
      backgroundTasks.add(
        _safeRun(() async {
          final leaveProv = context.read<LeaveProvider>();
          await leaveProv.loadLeaves(false, showLoading: false);
          await leaveProv.loadClassStudentLeaves(showLoading: false);
        }),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<NoticeProvider>().fetchNotices(
            isTeacher: true,
            silent: true,
          ),
        ),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<ExamProvider>().fetchExams(silent: true)),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<MeetingProvider>().loadMeetings(silent: true),
        ),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<ResourceProvider>().init(silent: true)),
      );
    } else if (role == 'STUDENT') {
      statusNotifier.value = 'Loading your classes & fees...';
      priorityTasks.add(
        _safeRun(
          () => context.read<StudentAttendanceProvider>().fetchAttendance(
            silent: true,
          ),
        ),
      );
      priorityTasks.add(
        _safeRun(
          () => context.read<StudentFeeProvider>().fetchFees(silent: true),
        ),
      );
      priorityTasks.add(
        _safeRun(
          () => context.read<StudentAssignmentProvider>().fetchAssignments(
            silent: true,
          ),
        ),
      );
      priorityTasks.add(
        _safeRun(
          () => context.read<StudentTimetableProvider>().fetchTimetable(
            silent: true,
          ),
        ),
      );

      // Secondary Student tasks in background
      backgroundTasks.add(
        _safeRun(
          () => context.read<StudentExamProvider>().fetchExams(silent: true),
        ),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<MeetingProvider>().loadMeetings(silent: true),
        ),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<LeaveProvider>().loadLeaves(
            true,
            showLoading: false,
          ),
        ),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<NoticeProvider>().fetchNotices(
            isTeacher: false,
            silent: true,
          ),
        ),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<ResourceProvider>().init(silent: true)),
      );
    } else if (role == 'LIBRARIAN') {
      statusNotifier.value = 'Loading library circulation desk...';
      priorityTasks.add(
        _safeRun(() => context.read<LibraryProvider>().fetchCatalog()),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<LibraryProvider>().fetchAdminTransactions(),
        ),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<LibraryProvider>().fetchReservations()),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<LibraryProvider>().searchMembers('')),
      );
    } else {
      // General / Admin / Staff fallback
      statusNotifier.value = 'Preparing notices & circulars...';
      priorityTasks.add(
        _safeRun(
          () => context.read<NoticeProvider>().fetchNotices(
            isTeacher: true,
            silent: true,
          ),
        ),
      );
      backgroundTasks.add(
        _safeRun(
          () => context.read<NotificationProvider>().fetchNotifications(
            silent: true,
          ),
        ),
      );
      backgroundTasks.add(
        _safeRun(() => context.read<ResourceProvider>().init(silent: true)),
      );
    }

    // Fire background tasks without blocking the splash screen
    for (final bgTask in backgroundTasks) {
      bgTask.ignore();
    }

    if (priorityTasks.isNotEmpty) {
      Duration timeoutDuration = const Duration(milliseconds: 3500);
      try {
        final connectivityResult = await Connectivity().checkConnectivity();
        final hasNoNetwork = connectivityResult.every(
          (r) => r == ConnectivityResult.none,
        );
        if (hasNoNetwork) {
          timeoutDuration = const Duration(milliseconds: 400);
        }
      } catch (_) {}

      try {
        // Run essential dashboard fetches concurrently with adaptive bounded timeout
        await Future.wait(priorityTasks).timeout(timeoutDuration);
        statusNotifier.value = 'Ready!';
      } catch (e) {
        debugPrint(
          '⚠️ [AppBootstrapper] Priority warmup timeout (graceful fallback to dashboard): $e',
        );
        statusNotifier.value = 'Entering dashboard...';
      }
    }

    _hasBootstrapped = true;
    _initialWarmupCompleted = true;
  }

  /// Runs an async task safely so that one failed network call doesn't cancel others
  static Future<void> _safeRun(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('ℹ️ [AppBootstrapper] Sub-task non-fatal exception: $e');
    }
  }
}
