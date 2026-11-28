import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fcm_service.dart';

/// Manages FCM topic subscriptions, unsubscription on logout,
/// and client-side duplicate notification suppression.
class FCMTopicManager {
  static const String _topicsKey = 'fcm_subscribed_topics_v1';
  static final Map<String, DateTime> _processedMessages = {};
  static const Duration _messageIdTtl = Duration(hours: 1);
  static const Duration _contentHashTtl = Duration(seconds: 60);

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
      final existingTopics = prefs.getStringList(_topicsKey) ?? [];

      final List<String> newTopics = ['all', 'all_users', 'notices'];

      if (userId.isNotEmpty) {
        newTopics.add('user_$userId');
      }

      final normalizedRole = role.toUpperCase();
      if (normalizedRole.contains('TEACHER') ||
          normalizedRole.contains('STAFF')) {
        newTopics.add('teachers');
      } else if (normalizedRole.contains('ADMIN') ||
          normalizedRole.contains('PRINCIPAL')) {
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

        if (normalizedRole.contains('TEACHER') ||
            normalizedRole.contains('STAFF')) {
          newTopics.add('inst_${institutionId}_teachers');
        } else if (normalizedRole.contains('ADMIN') ||
            normalizedRole.contains('PRINCIPAL')) {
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

      // Save new topics immediately, then sequentially unsubscribe stale topics
      // before subscribing to new ones to avoid racing shared topics.
      final newTopicSet = newTopics.toSet();
      final staleTopics = existingTopics
          .where((t) => !newTopicSet.contains(t))
          .toList();
      await prefs.setStringList(_topicsKey, newTopics);

      unawaited(
        Future(() async {
          for (final topic in staleTopics) {
            await FCMService.unsubscribeFromTopic(topic);
          }
          for (final topic in newTopics) {
            await FCMService.subscribeToTopic(topic);
          }
        }),
      );
      debugPrint(
        "[FCMTopicManager] Successfully registered topics: $newTopics",
      );
    } catch (e) {
      debugPrint("[FCMTopicManager] Error in subscribeUserTopics: $e");
    }
  }

  /// Unsubscribes from ALL currently active topics.
  /// Reads and clears local topic state immediately (awaited), then dispatches
  /// Firebase topic unsubscriptions in parallel without blocking the caller.
  static Future<void> unsubscribeAllTopics({
    bool waitForNetwork = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingTopics = prefs.getStringList(_topicsKey) ?? [];
      await prefs.remove(_topicsKey);
      _processedMessages.clear();

      if (existingTopics.isNotEmpty) {
        debugPrint(
          "[FCMTopicManager] Unsubscribing from topics: $existingTopics",
        );
        final unsubFuture =
            Future.wait(existingTopics.map(FCMService.unsubscribeFromTopic))
                .then((_) {
                  debugPrint(
                    "[FCMTopicManager] Unsubscribed all topics on logout.",
                  );
                })
                .catchError((e) {
                  debugPrint(
                    "[FCMTopicManager] Error unsubscribing topics: $e",
                  );
                });
        if (waitForNetwork) {
          await unsubFuture;
        }
      }
    } catch (e) {
      debugPrint("[FCMTopicManager] Error in unsubscribeAllTopics: $e");
    }
  }

  /// Returns true if the notification message has already been processed recently (prevents duplicate popups)
  static bool isDuplicateNotification(String? messageId, String? contentHash) {
    final now = DateTime.now();
    _processedMessages.removeWhere(
      (key, ts) =>
          now.difference(ts) >
          (key.startsWith('id:') ? _messageIdTtl : _contentHashTtl),
    );

    if (messageId != null && messageId.isNotEmpty) {
      final key = 'id:$messageId';
      if (_processedMessages.containsKey(key)) {
        debugPrint(
          "⚠️ [FCMTopicManager] Suppressed duplicate by messageId: $messageId",
        );
        return true;
      }
      _processedMessages[key] = now;
    }

    if (contentHash != null && contentHash.isNotEmpty) {
      final key = 'hash:$contentHash';
      if (_processedMessages.containsKey(key)) {
        debugPrint(
          "⚠️ [FCMTopicManager] Suppressed duplicate by contentHash: $contentHash",
        );
        return true;
      }
      _processedMessages[key] = now;
    }

    while (_processedMessages.length > 200) {
      _processedMessages.remove(_processedMessages.keys.first);
    }
    return false;
  }

  /// Returns current list of active topics
  Future<List<String>> getActiveTopics() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_topicsKey) ?? [];
  }
}
