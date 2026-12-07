import 'dart:convert';
import 'dart:developer';

import '../helpers/static_data.dart' as Statics;
import '../helpers/updated_proj_structure/api_client.dart';
import '../helpers/updated_proj_structure/api_endpoints.dart';
import '../models/response_model/event_attendance_resp_model.dart';
import '../models/response_model/event_master_list_resp_model.dart';
import '../models/response_model/event_vrutta_list_resp_model.dart';
import '../models/response_model/upastit_report_resp_model.dart';
import '../utils/globals.dart';

/// Repository responsible for all Event / Karyakram API interactions.
/// Completely decoupled from the monolithic static_data file.
class EventRepository {
  EventRepository._();

  static final EventRepository instance = EventRepository._();

  final ApiClient _client = ApiClient.instance;

  /// Fetches event list with filters
  Future<EvenMasterRespModel> getEventList({
    int? eventID,
    String? searchPattern,
    String? fromDate,
    String? toDate,
    int isfuture = 1,
    int? isanya,
    int? geounitid,
    int? eventtype,
  }) async {
    final body = {
      "EventID": eventID,
      "AppUserID": Statics.userDetails['userID'],
      "EventName": searchPattern,
      "FromDateStr": fromDate,
      "ToDateStr": toDate,
      "isfuture": isfuture,
      "isanya": isanya,
      "geounitid": geounitid,
      "eventtype": eventtype,
    };

    try {
      log('[EventRepository] getEventList req: ${jsonEncode(body)}');
      final data = await _client.post(EventEndpoints.getEventListUrl, body);
      log('[EventRepository] getEventList resp: ${jsonEncode(data)}');
      final model = EvenMasterRespModel.fromJson(data);
      return model;
    } catch (e, st) {
      log('[EventRepository] getEventList error: $e', error: e, stackTrace: st);
      return EvenMasterRespModel(status: "Failed", message: "exception", eventFiles: [], listEventMaster: []);
    }
  }

  /// Fetches attendance / status for all Swayamsevaks for an event
  Future<EvenAttendanceRespModel?> getEventStatusForAllSwayamsevakData(Map<String, dynamic> inputJson) async {
    try {
      log('[EventRepository] getEventStatusForAll req: ${jsonEncode(inputJson)}');
      final data = await _client.post(EventEndpoints.getEventStatusForAllUrl, inputJson);
      log('[EventRepository] getEventStatusForAll response: ${jsonEncode(data)}');
      return EvenAttendanceRespModel.fromJson(data);
    } catch (e, st) {
      log('[EventRepository] getEventStatusForAll error: $e', error: e, stackTrace: st);
      return null;
    }
  }

  /// Fetches Attendance Analysis report (`getupastitreport`)
  Future<UpastitReportRespModel?> getUpastitReportData({
    int? eventID,
    int? geoUnitID,
  }) async {
    final rawUserId = Statics.userDetails["userID"];
    final appUserId = rawUserId is int ? rawUserId : int.tryParse('${rawUserId ?? ''}');
    final body = {
      "EventID": eventID,
      "GeoUnitID": geoUnitID,
      "AppUserID": appUserId ?? rawUserId,
    };
    try {
      log('[EventRepository] getUpastitReport req: ${jsonEncode(body)}');
      final data = await _client.post(EventEndpoints.getUpastitReportUrl, body);
      log('[EventRepository] getUpastitReport resp: ${jsonEncode(data)}');
      return UpastitReportRespModel.fromJson(data);
    } catch (e, st) {
      log('[EventRepository] getUpastitReport error: $e', error: e, stackTrace: st);
      return null;
    }
  }

  /// Updates event RSVP/attendance status for a Swayamsevak.
  /// Handles "Success", "200", 200, 1, "1", true, etc.
  Future<bool> changeEventStatusForSwayamsevakData(Map<String, dynamic> inputJson) async {
    try {
      log('[EventRepository] changeEventStatus req: ${jsonEncode(inputJson)}');
      final data = await _client.post(EventEndpoints.changeEventStatusUrl, inputJson);
      final success = ApiResponseHelper.isSuccess(data['Status']);
      log('[EventRepository] changeEventStatus success: $success (raw status: ${data['Status']})');
      return success;
    } catch (e, st) {
      log('[EventRepository] changeEventStatus error: $e', error: e, stackTrace: st);
      return false;
    }
  }

  /// Saves or creates an event
  Future<String> saveEventDetails(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.saveEventDataUrl, body);
      log('[EventRepository] saveEventDetails data: ${jsonEncode(data)}');
      return data['OutputEventID']?.toString() ?? '';
    } catch (e, st) {
      log('[EventRepository] saveEventDetails error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Duplicates an event
  Future<bool?> saveDuplicateEventDetails(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.duplicateEventUrl, body);
      return ApiResponseHelper.isSuccess(data['Status']);
    } catch (e, st) {
      log('[EventRepository] saveDuplicateEventDetails error: $e', error: e, stackTrace: st);
      return false;
    }
  }

  /// Fetches monthly calendar events
  Future<List<dynamic>> getCalenderEventsList(String? swayamsevakCalendarID, String month, String year) async {
    try {
      final body = {
        "SwayamsevakCalendarID": swayamsevakCalendarID,
        "SwayamsevakID": Statics.userDetails['userID'],
        "CalendarMonth": month,
        "CalendarYear": year,
      };
      final data = await _client.post(EventEndpoints.getSwayamsevakCalendarUrl, body);
      return data['ListSwayamsevakCalendar'] is List ? data['ListSwayamsevakCalendar'] : [];
    } catch (e, st) {
      log('[EventRepository] getCalenderEventsList error: $e', error: e, stackTrace: st);
      return [];
    }
  }

  /// Fetches Apekshit or Sharing members for an event
  Future<List<dynamic>> getEventMembers(dynamic eventID, dynamic swayamSevakID, dynamic apekshitOrSharing) async {
    try {
      final body = {
        "EventID": eventID,
        "SwayamsevakID": swayamSevakID,
        "ApekshitOrSharing": apekshitOrSharing,
      };
      final data = await _client.post(EventEndpoints.getEventApekshitListUrl, body);
      log('[EventRepository] getEventMembers data: ${jsonEncode(data)}');
      return data['ListEventApekshitSwayamsevak'] is List ? data['ListEventApekshitSwayamsevak'] : [];
    } catch (e, st) {
      log('[EventRepository] getEventMembers error: $e', error: e, stackTrace: st);
      return [];
    }
  }

  /// Saves Apekshit / Sharing member
  Future<String> saveEventMembers(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.saveEventApekshitUrl, body);
      return data['OutputEventID']?.toString() ?? data['Message']?.toString() ?? '';
    } catch (e, st) {
      log('[EventRepository] saveEventMembers error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Deletes Apekshit / Sharing member
  Future<String> deleteEventMembers(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.deleteEventApekshitUrl, body);
      return ApiResponseHelper.extractMessage(data) ?? data['Message']?.toString() ?? '';
    } catch (e, st) {
      log('[EventRepository] deleteEventMembers error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Deletes Apekshit / Sharing member
  Future<bool> deleteEventData(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.deleteEvent, body);
      return ApiResponseHelper.isSuccess(data["Status"] ?? data["status"]);
    } catch (e, st) {
      log('[EventRepository] deleteEventData error: $e', error: e, stackTrace: st);
      return false;
    }
  }

  /// Sends push notifications to Swayamsevaks for an event
  Future<({bool success, String message})> sendEventNotiToSwayamsevak({
    required int modifiedBy,
    required String swayamsevakids,
    required String text,
    required int eventID,
  }) async {
    try {
      final body = {
        "modifiedBy": modifiedBy,
        "swayamsevakids": swayamsevakids,
        "text": text,
        "eventID": eventID,
      };
      final data = await _client.post(EventEndpoints.sendEventNotiUrl, body);
      final msg = ApiResponseHelper.extractMessage(data) ?? 'Notification sent successfully';
      final ok = ApiResponseHelper.isSuccess(data['Status']) || ApiResponseHelper.isSuccess(data);
      return (success: ok, message: msg);
    } catch (e, st) {
      log('[EventRepository] sendEventNoti error: $e', error: e, stackTrace: st);
      return (success: false, message: e.toString());
    }
  }

  /// Changes event ownership
  Future<String> changeEventOwnerForApp(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.changeEventOwnerUrl, body);
      return ApiResponseHelper.extractMessage(data) ?? '';
    } catch (e, st) {
      log('[EventRepository] changeEventOwner error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Fetches event proceedings (Vrutta)
  Future<EventVruttaNewRespModel?> getEventVruttaList(dynamic eventID, [dynamic eventVruttaID]) async {
    try {
      final body = {
        "EventID": eventID,
        "AppUserID": Statics.userDetails["userID"],
      };
      final data = await _client.post(EventEndpoints.getEventVruttaListUrl, body);
      log('[EventRepository] getEventVruttaList data: ${jsonEncode(data)}');
      return EventVruttaNewRespModel.fromJson(data);
    } catch (e, st) {
      log('[EventRepository] getEventVruttaList error: $e', error: e, stackTrace: st);
      return null;
    }
  }

  /// Saves event proceedings (Vrutta)
  Future<String> saveEventVruttaForApp(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.saveEventVruttaUrl, body);
      return ApiResponseHelper.extractMessage(data) ?? 'Success';
    } catch (e, st) {
      log('[EventRepository] saveEventVrutta error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Deletes event proceedings (Vrutta)
  Future<String> deleteEventVrutta(dynamic input) async {
    try {
      final body = input is String ? jsonDecode(input) : input;
      final data = await _client.post(EventEndpoints.deleteEventVruttaUrl, body);
      return ApiResponseHelper.extractMessage(data) ?? '';
    } catch (e, st) {
      log('[EventRepository] deleteEventVrutta error: $e', error: e, stackTrace: st);
      return '';
    }
  }

  /// Deletes a specific media file from event proceedings (Vrutta)
  Future<({bool success, String message})> deleteEventVruttaMedia({
    required int eventID,
    required int mediaID,
    int? modifiedBy,
  }) async {
    try {
      final body = {
        "EventID": eventID,
        "MediaPkId": mediaID,
        "pkid": mediaID,
        "MediaID": mediaID,
        "AppUserID": modifiedBy ?? int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0") ?? 0,
        "ModifiedBy": modifiedBy ?? int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0") ?? 0,
      };
      final data = await _client.post(EventEndpoints.deleteEventVruttaMediaUrl, body);
      final msg = ApiResponseHelper.extractMessage(data) ?? '';
      final statusVal = data['Status'] ?? data['status'];
      final isSuccess = ApiResponseHelper.isSuccess(data) ||
          ApiResponseHelper.isSuccess(statusVal) ||
          statusVal == '200' ||
          statusVal == 200 ||
          statusVal == 'Success' ||
          statusVal == 'success' ||
          statusVal == true;
      return (success: isSuccess, message: msg.isNotEmpty ? msg : (isSuccess ? 'Media deleted successfully' : 'Failed to delete media'));
    } catch (e, st) {
      log('[EventRepository] deleteEventVruttaMedia error: $e', error: e, stackTrace: st);
      return (success: false, message: e.toString());
    }
  }

  /// Saves files attached to an event (plain request body map, no model class)
  Future<({bool success, String message})> saveEventFiles({
    required int eventID,
    int? modifiedBy,
    String mahiti = '',
    required String base64,
    String filepath = '',
  }) async {
    try {
      final body = {
        "EventID": eventID,
        "ModifiedBy": modifiedBy ?? int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0"),
        "mahiti": mahiti,
        "base64": base64,
        "filepath": filepath,
      };
      final data = await _client.post(EventEndpoints.saveEventFilesUrl, body);
      final msg = ApiResponseHelper.extractMessage(data) ?? '';
      final statusVal = data['Status'] ?? data['status'];
      final isSuccess = !ApiResponseHelper.isFailure(statusVal) && (ApiResponseHelper.isSuccess(statusVal) || msg.toLowerCase().contains('success') || msg.toLowerCase().contains('saved'));
      log('[EventRepository] saveEventFiles data: ${jsonEncode(data)}');
      return (
        success: isSuccess,
        message: msg.isNotEmpty ? msg : (isSuccess ? 'File uploaded successfully' : 'Failed to upload file'),
      );
    } catch (e, st) {
      log('[EventRepository] saveEventFiles error: $e', error: e, stackTrace: st);
      return (success: false, message: e.toString());
    }
  }

  /// Deletes a specific file attached to an event (plain request body map, no model class)
  Future<({bool success, String message})> deleteEventMedia({
    int? eventID,
    int? mediaPkId,
  }) async {
    try {
      final body = {
        "EventID": eventID,
        "MediaPkId": mediaPkId,
      };
      final data = await _client.post(EventEndpoints.deleteEventMediaUrl, body);
      final msg = ApiResponseHelper.extractMessage(data) ?? '';
      final statusVal = data['Status'] ?? data['status'];
      final isSuccess = !ApiResponseHelper.isFailure(statusVal) && (ApiResponseHelper.isSuccess(statusVal) || msg.toLowerCase().contains('success') || msg.toLowerCase().contains('deleted'));
      return (
        success: isSuccess,
        message: msg.isNotEmpty ? msg : (isSuccess ? 'Media deleted successfully' : 'Failed to delete media'),
      );
    } catch (e, st) {
      log('[EventRepository] deleteEventMedia error: $e', error: e, stackTrace: st);
      return (success: false, message: e.toString());
    }
  }

  /// Checks status of an event for a Swayamsevak (returns isfuture flag)
  Future<int?> checkEventStatus({
    required int eventID,
    required int swayamsevakID,
  }) async {
    final body = {
      "EventID": eventID,
      "SwayamsevakID": swayamsevakID,
    };

    try {
      log('[EventRepository] checkEventStatus req: ${jsonEncode(body)}');
      final data = await _client.post(EventEndpoints.checkEventStatusUrl, body);
      log('[EventRepository] checkEventStatus resp: ${jsonEncode(data)}');
      return intParser(data["isfuture"]);
    } catch (e, st) {
      log('[EventRepository] checkEventStatus error: $e', error: e, stackTrace: st);
      return null;
    }
  }
}
