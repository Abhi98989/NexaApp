import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../app.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/provider/chat_provider.dart';
import '../../features/notification/provider/notification_provider.dart';
import '../../features/auth/provider/auth_provider.dart';
import '../../shared/enums/user_role.dart';
import '../constants/api_endpoints.dart';
import '../constants/app_colors.dart';
import '../network/t_http_helper.dart';
import '../router/app_router.dart';
import '../storage/secure_storage_service.dart';
import 'fcm_topic_manager.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    debugPrint(
      "🌙 [FCM Background Handler] Received message: ${message.messageId}",
    );
  } catch (e) {
    debugPrint("Error in background handler: $e");
  }
}

class FCMService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static Future<bool>? _firebaseInitFuture;
  static StreamSubscription<RemoteMessage>? _onMessageSub;

  /// Guarantees Firebase `[DEFAULT]` app is initialized before any FCM call.
  static Future<bool> ensureFirebaseReady() async {
    if (Firebase.apps.isNotEmpty) return true;
    _firebaseInitFuture ??= Firebase.initializeApp()
        .then((_) => true)
        .catchError((e) {
          debugPrint("❌ [FCMService] Firebase.initializeApp failed: $e");
          _firebaseInitFuture = null;
          return Firebase.apps.isNotEmpty;
        });
    return _firebaseInitFuture!;
  }

  static StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  static StreamSubscription<String>? _onTokenRefreshSub;
  static OverlayEntry? _activeBannerEntry;
  static Timer? _bannerTimer;
  static String? activeChatConversationId;

  static String _redactToken(String token) =>
      token.length > 8 ? '${token.substring(0, 8)}...' : '***';

  static const AndroidNotificationChannel
  _defaultChannel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description:
        'This channel is used for important school notifications and chat messages.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _urgentChannel =
      AndroidNotificationChannel(
        'urgent_notices_channel',
        'Urgent Notices & Alerts',
        description: 'Critical announcements and emergency notices.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

  static const AndroidNotificationChannel _assignmentsChannel =
      AndroidNotificationChannel(
        'assignments_channel',
        'Homework & Assignments',
        description: 'Class assignments, homework, and submission updates.',
        importance: Importance.high,
        playSound: true,
      );

  static const AndroidNotificationChannel _meetingsChannel =
      AndroidNotificationChannel(
        'meetings_channel',
        'Scheduled Meetings & Online Classes',
        description: 'Live classes, parent-teacher meetings, and schedules.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

  /// Initializes Firebase Core, Local Notifications, Foreground listeners & Deep Link Navigation
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final ready = await ensureFirebaseReady();
      if (!ready) {
        _initialized = false;
        return;
      }
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      final messaging = FirebaseMessaging.instance;

      // Enable foreground notification presentation options (iOS / macOS)
      await messaging
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          )
          .timeout(const Duration(seconds: 3))
          .catchError((_) {});

      // Configure Local Notifications & Android Channels BEFORE requesting runtime
      // permissions so a pending Android 13+ permission dialog NEVER blocks
      // onMessage listeners or FCM token registration.
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint(
            "👆 [FCMService] Notification clicked with payload: ${response.payload}",
          );
          if (response.payload != null && response.payload!.isNotEmpty) {
            try {
              final Map<String, dynamic> data = jsonDecode(response.payload!);
              handleNotificationNavigation(data);
            } catch (_) {
              handleNotificationNavigation({'screen': response.payload});
            }
          }
        },
      );

      // Register Android Notification Channels
      if (Platform.isAndroid) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(_defaultChannel);
          await androidPlugin.createNotificationChannel(_urgentChannel);
          await androidPlugin.createNotificationChannel(_assignmentsChannel);
          await androidPlugin.createNotificationChannel(_meetingsChannel);
        }
      }

      // Request notification permissions non-blockingly AFTER first frame so the
      // Activity is attached and it can never hang FCM listener registration.
      Future.delayed(const Duration(milliseconds: 600), () async {
        try {
          final settings = await messaging
              .requestPermission(
                alert: true,
                badge: true,
                sound: true,
                provisional: false,
              )
              .timeout(const Duration(seconds: 8));
          debugPrint(
            "🔔 [FCMService] Notification permission status: ${settings.authorizationStatus}",
          );
          if (Platform.isAndroid) {
            final androidPlugin = _localNotifications
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >();
            await androidPlugin?.requestNotificationsPermission();
          }
        } catch (e) {
          debugPrint("⚠️ [FCMService] Permission request non-fatal: $e");
        }
      });

      // 1. Foreground message handler (shows instant heads-up banner with sound, poster & updates state)
      await _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen((
        RemoteMessage message,
      ) async {
        final title =
            message.notification?.title ??
            message.data['title'] ??
            'New Notification';
        final body =
            message.notification?.body ??
            message.data['body'] ??
            message.data['message'] ??
            '';
        final messageId = message.messageId;
        final contentHash = '${title}_$body';
        final notifType = (message.data['type']?.toString() ?? 'GENERAL')
            .toUpperCase();

        debugPrint(
          "⚡ [FCMService] Foreground message arrived: $title - $body (type: $notifType)",
        );

        // Check for poster / banner image in notification payload
        final posterUrl =
            message.notification?.android?.imageUrl ??
            message.data['image_url']?.toString() ??
            message.data['poster']?.toString();
        final actorAvatar =
            message.data['actor_avatar_url']?.toString() ??
            message.data['institution_logo']?.toString() ??
            message.data['sender_avatar']?.toString() ??
            message.data['avatar_url']?.toString();
        final actorName =
            message.data['actor_name']?.toString() ??
            message.data['institution_name']?.toString();

        // Suppress self-notifications (e.g. sender receiving own chat or attendance action)
        final navContext = appNavigatorKey.currentContext;
        final senderUserId =
            message.data['sender_user_id']?.toString() ??
            message.data['senderUserId']?.toString();
        if (senderUserId != null &&
            senderUserId.isNotEmpty &&
            navContext != null &&
            navContext.mounted) {
          try {
            final currentUid = Provider.of<AuthProvider>(
              navContext,
              listen: false,
            ).currentUserId;
            if (currentUid != null && currentUid == senderUserId) {
              debugPrint(
                "🔇 [FCMService] Suppressed self-notification from $senderUserId",
              );
              return;
            }
          } catch (_) {}
        }

        // Suppress duplicate push arrivals (e.g. sent to both topic and user id)
        if (FCMTopicManager.isDuplicateNotification(messageId, contentHash)) {
          debugPrint(
            "🔇 [FCMService] Suppressed duplicate push arrival: $contentHash",
          );
          return;
        }

        // Real-time chat sync + suppress noisy popup if user is already viewing this exact chat
        final isChatNotif =
            notifType == 'CHAT_MESSAGE' ||
            notifType == 'CHAT' ||
            (message.data['screen']?.toString().toLowerCase() == '/chat');
        final incomingConvId =
            message.data['conversationId']?.toString() ??
            message.data['conversation_id']?.toString() ??
            message.data['related_entity_id']?.toString();
        if (isChatNotif && navContext != null && navContext.mounted) {
          try {
            final chatProv = Provider.of<ChatProvider>(
              navContext,
              listen: false,
            );
            chatProv.loadChatRooms(silent: true);
            if (incomingConvId != null &&
                incomingConvId.isNotEmpty &&
                activeChatConversationId == incomingConvId) {
              chatProv.loadMessages(incomingConvId, silent: true);
              return;
            }
          } catch (_) {}
        }

        // Sync with in-app NotificationProvider immediately
        if (navContext != null && navContext.mounted) {
          try {
            Provider.of<NotificationProvider>(
              navContext,
              listen: false,
            ).addPushNotification(
              title: title,
              message: body,
              type: notifType,
              relatedEntityType:
                  message.data['related_entity_type']?.toString() ?? notifType,
              relatedEntityId:
                  message.data['meetingId']?.toString() ??
                  message.data['related_entity_id']?.toString(),
              imageUrl: posterUrl,
              actorAvatarUrl: actorAvatar,
              actorName: actorName,
            );
          } catch (e) {
            debugPrint("Could not update NotificationProvider on push: $e");
          }
        }

        // Select channel by type
        AndroidNotificationChannel selectedChannel = _defaultChannel;
        if (notifType.contains('NOTICE') ||
            notifType.contains('URGENT') ||
            notifType.contains('ALERT')) {
          selectedChannel = _urgentChannel;
        } else if (notifType.contains('ASSIGNMENT') ||
            notifType.contains('HOMEWORK')) {
          selectedChannel = _assignmentsChannel;
        } else if (notifType.contains('MEETING') ||
            notifType.contains('CLASS') ||
            notifType.contains('LIVE')) {
          selectedChannel = _meetingsChannel;
        }

        ByteArrayAndroidBitmap? bigPictureBitmap;
        if (posterUrl != null && posterUrl.isNotEmpty) {
          try {
            final response = await http
                .get(Uri.parse(posterUrl))
                .timeout(const Duration(seconds: 4));
            if (response.statusCode == 200) {
              bigPictureBitmap = ByteArrayAndroidBitmap(response.bodyBytes);
            }
          } catch (_) {}
        }

        final styleInformation = bigPictureBitmap != null
            ? BigPictureStyleInformation(
                bigPictureBitmap,
                contentTitle: title,
                summaryText: body,
                hideExpandedLargeIcon: true,
              )
            : null;

        if (title.isNotEmpty || body.isNotEmpty) {
          final collapseTag =
              message.data['collapse_tag']?.toString() ??
              'nexa_${contentHash.hashCode & 0x7fffffff}';
          final deterministicId = collapseTag.hashCode & 0x7fffffff;

          // Show smooth in-app foreground banner
          _showForegroundBanner(title: title, body: body, data: message.data);

          _localNotifications.show(
            id: deterministicId,
            title: title,
            body: body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                selectedChannel.id,
                selectedChannel.name,
                channelDescription: selectedChannel.description,
                importance: selectedChannel.importance,
                priority: Priority.high,
                tag: collapseTag,
                icon: '@mipmap/ic_launcher',
                playSound: selectedChannel.playSound,
                enableVibration: selectedChannel.enableVibration,
                styleInformation: styleInformation,
                largeIcon: bigPictureBitmap,
              ),
              iOS: const DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }
      });

      // 2. Background tap-to-open handler
      await _onMessageOpenedSub?.cancel();
      _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((
        RemoteMessage message,
      ) {
        debugPrint(
          "[FCMService] Notification opened from background: ${message.data}",
        );
        handleNotificationNavigation(message.data);
      });

      // 3. Terminated state tap-to-open handler (bounded with 1500ms timeout)
      final initialMessage = await messaging
          .getInitialMessage()
          .timeout(const Duration(milliseconds: 1500), onTimeout: () => null)
          .catchError((_) => null);
      if (initialMessage != null) {
        debugPrint(
          "[FCMService] App launched from terminated state via notification: ${initialMessage.data}",
        );
        Future.delayed(const Duration(milliseconds: 800), () {
          handleNotificationNavigation(initialMessage.data);
        });
      }

      // Fetch FCM Token and register with backend in background (never blocks)
      messaging
          .getToken()
          .timeout(const Duration(seconds: 10), onTimeout: () => null)
          .then((token) {
            if (token != null && token.isNotEmpty) {
              if (kDebugMode) {
                debugPrint("[FCMService] FCM Token: ${_redactToken(token)}");
              }
              registerTokenWithBackend(token);
            }
          })
          .catchError((_) {});

      // Listen for token refresh events
      await _onTokenRefreshSub?.cancel();
      _onTokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
        if (kDebugMode) {
          debugPrint(
            "[FCMService] FCM Token refreshed: ${_redactToken(newToken)}",
          );
        }
        registerTokenWithBackend(newToken);
      });

      // Auto-subscribe to single baseline broadcast topic
      Future.microtask(() async {
        await subscribeToTopic('all');
      });
    } catch (e) {
      _initialized = false;
      debugPrint("[FCMService] Error initializing FCMService: $e");
    }
  }

  /// Handles deep link navigation when clicking a push notification or in-app notification row
  static void handleNotificationNavigation(
    Map<String, dynamic> data, {
    bool fromNotificationsScreen = false,
  }) {
    final nav = appNavigatorKey.currentState;
    final navContext = appNavigatorKey.currentContext;

    // Refresh notifications list & badge count
    if (navContext != null && !fromNotificationsScreen) {
      try {
        Provider.of<NotificationProvider>(
          navContext,
          listen: false,
        ).fetchNotifications(silent: true);
      } catch (_) {}
    }

    if (nav == null) {
      debugPrint("[FCMService] NavigatorState not ready yet for deep link");
      return;
    }

    final screen = (data['screen']?.toString() ?? data['url']?.toString() ?? '')
        .toLowerCase();
    final type =
        (data['type']?.toString() ??
                data['notification_type']?.toString() ??
                '')
            .toUpperCase();
    final relType =
        (data['related_entity_type']?.toString() ??
                data['relatedEntityType']?.toString() ??
                '')
            .toUpperCase();
    final title = (data['title']?.toString() ?? '').toLowerCase();
    final conversationId =
        data['conversationId']?.toString() ??
        data['conversation_id']?.toString() ??
        data['related_entity_id']?.toString();
    final senderName =
        data['senderName']?.toString() ??
        data['sender_name']?.toString() ??
        data['actor_name']?.toString() ??
        'Chat';
    final senderAvatar =
        data['senderAvatar']?.toString() ??
        data['sender_avatar']?.toString() ??
        data['actor_avatar_url']?.toString();

    UserRole userRole = UserRole.student;
    bool isAdmin = false;
    bool isStaff = false;
    bool isTeacher = false;
    bool isStudentOrParent = true;
    String currentUserId = '';
    if (navContext != null) {
      try {
        final auth = Provider.of<AuthProvider>(navContext, listen: false);
        if (!auth.isAuthenticated) {
          nav.pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
          return;
        }
        userRole = auth.userRole;
        isAdmin =
            userRole == UserRole.schoolAdmin || userRole == UserRole.superAdmin;
        isTeacher = userRole == UserRole.teacher;
        isStaff =
            isAdmin ||
            isTeacher ||
            userRole == UserRole.librarian ||
            userRole == UserRole.accountant;
        isStudentOrParent =
            userRole == UserRole.student || userRole == UserRole.parent;
        currentUserId = auth.currentUser?.id ?? '';
      } catch (e) {
        debugPrint('[FCMService] Auth lookup failed: $e');
        return;
      }
    }

    debugPrint(
      "[FCMService] Navigating for type: $type, screen: $screen, relType: $relType",
    );

    // 1. Feedback & Remarks
    if (screen.contains('feedback') ||
        type.contains('FEEDBACK') ||
        relType == 'FEEDBACK' ||
        title.contains('teacher remark') ||
        title.contains('feedback')) {
      nav.pushNamed(AppRouter.feedbackList, arguments: isStaff);
      return;
    }

    // 2. Chat & Direct Messages
    if (screen == '/chat' ||
        type == 'CHAT_MESSAGE' ||
        type == 'CHAT' ||
        relType == 'CHAT' ||
        relType == 'CHAT_MESSAGE') {
      if (conversationId != null && conversationId.isNotEmpty) {
        nav.push(
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              roomId: conversationId,
              roomTitle: senderName,
              partnerAvatar: senderAvatar,
              currentUserId: currentUserId,
            ),
          ),
        );
      } else {
        nav.push(
          MaterialPageRoute(
            builder: (_) => ChatListScreen(currentUserId: currentUserId),
          ),
        );
      }
      return;
    }

    // 3. Exams & Routines & Admit Cards & Results
    if (screen.contains('exam') ||
        type.contains('EXAM') ||
        relType.contains('EXAM') ||
        title.contains('exam') ||
        title.contains('admit card') ||
        title.contains('routine') ||
        title.contains('result')) {
      final initialTab =
          (type.contains('EXAM_DOCUMENT') ||
              data['documentType'] == 'ADMIT_CARD' ||
              data['tab'] == 'admit_card' ||
              title.contains('admit'))
          ? 1
          : (type.contains('EXAM_RESULT') || title.contains('result') ? 2 : 0);
      nav.pushNamed(
        isStaff ? AppRouter.examModule : AppRouter.studentExams,
        arguments: {'initialTabIndex': initialTab},
      );
      return;
    }

    // 4. Meetings & Live Classes
    if (screen.contains('meeting') ||
        type.contains('MEETING') ||
        type.contains('LIVE') ||
        relType.contains('MEETING') ||
        title.contains('meeting')) {
      nav.pushNamed(
        AppRouter.meetings,
        arguments: {'userId': currentUserId, 'canSchedule': isStaff},
      );
      return;
    }

    // 5. Assignments & Homework
    if (screen.contains('assignment') ||
        screen.contains('homework') ||
        type.contains('ASSIGNMENT') ||
        type.contains('HOMEWORK') ||
        relType.contains('ASSIGNMENT') ||
        relType.contains('HOMEWORK') ||
        title.contains('assignment') ||
        title.contains('homework')) {
      nav.pushNamed(
        isStaff ? AppRouter.homework : AppRouter.studentAssignments,
      );
      return;
    }

    // 6. Attendance
    if (screen.contains('attendance') ||
        type.contains('ATTENDANCE') ||
        relType.contains('ATTENDANCE') ||
        title.contains('attendance')) {
      final targetRoute = isAdmin
          ? AppRouter.adminAttendance
          : (isStaff ? AppRouter.attendance : AppRouter.studentAttendance);
      nav.pushNamed(targetRoute);
      return;
    }

    // 7. Leave Applications & Approvals
    if (screen.contains('leave') ||
        type.contains('LEAVE') ||
        relType.contains('LEAVE') ||
        title.contains('leave')) {
      final openManage = isAdmin || (isTeacher && type.contains('REQUEST'));
      nav.pushNamed(
        openManage ? AppRouter.manageLeave : AppRouter.leaveHistory,
      );
      return;
    }

    // 8. Fees & Invoices
    if (screen.contains('fee') ||
        type.contains('FEE') ||
        type.contains('FINANCE') ||
        type.contains('INVOICE') ||
        type.contains('PAYMENT') ||
        relType.contains('FEE') ||
        title.contains('fee')) {
      if (isStudentOrParent) {
        nav.pushNamed(AppRouter.studentFees);
      } else if (!fromNotificationsScreen) {
        nav.pushNamed(AppRouter.notifications);
      }
      return;
    }

    // 9. Library & Books
    if (screen.contains('library') ||
        type.contains('LIBRARY') ||
        type.contains('BOOK') ||
        relType.contains('LIBRARY') ||
        title.contains('book') ||
        title.contains('library')) {
      nav.pushNamed(AppRouter.library);
      return;
    }

    // 10. Timetable & Proxy Substitutions
    if (screen.contains('timetable') ||
        type.contains('TIMETABLE') ||
        type.contains('SUBSTITUTION') ||
        relType.contains('TIMETABLE') ||
        title.contains('proxy duty') ||
        title.contains('timetable')) {
      nav.pushNamed(
        isStaff ? AppRouter.teacherTimetable : AppRouter.studentTimetable,
      );
      return;
    }

    // 10. Gallery & School Albums
    if (screen.contains('gallery') ||
        type.contains('GALLERY') ||
        relType.contains('GALLERY') ||
        title.contains('gallery') ||
        title.contains('album')) {
      nav.pushNamed(AppRouter.viewImage);
      return;
    }

    // 11. Learning Resources & Study Materials
    if (screen.contains('resource') ||
        type.contains('RESOURCE') ||
        relType.contains('RESOURCE') ||
        title.contains('study material')) {
      nav.pushNamed(AppRouter.resources);
      return;
    }

    // 12. Platform / Push-Only Alerts -> open Notifications (NOT Notice Feed)
    if (screen.contains('notification') ||
        type == 'PLATFORM_ALERT' ||
        type == 'ALERT' ||
        relType == 'PLATFORM_BROADCAST') {
      if (!fromNotificationsScreen) {
        nav.pushNamed(AppRouter.notifications);
      }
      return;
    }

    // 13. Notices & Circulars & Announcements
    if (screen.contains('notice') ||
        type.contains('NOTICE') ||
        type.contains('CIRCULAR') ||
        type.contains('ANNOUNCEMENT') ||
        relType == 'NOTICE' ||
        title.contains('notice')) {
      nav.pushNamed(AppRouter.noticeFeed);
      return;
    }

    // Default fallback
    nav.pushNamed(
      fromNotificationsScreen ? AppRouter.noticeFeed : AppRouter.notifications,
    );
  }

  /// Subscribe to native Firebase topic with topic sanitization and retry logic
  static Future<void> subscribeToTopic(String topic) async {
    final sanitizedTopic = topic.trim().replaceAll(
      RegExp(r'[^a-zA-Z0-9-_.~%]'),
      '_',
    );
    if (sanitizedTopic.isEmpty) return;

    if (!await ensureFirebaseReady()) return;
    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        await FirebaseMessaging.instance
            .subscribeToTopic(sanitizedTopic)
            .timeout(const Duration(seconds: 10));
        debugPrint("[FCMService] Subscribed to native topic: $sanitizedTopic");
        return;
      } catch (e) {
        if (attempt == 2) {
          debugPrint(
            "[FCMService] Error subscribing to topic $sanitizedTopic: $e",
          );
        } else {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    }
  }

  /// Unsubscribe from native Firebase topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    final sanitizedTopic = topic.trim().replaceAll(
      RegExp(r'[^a-zA-Z0-9-_.~%]'),
      '_',
    );
    if (sanitizedTopic.isEmpty) return;
    if (!await ensureFirebaseReady()) return;

    try {
      await FirebaseMessaging.instance
          .unsubscribeFromTopic(sanitizedTopic)
          .timeout(const Duration(seconds: 10));
      debugPrint(
        "🔌 [FCMService] Unsubscribed from native topic: $sanitizedTopic",
      );
    } catch (e) {
      debugPrint(
        "❌ [FCMService] Error unsubscribing from topic $sanitizedTopic: $e",
      );
    }
  }

  static bool _hasStoredSession() {
    final secure = SecureStorageService();
    for (final key in const [
      'nexa_refresh_token',
      'token',
      'nexa_session',
      'saved_cookies',
    ]) {
      final val = secure.read(key);
      if (val != null && val.trim().isNotEmpty) return true;
    }
    return false;
  }

  static String? _lastRegisteredToken;
  static bool _registeringToken = false;

  /// Registers the device FCM token with the backend database (deduplicated per session)
  static Future<void> registerTokenWithBackend([String? token]) async {
    if (_registeringToken) return;
    try {
      if (!_hasStoredSession()) {
        debugPrint(
          "[FCMService] Skipping token registration (user not logged in yet)",
        );
        return;
      }
      if (!await ensureFirebaseReady()) return;
      final fcmToken = token ?? await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint("⚠️ [FCMService] No FCM token available to register");
        return;
      }
      if (_lastRegisteredToken == fcmToken) {
        return;
      }
      _registeringToken = true;
      if (kDebugMode) {
        debugPrint(
          "📱 [FCMService] Registering FCM token with backend: ${_redactToken(fcmToken)}",
        );
      }
      final platform = Platform.isAndroid
          ? 'android'
          : (Platform.isIOS ? 'ios' : 'mobile');
      final response = await THttpHelper().post(
        ApiEndpoints.registerFcmToken,
        data: {'token': fcmToken, 'platform': platform},
      );
      if (response.isSuccess) {
        _lastRegisteredToken = fcmToken;
        debugPrint("✅ [FCMService] Token registered successfully with backend");
      } else {
        debugPrint(
          "⚠️ [FCMService] Backend rejected FCM token (${response.statusCode}): ${response.error}",
        );
      }
    } catch (e) {
      debugPrint(
        "⚠️ [FCMService] Failed to register FCM token with backend: $e",
      );
    } finally {
      _registeringToken = false;
    }
  }

  /// Unregisters the current device FCM token from the backend on logout
  /// so previous users never receive pushes on this device.
  static Future<void> unregisterTokenFromBackend() async {
    _lastRegisteredToken = null;
    try {
      if (!_hasStoredSession()) return;
      if (!await ensureFirebaseReady()) return;
      final fcmToken = await FirebaseMessaging.instance.getToken().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      if (fcmToken == null || fcmToken.isEmpty) return;
      await THttpHelper()
          .delete(
            '${ApiEndpoints.registerFcmToken}?token=${Uri.encodeQueryComponent(fcmToken)}',
          )
          .timeout(const Duration(seconds: 4));
      debugPrint("🔌 [FCMService] Token unregistered from backend");
    } catch (e) {
      debugPrint("⚠️ [FCMService] Non-fatal token unregister error: $e");
    }
  }

  static void _dismissForegroundBanner() {
    _bannerTimer?.cancel();
    _bannerTimer = null;
    try {
      _activeBannerEntry?.remove();
    } catch (_) {}
    _activeBannerEntry = null;
  }

  static void _showForegroundBanner({
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) {
    final overlay = appNavigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _dismissForegroundBanner();

    final entry = OverlayEntry(
      builder: (ctx) => _ForegroundPushBanner(
        title: title,
        body: body,
        onTap: () {
          _dismissForegroundBanner();
          handleNotificationNavigation(data);
        },
        onDismiss: _dismissForegroundBanner,
      ),
    );

    _activeBannerEntry = entry;
    overlay.insert(entry);
    _bannerTimer = Timer(const Duration(seconds: 4), _dismissForegroundBanner);
  }
}

class _ForegroundPushBanner extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _ForegroundPushBanner({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Positioned(
      top: topInset + 8,
      left: 12,
      right: 12,
      child: Dismissible(
        key: ValueKey('fg_banner_${title}_$body'),
        direction: DismissDirection.up,
        onDismissed: (_) => onDismiss(),
        child: Material(
          color: AppColors.white,
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.deepForest.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.deepForest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForest,
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    onPressed: onDismiss,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
