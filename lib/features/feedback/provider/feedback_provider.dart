import 'package:material_ui/material_ui.dart';
import '../model/feedback_model.dart';
import '../repo/feedback_repository.dart';

class FeedbackProvider with ChangeNotifier {
  final FeedbackRepository _repository = FeedbackRepository();

  List<FeedbackModel> _sentFeedbacks = [];
  List<FeedbackModel> get sentFeedbacks => _sentFeedbacks;

  List<FeedbackModel> _receivedFeedbacks = [];
  List<FeedbackModel> get receivedFeedbacks => _receivedFeedbacks;

  List<FeedbackReplyModel> _activeReplies = [];
  List<FeedbackReplyModel> get activeReplies => _activeReplies;

  Map<String, dynamic> _options = {};
  Map<String, dynamic> get options => _options;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isReplying = false;
  bool get isReplying => _isReplying;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Future<void> loadFeedbacks({bool isTeacher = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isTeacher) {
        // Teacher received from students
        _receivedFeedbacks = await _repository.fetchFeedbacks(view: 'received');
        // Teacher sent to students or admin
        _sentFeedbacks = await _repository.fetchFeedbacks(view: 'sent');
      } else {
        // Student sent to teachers / admin
        _sentFeedbacks = await _repository.fetchFeedbacks(view: 'sent');
        // Student received from teachers
        _receivedFeedbacks = await _repository.fetchFeedbacks(view: 'received');
      }
    } catch (e) {
      debugPrint('Error loading feedbacks in provider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReplies(String feedbackId) async {
    _isReplying = true;
    notifyListeners();

    try {
      _activeReplies = await _repository.fetchReplies(feedbackId);
    } catch (e) {
      debugPrint('Error loading replies: $e');
    } finally {
      _isReplying = false;
      notifyListeners();
    }
  }

  Future<bool> sendReply(String feedbackId, String message) async {
    try {
      final reply = await _repository.postReply(feedbackId, message);
      if (reply != null) {
        _activeReplies.add(reply);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error sending reply: $e');
      return false;
    }
  }

  Future<bool> submitFeedback({
    required String targetType,
    String? targetUserId,
    required String category,
    String topic = 'GENERAL',
    required String title,
    required String description,
    double? rating,
    String priority = 'MEDIUM',
    bool isAnonymous = false,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final success = await _repository.submitFeedback(
        targetType: targetType,
        targetUserId: targetUserId,
        category: category,
        topic: topic,
        title: title,
        description: description,
        rating: rating,
        priority: priority,
        isAnonymous: isAnonymous,
      );

      return success;
    } catch (e) {
      debugPrint('Error submitting feedback in provider: $e');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> loadOptions() async {
    try {
      _options = await _repository.fetchOptions();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading options: $e');
    }
  }
}
