import '../model/notice_model.dart';
import '../model/comment_model.dart';
import '../model/create_notice_dto.dart';
import '../service/notice_service.dart';

class NoticeRepo {
  final NoticeService _service;

  NoticeRepo({NoticeService? service}) : _service = service ?? NoticeService();

  bool? get canPublish => _service.canPublish;

  Future<List<NoticeModel>> getStudentNotices() async {
    return await _service.fetchStudentNotices();
  }

  Future<List<NoticeModel>> getTeacherNotices() async {
    return await _service.fetchTeacherNotices();
  }

  Future<List<NoticeModel>> getAdminNotices() async {
    return await _service.fetchAdminNotices();
  }

  Future<bool> toggleReaction(String noticeId, {String reactionType = 'LIKE'}) async {
    return await _service.toggleReaction(noticeId, reactionType: reactionType);
  }

  Future<List<CommentModel>> getComments(String noticeId) async {
    return await _service.fetchComments(noticeId);
  }

  Future<CommentModel> postComment(String noticeId, String text, {String? parentCommentId}) async {
    return await _service.postComment(noticeId, text, parentCommentId: parentCommentId);
  }

  Future<void> deleteComment(String noticeId, String commentId) async {
    await _service.deleteComment(noticeId, commentId);
  }

  Future<void> logShare(String noticeId) async {
    await _service.logShare(noticeId);
  }

  Future<String> uploadNoticeFile(String filePath) async {
    return await _service.uploadNoticeFile(filePath);
  }

  Future<NoticeModel> createNotice(CreateNoticeDto dto) async {
    return await _service.createNotice(dto);
  }

  Future<void> updateNotice(String noticeId, CreateNoticeDto dto) async {
    await _service.updateNotice(noticeId, dto);
  }

  Future<void> deleteNotice(String noticeId) async {
    await _service.deleteNotice(noticeId);
  }
}
