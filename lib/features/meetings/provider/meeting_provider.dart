import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/storage/local_cache_helper.dart';
import '../model/meeting_model.dart';
import '../repo/meeting_repository.dart';

class MeetingProvider with ChangeNotifier {
  final MeetingRepository _repository = MeetingRepository();

  List<MeetingModel> _meetings = [];
  List<MeetingModel> get meetings => _meetings;

  List<MeetingModel> get upcomingMeetings =>
      _meetings.where((m) => !m.isPast && m.status != 'CANCELLED').toList();

  List<MeetingModel> get todayMeetings {
    final now = DateTime.now();
    return _meetings.where((m) {
      return m.startTime.year == now.year &&
          m.startTime.month == now.month &&
          m.startTime.day == now.day &&
          m.status != 'CANCELLED';
    }).toList();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _currentFilter = 'all';
  String get currentFilter => _currentFilter;

  Future<void> loadMeetings({String? filter, bool silent = false}) async {
    if (filter != null) {
      _currentFilter = filter;
    }
    final cacheKey = 'cached_meetings_$_currentFilter';
    if (_meetings.isEmpty) {
      final cached = await LocalCacheHelper.readList(
        cacheKey,
        ttl: const Duration(minutes: 5),
      );
      if (cached.items != null && cached.items!.isNotEmpty) {
        _meetings = cached.items!
            .map((e) => MeetingModel.fromJson(e))
            .toList();
        notifyListeners();
        if (cached.isFresh && silent) return;
      }
    }

    final hasData = _meetings.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final res = await _repository.fetchMeetings(filter: _currentFilter);
      _meetings = res;
      LocalCacheHelper.writeList(
        cacheKey,
        res.map((m) => m.toJson()).toList(),
      );
    } catch (e) {
      debugPrint("MeetingProvider.loadMeetings error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> scheduleNewMeeting(MeetingModel newMeeting) async {
    _isLoading = true;
    notifyListeners();

    try {
      final created = await _repository.scheduleMeeting(newMeeting);
      if (created != null) {
        _meetings.insert(0, created);
        _meetings.sort((a, b) => a.startTime.compareTo(b.startTime));
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("MeetingProvider.scheduleNewMeeting error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelMeeting(String meetingId) async {
    try {
      final ok = await _repository.deleteMeeting(meetingId);
      if (ok) {
        _meetings.removeWhere((m) => m.id == meetingId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("MeetingProvider.cancelMeeting error: $e");
      return false;
    }
  }

  Future<bool> respondRsvp(String meetingId, String rsvpStatus) async {
    try {
      final ok = await _repository.updateRsvp(meetingId, rsvpStatus);
      if (ok) {
        final idx = _meetings.indexWhere((m) => m.id == meetingId);
        if (idx != -1) {
          final old = _meetings[idx];
          _meetings[idx] = MeetingModel(
            id: old.id,
            title: old.title,
            description: old.description,
            meetingType: old.meetingType,
            meetingMode: old.meetingMode,
            meetingLink: old.meetingLink,
            startTime: old.startTime,
            endTime: old.endTime,
            hostId: old.hostId,
            hostName: old.hostName,
            hostEmail: old.hostEmail,
            classId: old.classId,
            className: old.className,
            sectionId: old.sectionId,
            sectionName: old.sectionName,
            targetRole: old.targetRole,
            status: old.status,
            participantCount: old.participantCount,
            myRsvpStatus: rsvpStatus,
          );
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("MeetingProvider.respondRsvp error: $e");
      return false;
    }
  }
}
