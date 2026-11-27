import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final THttpHelper _httpHelper = THttpHelper();
  String? _currentUserId;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  int _unreadCount = 0;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;

  NotificationProvider() {
    loadCachedNotifications();
  }

  String _getStorageKey([String? userId]) {
    final uid = userId ?? _currentUserId;
    return uid != null && uid.isNotEmpty
        ? 'cached_notifications_$uid'
        : 'cached_notifications_v1';
  }

  /// Initialize and load notifications for a specific logged-in user
  Future<void> initForUser(String? userId) async {
    _currentUserId = userId;
    await loadCachedNotifications(userId);
    await fetchNotifications(silent: true);
  }

  /// Load cached notifications from SharedPreferences and prune records > 30 days
  Future<void> loadCachedNotifications([String? userId]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getStorageKey(userId);
      final raw = prefs.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final List list = jsonDecode(raw);
        final cutoff = DateTime.now().subtract(const Duration(days: 30));

        _notifications = list
            .map(
              (item) =>
                  NotificationModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .where((n) => n.createdAt == null || n.createdAt!.isAfter(cutoff))
            .toList();

        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading cached notifications: $e");
    }
  }

  /// Save notifications to SharedPreferences with 30-day retention cutoff
  Future<void> _saveToCache(List<NotificationModel> notifs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getStorageKey(_currentUserId);
      final cutoff = DateTime.now().subtract(const Duration(days: 30));

      // Keep items within 30 days retention
      final validNotifs = notifs
          .where((n) => n.createdAt == null || n.createdAt!.isAfter(cutoff))
          .map((n) => n.toJson())
          .toList();

      await prefs.setString(key, jsonEncode(validNotifs));
    } catch (e) {
      debugPrint("Error saving notifications cache: $e");
    }
  }

  /// Add a real-time push notification immediately to local state and cache
  Future<void> addPushNotification({
    required String title,
    required String message,
    required String type,
    String? relatedEntityType,
    String? relatedEntityId,
    String? imageUrl,
    String? actorAvatarUrl,
    String? actorName,
  }) async {
    final resolvedAvatar = NotificationModel.resolveUrl(actorAvatarUrl);
    final effectiveActorName = actorName != null && actorName.isNotEmpty
        ? actorName
        : title;
    final emojiRegex = RegExp(
      r'^[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE00}-\u{FE0F}\u{200D}\u{203C}\u{2049}\u{2122}\u{2194}-\u{21AA}\u{2300}-\u{23FF}\u{2B05}-\u{2B55}\s]+',
      unicode: true,
    );
    final cleanInputTitle = title.replaceFirst(emojiRegex, '').trim();

    // Prevent duplicates if already received in last 60 seconds
    final isDuplicate = _notifications.any((n) {
      final nClean = n.actorName.replaceFirst(emojiRegex, '').trim();
      final titleMatches =
          nClean == cleanInputTitle || n.actorName == effectiveActorName;
      final msgMatches = n.targetText.trim() == message.trim();
      final timeRecent =
          n.createdAt == null ||
          DateTime.now().difference(n.createdAt!).inSeconds.abs() < 60;
      return titleMatches && msgMatches && timeRecent;
    });

    if (!isDuplicate) {
      final newNotif = NotificationModel(
        id: 'push_${DateTime.now().millisecondsSinceEpoch}',
        actorName: effectiveActorName,
        actorAvatarUrl: resolvedAvatar,
        actionText: '',
        targetText: message,
        timeAgo: 'Just now',
        isRead: false,
        type: type.toLowerCase(),
        createdAt: DateTime.now(),
        relatedEntityType: relatedEntityType,
        relatedEntityId: relatedEntityId,
        imageUrl: NotificationModel.resolveUrl(imageUrl),
      );

      _notifications.insert(0, newNotif);
      _unreadCount++;
      notifyListeners();
      await _saveToCache(_notifications);
    }

    // Sync from database
    await fetchNotifications(silent: true);
  }

  /// Fetch live notifications from backend
  Future<void> fetchNotifications({bool silent = false}) async {
    final hasData = _notifications.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await _httpHelper.get(ApiEndpoints.notifications);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] is List) {
          final List list = resData['data'];
          final cutoff = DateTime.now().subtract(const Duration(days: 30));

          // Strict client-side deduplication by ID and recent content match
          final seenIds = <String>{};
          final deduplicated = <NotificationModel>[];

          for (final item in list) {
            final model = NotificationModel.fromJson(
              Map<String, dynamic>.from(item),
            );
            if (model.createdAt != null && model.createdAt!.isBefore(cutoff)) {
              continue;
            }
            if (model.id.isNotEmpty) {
              if (seenIds.contains(model.id)) continue;
              seenIds.add(model.id);
            }

            // Check if identical notification content was already added within a 15-second window
            final isContentDupe = deduplicated.any(
              (existing) =>
                  existing.cleanTitle == model.cleanTitle &&
                  existing.targetText.trim() == model.targetText.trim() &&
                  existing.createdAt != null &&
                  model.createdAt != null &&
                  existing.createdAt!
                          .difference(model.createdAt!)
                          .inSeconds
                          .abs() <
                      15,
            );

            if (!isContentDupe) {
              deduplicated.add(model);
            }
          }

          _notifications = deduplicated;

          _unreadCount = resData['unreadCount'] != null
              ? int.tryParse(resData['unreadCount'].toString()) ??
                    _notifications.where((n) => !n.isRead).length
              : _notifications.where((n) => !n.isRead).length;

          await _saveToCache(_notifications);
        }
      }
    } catch (e) {
      debugPrint("Error fetching notifications: $e");
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  /// Clear in-memory notifications on logout while preserving the user's 30-day cache on disk
  Future<void> clear() async {
    _notifications = [];
    _unreadCount = 0;
    _currentUserId = null;
    notifyListeners();
  }

  /// Mark single notification as read
  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _unreadCount = (_unreadCount > 0) ? _unreadCount - 1 : 0;
      notifyListeners();
      await _saveToCache(_notifications);

      try {
        await _httpHelper.post(
          ApiEndpoints.notifications,
          data: {'notificationId': id},
        );
      } catch (e) {
        debugPrint("Error syncing markAsRead: $e");
      }
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    _unreadCount = 0;
    notifyListeners();
    await _saveToCache(_notifications);

    try {
      await _httpHelper.post(
        ApiEndpoints.notifications,
        data: {'markAll': true},
      );
    } catch (e) {
      debugPrint("Error syncing markAllAsRead: $e");
    }
  }

  /// Delete single notification from local state and cache with undo support
  Future<NotificationModel?> deleteNotification(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return null;

    final removed = _notifications.removeAt(index);
    if (!removed.isRead && _unreadCount > 0) {
      _unreadCount--;
    }
    notifyListeners();
    await _saveToCache(_notifications);

    try {
      await _httpHelper.delete('${ApiEndpoints.notifications}/$id');
    } catch (e) {
      debugPrint("Error deleting notification from server: $e");
    }

    return removed;
  }

  /// Restore deleted notification (Undo action)
  Future<void> restoreNotification(NotificationModel item, int index) async {
    final targetIndex = (index >= 0 && index <= _notifications.length)
        ? index
        : 0;
    _notifications.insert(targetIndex, item);
    if (!item.isRead) {
      _unreadCount++;
    }
    notifyListeners();
    await _saveToCache(_notifications);
  }

  /// Clear all read notifications
  Future<void> clearAllRead() async {
    _notifications.removeWhere((n) => n.isRead);
    notifyListeners();
    await _saveToCache(_notifications);
  }
}
