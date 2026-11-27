import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/study_planner_models.dart';

class StudyPlannerService {
  static const String _tasksKeyPrefix = 'study_planner_tasks_';
  static const String _notesKeyPrefix = 'study_planner_notes_';
  static const String _sessionsKeyPrefix = 'study_planner_sessions_';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  String _getTasksKey(String userId) => '$_tasksKeyPrefix$userId';
  String _getNotesKey(String userId) => '$_notesKeyPrefix$userId';
  String _getSessionsKey(String userId) => '$_sessionsKeyPrefix$userId';

  // -------------------------------------------------------------
  // TASKS CRUD
  // -------------------------------------------------------------
  Future<List<StudyTaskModel>> loadTasks(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getTasksKey(userId));
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .map(
              (item) => StudyTaskModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error loading study tasks: $e');
      return [];
    }
  }

  Future<void> saveTasks(String userId, List<StudyTaskModel> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(tasks.map((t) => t.toJson()).toList());
      await prefs.setString(_getTasksKey(userId), encoded);
    } catch (e) {
      debugPrint('Error saving study tasks: $e');
    }
  }

  // -------------------------------------------------------------
  // NOTES CRUD
  // -------------------------------------------------------------
  Future<List<StudyNoteModel>> loadNotes(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getNotesKey(userId));
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .map(
              (item) => StudyNoteModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error loading study notes: $e');
      return [];
    }
  }

  Future<void> saveNotes(String userId, List<StudyNoteModel> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(notes.map((n) => n.toJson()).toList());
      await prefs.setString(_getNotesKey(userId), encoded);
    } catch (e) {
      debugPrint('Error saving study notes: $e');
    }
  }

  // -------------------------------------------------------------
  // FOCUS SESSIONS CRUD
  // -------------------------------------------------------------
  Future<List<FocusSessionModel>> loadSessions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getSessionsKey(userId));
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .map(
              (item) => FocusSessionModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error loading focus sessions: $e');
      return [];
    }
  }

  Future<void> saveSessions(
    String userId,
    List<FocusSessionModel> sessions,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(sessions.map((s) => s.toJson()).toList());
      await prefs.setString(_getSessionsKey(userId), encoded);
    } catch (e) {
      debugPrint('Error saving focus sessions: $e');
    }
  }

  // -------------------------------------------------------------
  // ALARM / NOTIFICATIONS
  // -------------------------------------------------------------
  bool _isInit = false;

  Future<void> _ensureInitialized() async {
    if (_isInit) return;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _notifications.initialize(
        settings: const InitializationSettings(
          android: androidInit,
          iOS: iosInit,
        ),
      );
      _isInit = true;
    } catch (e) {
      debugPrint('Error initializing local notifications for StudyPlanner: $e');
    }
  }

  Future<void> triggerFocusCompleteAlarm({
    required int durationMinutes,
    String? subject,
  }) async {
    try {
      await _ensureInitialized();

      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            'focus_timer_channel',
            'Study Focus Timer & Alarms',
            description: 'Alarms for study sessions and task deadlines',
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
      }

      const androidDetails = AndroidNotificationDetails(
        'focus_timer_channel',
        'Study Focus Timer & Alarms',
        channelDescription: 'Alarms for study sessions and task deadlines',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      final subjectText = subject != null && subject.isNotEmpty
          ? ' on $subject'
          : '';

      await _notifications.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '⏰ Focus Session Complete!',
        body:
            'Great job! You completed $durationMinutes minutes of focused study$subjectText.',
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint('Error triggering focus alarm notification: $e');
    }
  }
}
