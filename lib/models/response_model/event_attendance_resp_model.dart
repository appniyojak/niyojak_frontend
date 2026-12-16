import '../../screens/event_attendance_screen.dart';

class EvenAttendanceRespModel {
  String? status;
  String? message;
  int? totalExpected;
  int? totalPresentCnt;
  int? totalHalfpresentCnt;
  int? totalAbsentCnt;
  int? totalNotSureCnt;
  int? noResponseCnt;
  int? isUpasthit;
  int? totalisnewCnt;
  int? totalCnt;
  List<AttendanceSwayamsevak>? noResponse;
  List<AttendanceSwayamsevak>? absent;
  List<AttendanceSwayamsevak>? present;
  List<AttendanceSwayamsevak>? halfpresent;
  List<AttendanceSwayamsevak>? notSure;
  List<AttendanceSwayamsevak>? isnew;

  EvenAttendanceRespModel(
      {this.status,
      this.message,
      this.totalExpected,
      this.totalPresentCnt,
      this.totalisnewCnt,
      this.totalCnt,
      this.totalHalfpresentCnt,
      this.totalAbsentCnt,
      this.totalNotSureCnt,
      this.noResponseCnt,
      this.isUpasthit,
      this.noResponse,
      this.absent,
      this.present,
      this.halfpresent,
      this.notSure,
      this.isnew});

  EvenAttendanceRespModel.fromJson(Map<String, dynamic> json) {
    status = json['Status'];
    message = json['Message'];
    totalExpected = json['totalExpected'];
    totalisnewCnt = json['totalisnewCnt'] ?? json['totalNewJoinedCnt'];
    totalCnt = json['totalCnt'] ?? json['totalUpasthitCnt'];
    totalPresentCnt = json['totalPresentCnt'];
    totalHalfpresentCnt = json['totalHalfpresentCnt'];
    totalAbsentCnt = json['totalAbsentCnt'];
    final rawNotSureCnt = json['totalNotSureCnt'] ?? json['totalNotsureCnt'] ?? json['notSureCnt'] ?? json['notsureCnt'];
    totalNotSureCnt = rawNotSureCnt is int ? rawNotSureCnt : (rawNotSureCnt != null ? int.tryParse('$rawNotSureCnt') : null);
    noResponseCnt = json['noResponseCnt'];
    final rawIsUpasthit = json['isUpasthit'] ?? json['IsUpasthit'];
    isUpasthit = rawIsUpasthit is int ? rawIsUpasthit : (rawIsUpasthit != null ? int.tryParse('$rawIsUpasthit') : null);
    if (json['noResponse'] != null) {
      noResponse = <AttendanceSwayamsevak>[];
      json['noResponse'].forEach((v) {
        noResponse!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.noResponse));
      });
    }
    if (json['Absent'] != null) {
      absent = <AttendanceSwayamsevak>[];
      json['Absent'].forEach((v) {
        absent!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.absent));
      });
    }
    if (json['Present'] != null) {
      present = <AttendanceSwayamsevak>[];
      json['Present'].forEach((v) {
        present!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.present));
      });
    }
    if (json['Halfpresent'] != null) {
      halfpresent = <AttendanceSwayamsevak>[];
      json['Halfpresent'].forEach((v) {
        halfpresent!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.half));
      });
    }
    final rawNotSure = json['NotSure'] ?? json['notSure'] ?? json['notsure'] ?? json['notinterested'];
    if (rawNotSure != null && rawNotSure is List) {
      notSure = <AttendanceSwayamsevak>[];
      for (final v in rawNotSure) {
        notSure!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.notSure));
      }
    }
    if (json['isnew'] != null) {
      isnew = <AttendanceSwayamsevak>[];
      json['isnew'].forEach((v) {
        isnew!.add(new AttendanceSwayamsevak.fromJson(v, AttendanceStatus.isnew));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Status'] = this.status;
    data['Message'] = this.message;
    data['totalExpected'] = this.totalExpected;
    data['totalisnewCnt'] = this.totalisnewCnt;
    data['totalCnt'] = this.totalCnt;
    data['totalPresentCnt'] = this.totalPresentCnt;
    data['totalHalfpresentCnt'] = this.totalHalfpresentCnt;
    data['totalAbsentCnt'] = this.totalAbsentCnt;
    data['totalNotSureCnt'] = this.totalNotSureCnt;
    data['noResponseCnt'] = this.noResponseCnt;
    data['isUpasthit'] = this.isUpasthit;
    if (this.noResponse != null) {
      data['noResponse'] = this.noResponse!.map((v) => v.toJson()).toList();
    }
    if (this.absent != null) {
      data['Absent'] = this.absent!.map((v) => v.toJson()).toList();
    }
    if (this.present != null) {
      data['Present'] = this.present!.map((v) => v.toJson()).toList();
    }
    if (this.halfpresent != null) {
      data['Halfpresent'] = this.halfpresent!.map((v) => v.toJson()).toList();
    }
    if (this.notSure != null) {
      data['notinterested'] = this.notSure!.map((v) => v.toJson()).toList();
    }
    if (this.isnew != null) {
      data['isnew'] = this.isnew!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AttendanceSwayamsevak {
  int? swayamsevakID;
  String? fullName;
  String? mobileNumber;
  String? dname;
  String? sthar;
  String? reason;
  int? expectedIsPresent;
  int? isnew;
  final AttendanceStatus status;

  AttendanceSwayamsevak({this.swayamsevakID, this.fullName, this.mobileNumber, this.dname, this.sthar, this.reason, this.expectedIsPresent, this.isnew, required this.status});

  factory AttendanceSwayamsevak.fromJson(Map<String, dynamic> json, AttendanceStatus status) {
    final rawExpected = json['ExpectedIsPresent'] ?? json['expectedIsPresent'];
    final rawisnew = json['isnew'] ?? json['isnew'];
    return AttendanceSwayamsevak(
      swayamsevakID: json['SwayamsevakID'] is int ? json['SwayamsevakID'] : int.tryParse('${json['SwayamsevakID']}') ?? 0,
      fullName: json['FullName'] ?? '--',
      mobileNumber: json['MobileNumber'] ?? '',
      dname: json['dname'] ?? '',
      sthar: json['sthar'] ?? '',
      reason: json['reason'] ?? '',
      expectedIsPresent: rawExpected is int ? rawExpected : (rawExpected != null ? int.tryParse('$rawExpected') : null),
      isnew: rawisnew is int ? rawisnew : (rawisnew != null ? int.tryParse('$rawisnew') : null),
      status: status,
    );
  }

  /// Localized label for the pre-event RSVP commitment
  String get expectedLabel {
    switch (expectedIsPresent) {
      case 1:
        return AttendanceStatus.present.label;
      case 2:
        return AttendanceStatus.half.label;
      case 0:
        return AttendanceStatus.absent.label;
      case 3:
        return AttendanceStatus.notSure.label;
      default:
        return AttendanceStatus.noResponse.label;
    }
  }

  /// Whether the attendee stuck to their previous RSVP commitment
  /// returns null if expectedIsPresent is unknown/no response
  bool? get stuckToCommitment {
    if (expectedIsPresent == null) return null;
    if (status == AttendanceStatus.notSure) {
      return expectedIsPresent == 3 || expectedIsPresent == 4;
    }
    return expectedIsPresent == status.pkValue;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['SwayamsevakID'] = this.swayamsevakID;
    data['FullName'] = this.fullName;
    data['MobileNumber'] = this.mobileNumber;
    data['dname'] = this.dname;
    data['sthar'] = this.sthar;
    data['reason'] = this.reason;
    data['ExpectedIsPresent'] = this.expectedIsPresent;
    return data;
  }
}
