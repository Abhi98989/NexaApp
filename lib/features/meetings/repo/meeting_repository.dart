import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/meeting_model.dart';

class MeetingRepository {
  final THttpHelper _httpHelper = THttpHelper();

  Future<List<MeetingModel>> fetchMeetings({String filter = 'upcoming'}) async {
    try {
      final endpoint = '${ApiEndpoints.meetings}?filter=$filter';
      final response = await _httpHelper.get(endpoint);

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final list = (resData is Map && resData['data'] is List)
            ? resData['data'] as List
            : (resData is List ? resData : []);
        return list
            .map((item) => MeetingModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint("MeetingRepository.fetchMeetings error: $e");
      return [];
    }
  }

  Future<MeetingModel?> scheduleMeeting(MeetingModel meeting) async {
    try {
      final payload = {
        'title': meeting.title,
        'description': meeting.description,
        'meeting_type': meeting.meetingType,
        'meeting_mode': meeting.meetingMode,
        'meeting_link': meeting.meetingLink,
        'start_time': meeting.startTime.toIso8601String(),
        'end_time': meeting.endTime.toIso8601String(),
        'class_id': meeting.classId,
        'section_id': meeting.sectionId,
        'target_role': meeting.targetRole,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.meetings,
        data: payload,
      );

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final dataMap = (resData is Map && resData['data'] is Map)
            ? resData['data'] as Map
            : (resData is Map ? resData : null);
        if (dataMap != null) {
          return MeetingModel.fromJson(Map<String, dynamic>.from(dataMap));
        }
      }
      return null;
    } catch (e) {
      debugPrint("MeetingRepository.scheduleMeeting error: $e");
      return null;
    }
  }

  Future<bool> updateMeeting(MeetingModel meeting) async {
    try {
      final payload = {
        'title': meeting.title,
        'description': meeting.description,
        'meeting_type': meeting.meetingType,
        'meeting_mode': meeting.meetingMode,
        'meeting_link': meeting.meetingLink,
        'start_time': meeting.startTime.toIso8601String(),
        'end_time': meeting.endTime.toIso8601String(),
        'class_id': meeting.classId,
        'section_id': meeting.sectionId,
        'target_role': meeting.targetRole,
        'status': meeting.status,
      };

      final response = await _httpHelper.put(
        ApiEndpoints.meetingDetails(meeting.id),
        data: payload,
      );
      return response.isSuccess;
    } catch (e) {
      debugPrint("MeetingRepository.updateMeeting error: $e");
      return false;
    }
  }

  Future<bool> deleteMeeting(String meetingId) async {
    try {
      final response = await _httpHelper.delete(ApiEndpoints.meetingDetails(meetingId));
      return response.isSuccess;
    } catch (e) {
      debugPrint("MeetingRepository.deleteMeeting error: $e");
      return false;
    }
  }

  Future<bool> updateRsvp(String meetingId, String rsvpStatus) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.meetingRsvp(meetingId),
        data: {'rsvp_status': rsvpStatus},
      );
      return response.isSuccess;
    } catch (e) {
      debugPrint("MeetingRepository.updateRsvp error: $e");
      return false;
    }
  }
}
