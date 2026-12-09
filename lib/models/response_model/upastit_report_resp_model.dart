import 'event_attendance_resp_model.dart';

/// Response model for `getupastitreport` API.
class UpastitReportRespModel {
  String? status;
  String? message;
  EvenAttendanceRespModel? upasitcount;
  List<UpastitCountDetail>? dlevel;
  List<UpastitCountDetail>? slevel;

  UpastitReportRespModel({
    this.status,
    this.message,
    this.upasitcount,
    this.dlevel,
    this.slevel,
  });

  UpastitReportRespModel.fromJson(Map<String, dynamic> json) {
    status = json['Status']?.toString();
    message = json['Message']?.toString();
    if (json['upasitcount'] is Map) {
      upasitcount = EvenAttendanceRespModel.fromJson(
        Map<String, dynamic>.from(json['upasitcount'] as Map),
      );
    }
    if (json['dlevel'] is List) {
      dlevel = (json['dlevel'] as List).whereType<Map>().map((e) => UpastitCountDetail.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    if (json['slevel'] is List) {
      slevel = (json['slevel'] as List).whereType<Map>().map((e) => UpastitCountDetail.fromJson(Map<String, dynamic>.from(e))).toList();
    }
  }
}

/// Level-wise (`slevel`) or Daayitva-wise (`dlevel`) attendance breakdown row.
class UpastitCountDetail {
  final String label;
  final int totalApekshitCnt;
  final int totalUpasthitCnt;
  final int totalPresentCnt;
  final int totalHalfpresentCnt;
  final int totalAbsentCnt;
  final int totalNewJoinedCnt;
  final double totalPercent;

  const UpastitCountDetail({
    required this.label,
    required this.totalApekshitCnt,
    required this.totalUpasthitCnt,
    required this.totalPresentCnt,
    required this.totalHalfpresentCnt,
    required this.totalAbsentCnt,
    required this.totalNewJoinedCnt,
    required this.totalPercent,
  });

  factory UpastitCountDetail.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) => v is int ? v : (int.tryParse('${v ?? ''}') ?? 0);
    double parseDouble(dynamic v) => v is double ? v : (double.tryParse('${v ?? ''}') ?? 0.0);
    return UpastitCountDetail(
      label: (json['Label'] ?? json['label'] ?? '--').toString().trim(),
      totalApekshitCnt: parseInt(json['totalApekshitCnt']),
      totalUpasthitCnt: parseInt(json['totalUpasthitCnt']),
      totalPresentCnt: parseInt(json['totalPresentCnt']),
      totalHalfpresentCnt: parseInt(json['totalHalfpresentCnt']),
      totalAbsentCnt: parseInt(json['totalAbsentCnt']),
      totalNewJoinedCnt: parseInt(json['totalNewJoinedCnt']),
      totalPercent: parseDouble(json['totalPercent']),
    );
  }
}
