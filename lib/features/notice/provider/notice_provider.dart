import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/notice_model.dart';
import '../model/comment_model.dart';
import '../model/create_notice_dto.dart';
import '../repo/notice_repo.dart';

class NoticeProvider extends ChangeNotifier {
  final NoticeRepo _repo;

  NoticeProvider({NoticeRepo? repo}) : _repo = repo ?? NoticeRepo() {
    _hydrateFromCache();
    _loadSavedNoticeIds();
  }

  void _hydrateFromCache() {
    try {
      final cachedStr = LocalStorage().getDataSync('cached_notices');
      if (cachedStr is String && cachedStr.isNotEmpty) {
        final list = jsonDecode(cachedStr) as List;
        _notices = _applySavedStatuses(
          list
              .map(
                (e) =>
                    NoticeModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList(),
        );
      }
    } catch (_) {}
  }

  Set<String> _savedNoticeIds = {};
  List<NoticeModel> _notices = [];
  final Map<String, List<CommentModel>> _commentsMap = {};
  bool _isLoading = false;
  bool _hasFetched = false;
  bool _isCommentsLoading = false;
  String? _error;
  String _selectedFilter = 'All';
  String _activeTab = 'all'; // 'all', 'school', 'global', 'my'
  String _searchQuery = '';
  bool _isTeacherMode = false;

  Future<void> _loadSavedNoticeIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('saved_notice_ids');
      if (list != null && list.isNotEmpty) {
        _savedNoticeIds = list.toSet();
        if (_notices.isNotEmpty) {
          _notices = _applySavedStatuses(_notices);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error loading saved notice ids: $e');
    }
  }

  List<NoticeModel> _applySavedStatuses(List<NoticeModel> list) {
    if (_savedNoticeIds.isEmpty) return list;
    return list.map((n) {
      if (_savedNoticeIds.contains(n.id)) {
        return n.copyWith(isSaved: true);
      }
      return n;
    }).toList();
  }

  List<NoticeModel> get notices => _notices;
  List<NoticeModel> get savedNotices =>
      _notices.where((n) => n.isSaved).toList();
  bool get isLoading => _isLoading;
  bool get hasFetched => _hasFetched;
  bool get isCommentsLoading => _isCommentsLoading;
  bool get isTeacherMode => _isTeacherMode;
  bool get canPublish => _repo.canPublish ?? false;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  String get activeTab => _activeTab;
  String get searchQuery => _searchQuery;

  int get schoolNoticesCount => _notices.where((n) => !n.isPublic).length;
  int get globalNoticesCount => _notices.where((n) => n.isPublic).length;
  int get myNoticesCount => _notices.where((n) => n.isMine).length;

  List<CommentModel> getCommentsFor(String noticeId) =>
      _commentsMap[noticeId] ?? [];

  List<NoticeModel> get filteredNotices {
    var list = _notices;

    // 1. Tab filter (School Feed vs Global/Public Feed vs My Posts)
    if (_activeTab == 'school') {
      list = list.where((n) => !n.isPublic).toList();
    } else if (_activeTab == 'global') {
      list = list.where((n) => n.isPublic).toList();
    } else if (_activeTab == 'my') {
      list = list.where((n) => n.isMine).toList();
    }

    // 2. Search query filter
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase().trim();
      list = list.where((n) {
        return n.title.toLowerCase().contains(q) ||
            n.description.toLowerCase().contains(q) ||
            n.authorName.toLowerCase().contains(q) ||
            (n.subheading?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    // 3. Category filter
    if (_selectedFilter == 'All') return list;

    final filterUpper = _selectedFilter.toUpperCase().replaceAll(' ', '_');
    if (filterUpper == 'URGENT') {
      return list
          .where((n) => n.priority == 'URGENT' || n.category == 'URGENT')
          .toList();
    }
    if (filterUpper == 'GENERAL') {
      return list
          .where((n) => n.category == 'GENERAL' || n.category == 'OFFICIAL')
          .toList();
    }
    if (filterUpper == 'EVENT') {
      return list.where((n) => n.category == 'EVENT').toList();
    }
    if (filterUpper == 'MEETING') {
      return list.where((n) => n.category == 'MEETING').toList();
    }
    if (filterUpper == 'EXAM') {
      return list
          .where((n) => n.category == 'EXAM' || n.category == 'ACADEMIC')
          .toList();
    }
    if (filterUpper == 'HOLIDAY') {
      return list.where((n) => n.category == 'HOLIDAY').toList();
    }
    if (filterUpper == 'CLASS_UPDATE') {
      return list
          .where(
            (n) =>
                n.category == 'CLASS_UPDATE' ||
                n.category == 'CLASS UPDATE' ||
                n.audienceType == 'CLASS',
          )
          .toList();
    }
    if (filterUpper == 'MY_NOTICES') {
      return list.where((n) => n.isMine).toList();
    }

    return list
        .where(
          (n) => n.category.toUpperCase().replaceAll(' ', '_') == filterUpper,
        )
        .toList();
  }

  void setActiveTab(String tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // 1. Fetch Notices (Supports Stale-While-Revalidate)
  Future<void> fetchNotices({
    bool isTeacher = false,
    bool silent = false,
  }) async {
    _isTeacherMode = isTeacher;
    final hasExistingData = _notices.isNotEmpty;
    if (!silent && !hasExistingData) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      if (isTeacher) {
        try {
          _notices = await _repo.getTeacherNotices();
        } catch (_) {
          _notices = await _repo.getAdminNotices();
        }
        if (_notices.isEmpty) {
          try {
            final adminNotices = await _repo.getAdminNotices();
            if (adminNotices.isNotEmpty) _notices = adminNotices;
          } catch (_) {}
        }
      } else {
        try {
          _notices = await _repo.getStudentNotices();
        } catch (_) {
          _notices = await _repo.getAdminNotices();
        }
        if (_notices.isEmpty) {
          try {
            final adminNotices = await _repo.getAdminNotices();
            if (adminNotices.isNotEmpty) _notices = adminNotices;
          } catch (_) {}
        }
      }
      _notices = _applySavedStatuses(_notices);
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ NoticeProvider fetch error: $e');
    } finally {
      _hasFetched = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Optimistic Toggle Reaction (Like)
  Future<void> toggleReact(
    String noticeId, {
    String reactionType = 'LIKE',
  }) async {
    final index = _notices.indexWhere((n) => n.id == noticeId);
    if (index == -1) return;

    final n = _notices[index];
    final nextReacted = !n.isReacted;
    final nextCount = nextReacted
        ? n.reactionCount + 1
        : (n.reactionCount > 0 ? n.reactionCount - 1 : 0);

    // Optimistic UI update
    _notices[index] = n.copyWith(
      isReacted: nextReacted,
      reactionCount: nextCount,
    );
    notifyListeners();

    try {
      final serverReacted = await _repo.toggleReaction(
        noticeId,
        reactionType: reactionType,
      );
      if (serverReacted != nextReacted) {
        final currentIndex = _notices.indexWhere((item) => item.id == noticeId);
        if (currentIndex != -1) {
          final correctedCount = serverReacted
              ? (n.isReacted ? n.reactionCount : n.reactionCount + 1)
              : (n.isReacted && n.reactionCount > 0
                    ? n.reactionCount - 1
                    : n.reactionCount);
          _notices[currentIndex] = n.copyWith(
            isReacted: serverReacted,
            reactionCount: correctedCount,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      // Rollback on failure
      final currentIndex = _notices.indexWhere((item) => item.id == noticeId);
      if (currentIndex != -1) {
        _notices[currentIndex] = n;
        notifyListeners();
      }
    }
  }

  // 3. Toggle Bookmark / Save
  Future<void> toggleSave(String noticeId) async {
    final index = _notices.indexWhere((n) => n.id == noticeId);
    if (index != -1) {
      final newSaved = !_notices[index].isSaved;
      _notices[index] = _notices[index].copyWith(isSaved: newSaved);
      if (newSaved) {
        _savedNoticeIds.add(noticeId);
      } else {
        _savedNoticeIds.remove(noticeId);
      }
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('saved_notice_ids', _savedNoticeIds.toList());
      } catch (e) {
        debugPrint('Error persisting saved notice ids: $e');
      }
    }
  }

  // 4. Acknowledge Notice
  void acknowledgeNotice(String noticeId) {
    final index = _notices.indexWhere((n) => n.id == noticeId);
    if (index != -1) {
      _notices[index] = _notices[index].copyWith(isAcknowledged: true);
      notifyListeners();
    }
  }

  // 5. Fetch Comments for a Notice
  Future<void> fetchComments(String noticeId) async {
    _isCommentsLoading = true;
    notifyListeners();

    try {
      final comments = await _repo.getComments(noticeId);
      _commentsMap[noticeId] = comments;

      // Update comment count on notice if found
      final index = _notices.indexWhere((n) => n.id == noticeId);
      if (index != -1) {
        _notices[index] = _notices[index].copyWith(
          commentCount: comments.length,
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching comments: $e');
    } finally {
      _isCommentsLoading = false;
      notifyListeners();
    }
  }

  // 6. Post a Comment
  Future<bool> postComment(
    String noticeId,
    String text, {
    String? parentCommentId,
  }) async {
    if (text.trim().isEmpty) return false;

    try {
      final newComment = await _repo.postComment(
        noticeId,
        text,
        parentCommentId: parentCommentId,
      );
      final currentList = _commentsMap[noticeId] ?? [];
      _commentsMap[noticeId] = [...currentList, newComment];

      final index = _notices.indexWhere((n) => n.id == noticeId);
      if (index != -1) {
        _notices[index] = _notices[index].copyWith(
          commentCount: _notices[index].commentCount + 1,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error posting comment: $e');
      return false;
    }
  }

  // 7. Log Share
  Future<void> logShare(String noticeId) async {
    final index = _notices.indexWhere((n) => n.id == noticeId);
    if (index != -1) {
      _notices[index] = _notices[index].copyWith(
        shareCount: _notices[index].shareCount + 1,
      );
      notifyListeners();
    }
    await _repo.logShare(noticeId);
  }

  // 8. Upload Attachment File
  Future<String?> uploadNoticeFile(String filePath) async {
    try {
      return await _repo.uploadNoticeFile(filePath);
    } catch (e) {
      debugPrint('❌ Error uploading notice file in provider: $e');
      return null;
    }
  }

  // 9. Create Notice (for Teachers & Admins)
  Future<bool> createNotice(CreateNoticeDto dto) async {
    try {
      final newNotice = await _repo.createNotice(dto);
      _notices.insert(0, newNotice);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error creating notice: $e');
      return false;
    }
  }

  // 10. Update Notice
  Future<bool> updateNotice(String noticeId, CreateNoticeDto dto) async {
    try {
      await _repo.updateNotice(noticeId, dto);
      await fetchNotices(isTeacher: _isTeacherMode);
      return true;
    } catch (e) {
      debugPrint('❌ Error updating notice: $e');
      return false;
    }
  }

  // 11. Delete Notice
  Future<bool> deleteNotice(String noticeId) async {
    try {
      await _repo.deleteNotice(noticeId);
      _notices.removeWhere((n) => n.id == noticeId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting notice: $e');
      return false;
    }
  }

  // 12. Delete Comment
  Future<bool> deleteComment(String noticeId, String commentId) async {
    try {
      await _repo.deleteComment(noticeId, commentId);
      final currentList = _commentsMap[noticeId] ?? [];
      _commentsMap[noticeId] = currentList
          .where((c) => c.id != commentId)
          .toList();

      final index = _notices.indexWhere((n) => n.id == noticeId);
      if (index != -1 && _notices[index].commentCount > 0) {
        _notices[index] = _notices[index].copyWith(
          commentCount: _notices[index].commentCount - 1,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting comment: $e');
      return false;
    }
  }

  // 13. Toggle Comment Reaction
  void toggleCommentLike(String noticeId, String commentId) {
    final list = _commentsMap[noticeId];
    if (list != null) {
      final idx = list.indexWhere((c) => c.id == commentId);
      if (idx != -1) {
        final comment = list[idx];
        final newIsLiked = !comment.isLiked;
        final newCount = newIsLiked
            ? comment.likeCount + 1
            : (comment.likeCount > 0 ? comment.likeCount - 1 : 0);
        list[idx] = comment.copyWith(isLiked: newIsLiked, likeCount: newCount);
        notifyListeners();
      }
    }
  }
}
