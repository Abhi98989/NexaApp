import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/storage/local_cache_helper.dart';
import '../model/chat_room_model.dart';
import '../model/chat_message_model.dart';
import '../repo/chat_repository.dart';

class ChatProvider with ChangeNotifier {
  final ChatRepository _repository = ChatRepository();
  List<ChatRoomModel> _chatRooms = [];
  List<ChatRoomModel> get chatRooms => _chatRooms;

  List<ChatMessageModel> _currentRoomMessages = [];
  List<ChatMessageModel> get currentRoomMessages => _currentRoomMessages;

  List<ChatContactModel> _contacts = [];
  List<ChatContactModel> get contacts => _contacts;

  bool _isLoadingRooms = false;
  bool get isLoadingRooms => _isLoadingRooms;
  bool _hasFetchedRooms = false;
  bool get hasFetchedRooms => _hasFetchedRooms;

  bool _isLoadingMessages = false;
  bool get isLoadingMessages => _isLoadingMessages;
  bool _hasFetchedMessages = false;
  bool get hasFetchedMessages => _hasFetchedMessages;

  bool _isLoadingContacts = false;
  bool get isLoadingContacts => _isLoadingContacts;

  bool _isSendingMessage = false;
  bool get isSendingMessage => _isSendingMessage;
  bool _isPollingMessages = false;

  int _totalUnreadCount = 0;
  int get totalUnreadCount => _totalUnreadCount;

  void clearCurrentRoom() {
    _currentRoomMessages = [];
    _hasFetchedMessages = false;
    _isLoadingMessages = false;
    notifyListeners();
  }

  Future<void> loadChatRooms({bool silent = false}) async {
    // Hydrate instantly from persistent cache on first open so chat list appears immediately
    if (_chatRooms.isEmpty && !_hasFetchedRooms) {
      final cached = await LocalCacheHelper.readList(
        'cached_chat_rooms',
        ttl: const Duration(minutes: 10),
      );
      if (cached.items != null && cached.items!.isNotEmpty) {
        _chatRooms = cached.items!
            .map((e) => ChatRoomModel.fromJson(e))
            .toList();
        _totalUnreadCount = _chatRooms.fold(
          0,
          (sum, room) => sum + room.unreadCount,
        );
        _hasFetchedRooms = true;
        notifyListeners();
      }
    }

    if (!silent && _chatRooms.isEmpty) {
      _isLoadingRooms = true;
      notifyListeners();
    }

    try {
      final rooms = await _repository.fetchChatRooms();
      _chatRooms = rooms;
      _totalUnreadCount = _chatRooms.fold(
        0,
        (sum, room) => sum + room.unreadCount,
      );
      LocalCacheHelper.writeList(
        'cached_chat_rooms',
        rooms.map((r) => r.toJson()).toList(),
      );
    } catch (e) {
      debugPrint("Error loading chat rooms: $e");
    } finally {
      _hasFetchedRooms = true;
      if (!silent && _isLoadingRooms) {
        _isLoadingRooms = false;
      }
      notifyListeners();
    }
  }

  Future<void> loadMessages(
    String conversationId, {
    bool silent = false,
  }) async {
    if (silent && _isPollingMessages) return;
    if (silent) _isPollingMessages = true;

    // Only show loading spinner on initial load when list is empty
    if (!silent && _currentRoomMessages.isEmpty) {
      _isLoadingMessages = true;
      notifyListeners();
    }

    try {
      final messages = await _repository.fetchMessages(conversationId);

      // Preserve any pending optimistic (temp_) messages that haven't yet been confirmed by the server
      final pendingTempMessages = _currentRoomMessages
          .where((m) => m.id.startsWith('temp_'))
          .toList();
      final stillPending = <ChatMessageModel>[];

      for (final temp in pendingTempMessages) {
        final alreadyInServer = messages.any(
          (sm) =>
              sm.senderId == temp.senderId &&
              sm.content == temp.content &&
              sm.timestamp.difference(temp.timestamp).abs().inSeconds < 120,
        );
        if (!alreadyInServer) {
          stillPending.add(temp);
        }
      }

      final merged = List<ChatMessageModel>.from(messages)
        ..addAll(stillPending);
      merged.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final hasChanged =
          _currentRoomMessages.length != merged.length ||
          (_currentRoomMessages.isNotEmpty &&
              merged.isNotEmpty &&
              _currentRoomMessages.last.id != merged.last.id);

      if (hasChanged || _currentRoomMessages.isEmpty) {
        _currentRoomMessages = merged;
        notifyListeners();
      }

      // Update unread count locally for this room
      final roomIndex = _chatRooms.indexWhere((r) => r.id == conversationId);
      if (roomIndex != -1) {
        final r = _chatRooms[roomIndex];
        _chatRooms[roomIndex] = ChatRoomModel(
          id: r.id,
          partnerUserId: r.partnerUserId,
          partnerName: r.partnerName,
          partnerAvatar: r.partnerAvatar,
          partnerRole: r.partnerRole,
          partnerInstitutionName: r.partnerInstitutionName,
          lastMessageText: r.lastMessageText,
          lastMessageTime: r.lastMessageTime,
          unreadCount: 0,
        );
      }
    } catch (e) {
      debugPrint("Error loading messages: $e");
    } finally {
      if (silent) _isPollingMessages = false;
      _hasFetchedMessages = true;
      if (!silent && _isLoadingMessages) {
        _isLoadingMessages = false;
        notifyListeners();
      }
    }
  }

  Future<bool> sendMessage(
    String conversationId,
    String content, {
    String? currentUserId,
  }) async {
    final cleanContent = content.trim();
    if (cleanContent.isEmpty) return false;

    // 1. Optimistic UI Echo: Instantly show message locally
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMsg = ChatMessageModel(
      id: tempId,
      conversationId: conversationId,
      senderId: currentUserId ?? '',
      content: cleanContent,
      timestamp: DateTime.now(),
      isRead: false,
    );

    _isSendingMessage = true;
    _currentRoomMessages.add(tempMsg);

    // Update last message in room list immediately
    final roomIndex = _chatRooms.indexWhere((r) => r.id == conversationId);
    if (roomIndex != -1) {
      final r = _chatRooms[roomIndex];
      _chatRooms[roomIndex] = ChatRoomModel(
        id: r.id,
        partnerUserId: r.partnerUserId,
        partnerName: r.partnerName,
        partnerAvatar: r.partnerAvatar,
        partnerRole: r.partnerRole,
        partnerInstitutionName: r.partnerInstitutionName,
        lastMessageText: cleanContent,
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
      );
    }
    notifyListeners();

    // 2. Asynchronously hit backend
    try {
      final sent = await _repository.sendMessage(
        conversationId: conversationId,
        content: cleanContent,
      );

      if (sent != null) {
        final idx = _currentRoomMessages.indexWhere((m) => m.id == tempId);
        if (idx != -1) {
          _currentRoomMessages[idx] = sent;
        } else {
          // If temp was already merged or removed, check if server message exists
          final serverIdx = _currentRoomMessages.indexWhere(
            (m) => m.id == sent.id,
          );
          if (serverIdx == -1) {
            _currentRoomMessages.add(sent);
          } else {
            _currentRoomMessages[serverIdx] = sent;
          }
        }
        return true;
      }
      _currentRoomMessages.removeWhere((m) => m.id == tempId);
      return false;
    } catch (e) {
      debugPrint("Error sending message: $e");
      _currentRoomMessages.removeWhere((m) => m.id == tempId);
      return false;
    } finally {
      _isSendingMessage = false;
      notifyListeners();
    }
  }

  Future<void> loadContacts({String search = ''}) async {
    _isLoadingContacts = true;
    notifyListeners();

    try {
      _contacts = await _repository.fetchRecipients(search: search);
    } catch (e) {
      debugPrint("Error loading contacts: $e");
    } finally {
      _isLoadingContacts = false;
      notifyListeners();
    }
  }

  Future<String?> startConversationWith(String recipientUserId) async {
    try {
      final convId = await _repository.createConversation(recipientUserId);
      if (convId != null) {
        await loadChatRooms(silent: true);
      }
      return convId;
    } catch (e) {
      debugPrint("Error starting conversation: $e");
      return null;
    }
  }
}
