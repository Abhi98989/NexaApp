import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fcm_service.dart';

/// Manages FCM topic subscriptions, unsubscription on logout,
/// and client-side duplicate notification suppression.
class FCMTopicManager {
  static const String _topicsKey = 'fcm_subscribed_topics_v1';
  static const String _recentMsgIdsKey = 'fcm_recent_message_ids_v1';
  static final Set<String> _processedMessageIds = {};

  /// Subscribes a user to their permitted role, class, section, and personal topics.
  /// Automatically cleans up previous session topics first to prevent cross-account leaks.
  static Future<void> subscribeUserTopics({
    required String userId,
    String? institutionId,
    required String role,
    String? classId,
    String? sectionId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Clean up any previous session topics in background without blocking current subscription
      final existingTopics = prefs.getStringList(_topicsKey) ?? [];
      if (existingTopics.isNotEmpty) {
        Future.microtask(() async {
          for (final t in existingTopics) {
            await FCMService.unsubscribeFromTopic(t);
          }
        });
        await prefs.remove(_topicsKey);
      }

      final List<String> newTopics = [
        'all',
        'all_users',
        'notices',
      ];

      if (userId.isNotEmpty) {
        newTopics.add('user_$userId');
      }

      final normalizedRole = role.toUpperCase();
      if (normalizedRole.contains('TEACHER') || normalizedRole.contains('STAFF')) {
        newTopics.add('teachers');
      } else if (normalizedRole.contains('ADMIN') || normalizedRole.contains('PRINCIPAL')) {
        newTopics.add('school_admins');
        newTopics.add('admins');
      } else if (normalizedRole.contains('STUDENT')) {
        newTopics.add('students');
      } else if (normalizedRole.contains('PARENT')) {
        newTopics.add('parents');
      }

      if (institutionId != null && institutionId.isNotEmpty) {
        newTopics.add('inst_${institutionId}_all');
        newTopics.add('school_$institutionId');
        newTopics.add('institution_$institutionId');

        if (normalizedRole.contains('TEACHER') || normalizedRole.contains('STAFF')) {
          newTopics.add('inst_${institutionId}_teachers');
        } else if (normalizedRole.contains('ADMIN') || normalizedRole.contains('PRINCIPAL')) {
          newTopics.add('inst_${institutionId}_admins');
        } else if (normalizedRole.contains('STUDENT')) {
          newTopics.add('inst_${institutionId}_students');
          if (classId != null && classId.isNotEmpty) {
            newTopics.add('inst_${institutionId}_class_$classId');
            newTopics.add('class_$classId');
          }
          if (sectionId != null && sectionId.isNotEmpty) {
            newTopics.add('inst_${institutionId}_section_$sectionId');
            newTopics.add('section_$sectionId');
          }
        } else if (normalizedRole.contains('PARENT')) {
          newTopics.add('inst_${institutionId}_parents');
        }
      }

      // 2. Subscribe to each topic in Firebase Messaging in background sequentially
      Future.microtask(() async {
        for (final topic in newTopics) {
          await FCMService.subscribeToTopic(topic);
        }
      });

      // 3. Save new topics to SharedPreferences
      await prefs.setStringList(_topicsKey, newTopics);
      debugPrint("✅ [FCMTopicManager] Successfully registered topics: $newTopics");

    } catch (e) {
      debugPrint("❌ [FCMTopicManager] Error in subscribeUserTopics: $e");
    }
  }

  /// Unsubscribes from ALL currently active topics.
  /// MUST be called on User Logout to guarantee no cross-account notification leaks.
  static Future<void> unsubscribeAllTopics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingTopics = prefs.getStringList(_topicsKey) ?? [];

      if (existingTopics.isNotEmpty) {
        debugPrint("🔄 [FCMTopicManager] Unsubscribing from topics: $existingTopics");
        for (final topic in existingTopics) {
          await FCMService.unsubscribeFromTopic(topic);
        }
        await prefs.remove(_topicsKey);
      }

      _processedMessageIds.clear();
      await prefs.remove(_recentMsgIdsKey);
      debugPrint("✅ [FCMTopicManager] Cleaned up all topic subscriptions on logout.");

    } catch (e) {
      debugPrint("❌ [FCMTopicManager] Error in unsubscribeAllTopics: $e");
    }
  }

  /// Returns true if the notification message has already been processed recently (prevents duplicate popups)
  static bool isDuplicateNotification(String? messageId, String? contentHash) {
    if (messageId != null && messageId.isNotEmpty && _processedMessageIds.contains(messageId)) {
      debugPrint("⚠️ [FCMTopicManager] Suppressed duplicate by messageId: $messageId");
      return true;
    }

    if (contentHash != null && contentHash.isNotEmpty && _processedMessageIds.contains(contentHash)) {
      debugPrint("⚠️ [FCMTopicManager] Suppressed duplicate by contentHash: $contentHash");
      return true;
    }

    if (messageId != null && messageId.isNotEmpty) {
      _processedMessageIds.add(messageId);
    }
    if (contentHash != null && contentHash.isNotEmpty) {
      _processedMessageIds.add(contentHash);
    }

    // Keep max 200 recent IDs in memory
    while (_processedMessageIds.length > 200) {
      _processedMessageIds.remove(_processedMessageIds.first);
    }
    return false;
  }

  /// Returns current list of active topics
  static Future<List<String>> getActiveTopics() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_topicsKey) ?? [];
  }
}
