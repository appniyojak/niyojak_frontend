import 'package:intl/intl.dart';

class EvenMasterRespModel {
  List<EventMaster>? listEventMaster;
  List<Datafiles>? eventFiles;
  String? message;
  String? status;

  EvenMasterRespModel({this.listEventMaster, this.eventFiles, this.message, this.status});

  EvenMasterRespModel.fromJson(Map<String, dynamic> json) {
    if (json['EventFiles'] != null) {
      eventFiles = <Datafiles>[];
      json['EventFiles'].forEach((v) {
        eventFiles!.add(new Datafiles.fromJson(v));
      });
    }
    if (json['ListEventMaster'] != null) {
      listEventMaster = <EventMaster>[];
      json['ListEventMaster'].forEach((v) {
        listEventMaster!.add(new EventMaster.fromJson(v));
      });
    }
    message = json['Message'];
    status = json['Status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.eventFiles != null) {
      data['EventFiles'] = this.eventFiles!.map((v) => v.toJson()).toList();
    }
    if (this.listEventMaster != null) {
      data['ListEventMaster'] = this.listEventMaster!.map((v) => v.toJson()).toList();
    }
    data['Message'] = this.message;
    data['Status'] = this.status;
    return data;
  }
}

class EventMaster {
  String? description;
  String? eventDate;
  String? eventDateStr;
  int? eventID;
  String? eventName;
  String? eventTypeCode;
  int? eventTypeID;
  String? fromDate;
  String? fromDateStr;
  String? fromTimeStr;
  int? geoUnitID;
  String? geoUnitName;
  int? ownerSwayamsevakID;
  String? ownerSwayamsevakMobileNumber;
  String? ownerSwayamsevakName;
  int? praantID;
  String? preparationDetail;
  String? toDate;
  String? toDateStr;
  String? toTimeStr;
  String? venue;
  String? lat;
  String? lng;
  int? apekshitCnt;
  int? presentCnt;
  int? absentCnt;
  int? halfCnt;
  int? notSureCnt;
  int? noResponseCnt;
  int? uppresentCnt;
  int? upabscentCnt;
  int? uphalftimeCnt;
  int? upisneewCnt;
  int? pStatus;
  int? aStatus;
  int? isowneralsopresent;
  int? isfuture;
  int? isSharing;
  int? isanya;
  String? reason;
  String? areason;
  int? enableattendence;
  int? viewonly;
  int? viewattend;
  String? displayMonthYear;
  String? monthYear;
  int? isowner;
  int? issharing;
  int? isapekshit;
  int? isnew;

  EventMaster({
    this.description,
    this.eventDate,
    this.eventDateStr,
    this.eventID,
    this.eventName,
    this.eventTypeCode,
    this.eventTypeID,
    this.fromDate,
    this.fromDateStr,
    this.fromTimeStr,
    this.geoUnitID,
    this.geoUnitName,
    this.ownerSwayamsevakID,
    this.ownerSwayamsevakMobileNumber,
    this.ownerSwayamsevakName,
    this.praantID,
    this.preparationDetail,
    this.toDate,
    this.toDateStr,
    this.toTimeStr,
    this.venue,
    this.lat,
    this.lng,
    this.apekshitCnt,
    this.presentCnt,
    this.absentCnt,
    this.halfCnt,
    this.notSureCnt,
    this.noResponseCnt,
    this.uppresentCnt,
    this.upabscentCnt,
    this.uphalftimeCnt,
    this.upisneewCnt,
    this.pStatus,
    this.aStatus,
    this.isowneralsopresent,
    this.isfuture,
    this.isSharing,
    this.isanya,
    this.reason,
    this.areason,
    this.enableattendence,
    this.viewonly,
    this.viewattend,
    this.displayMonthYear,
    this.monthYear,
    this.isowner,
    this.issharing,
    this.isapekshit,
    this.isnew,
  });

  EventMaster.fromJson(Map<String, dynamic> json) {
    description = json['Description'];
    eventDate = json['EventDate'];
    eventDateStr = json['EventDateStr'];
    eventID = json['EventID'];
    eventName = json['EventName'];
    eventTypeCode = json['EventTypeCode'];
    eventTypeID = json['EventTypeID'];
    fromDate = json['FromDate'];
    fromDateStr = json['FromDateStr'];
    fromTimeStr = json['FromTimeStr'];
    geoUnitID = json['GeoUnitID'];
    geoUnitName = json['GeoUnitName'];
    ownerSwayamsevakID = json['OwnerSwayamsevakID'];
    ownerSwayamsevakMobileNumber = json['OwnerSwayamsevakMobileNumber'];
    ownerSwayamsevakName = json['OwnerSwayamsevakName'];
    praantID = json['PraantID'];
    preparationDetail = json['PreparationDetail'];
    toDate = json['ToDate'];
    toDateStr = json['ToDateStr'];
    toTimeStr = json['ToTimeStr'];
    venue = json['Venue'];
    lat = (json['lat'] ?? json['Lat'])?.toString();
    lng = (json['lng'] ?? json['Lng'])?.toString();
    apekshitCnt = json['apekshitCnt'] is int ? json['apekshitCnt'] : int.tryParse('${json['apekshitCnt'] ?? ''}');
    presentCnt = json['presentCnt'] is int ? json['presentCnt'] : int.tryParse('${json['presentCnt'] ?? ''}');
    absentCnt = json['absentCnt'] is int ? json['absentCnt'] : int.tryParse('${json['absentCnt'] ?? ''}');
    halfCnt = json['halfCnt'] is int ? json['halfCnt'] : int.tryParse('${json['halfCnt'] ?? json['halfpresentCnt'] ?? json['totalHalfpresentCnt'] ?? json['HalfCnt']}');
    final rawNotSureCnt =
        json['notSureCnt'] ?? json['notsureCnt'] ?? json['totalNotSureCnt'] ?? json['totalNotsureCnt'] ?? json['notSureCount'] ?? json['notsureCount'] ?? json['NotSureCnt'] ?? json['NotsureCnt'];
    notSureCnt = rawNotSureCnt is int ? rawNotSureCnt : (rawNotSureCnt != null ? int.tryParse('$rawNotSureCnt') : null);
    noResponseCnt = json["noResponseCnt"] is int ? json["noResponseCnt"] : (json["noResponseCnt"] != null ? int.tryParse('${json["noResponseCnt"]}') : null);
    uppresentCnt = json["uppresentCnt"] is int ? json["uppresentCnt"] : (json["uppresentCnt"] != null ? int.tryParse('${json["uppresentCnt"]}') : null);
    upabscentCnt = json["upabscentCnt"] is int ? json["upabscentCnt"] : (json["upabscentCnt"] != null ? int.tryParse('${json["upabscentCnt"]}') : null);
    uphalftimeCnt = json["uphalftimeCnt"] is int ? json["uphalftimeCnt"] : (json["uphalftimeCnt"] != null ? int.tryParse('${json["uphalftimeCnt"]}') : null);
    upisneewCnt = json["upisneewCnt"] is int ? json["upisneewCnt"] : (json["upisneewCnt"] != null ? int.tryParse('${json["upisneewCnt"]}') : null);
    pStatus = json['pStatus'];
    aStatus = json['aStatus'];
    isowneralsopresent = json['isowneralsopresent'];
    isfuture = json['isfuture'];
    isSharing = json['isSharing'];
    isanya = json['isanya'];
    reason = json['reason'];
    areason = json['areason'];
    viewonly = json['ViewOnly'];
    viewattend = json['viewattend'];
    enableattendence = json['enableattendence'] is int ? json['enableattendence'] : int.tryParse('${json['enableattendence']}');
    displayMonthYear = json['DisplayMonthYear'] ?? json['displayMonthYear'] ?? json['displaymonthyear'];
    monthYear = json['MonthYear'] ?? json['monthYear'] ?? json['monthyear'];
    /*final rawEventFiles = json['EventFiles'] ?? json['eventFiles'] ?? json['eventfiles'];
    if (rawEventFiles is List) {
      eventFiles = rawEventFiles.whereType<Map>().map((v) => Datafiles.fromJson(Map<String, dynamic>.from(v))).toList();
    }*/
    isowner = json['isowner'];
    issharing = json['issharing'];
    isapekshit = json['isapekshit'];
    isnew = json['isnew'];
  }

  static String formatEventDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '';
    try {
      final parsed = DateTime.parse(rawDate.trim());
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      try {
        final parts = rawDate.trim().split(RegExp(r'[-/]'));
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            final y = int.parse(parts[0]);
            final m = int.parse(parts[1]);
            final d = int.parse(parts[2].split('T')[0].split(' ')[0]);
            return DateFormat('dd/MM/yyyy').format(DateTime(y, m, d));
          } else if (parts[2].length == 4) {
            final d = int.parse(parts[0]);
            final m = int.parse(parts[1]);
            final y = int.parse(parts[2].split('T')[0].split(' ')[0]);
            return DateFormat('dd/MM/yyyy').format(DateTime(y, m, d));
          }
        }
      } catch (_) {}
      return rawDate.trim();
    }
  }

  String get formattedDateRange {
    final startD = formatEventDate(fromDateStr ?? eventDateStr);
    final endD = formatEventDate(toDateStr ?? eventDateStr ?? fromDateStr);

    if (endD.isEmpty || startD == endD) {
      return startD.isNotEmpty ? startD : '--';
    }
    if (startD.isNotEmpty) {
      return '$startD - $endD';
    }
    return endD;
  }

  String get formattedTimeRange {
    final startT = (fromTimeStr ?? '').trim();
    final endT = (toTimeStr ?? '').trim();

    if (startT.isNotEmpty && endT.isNotEmpty) {
      return '$startT - $endT';
    }
    if (startT.isNotEmpty) return startT;
    if (endT.isNotEmpty) return endT;
    return '';
  }

  /// Formats event date and time for card display:
  /// - When From and To date are the same: "start date, start time - end time"
  /// - When From and To date are different: "start date, start time - end date , end time"
  /// - Dates in dd/MM/yyyy with times preserved
  String get formattedDateTime {
    final startD = formatEventDate(fromDateStr ?? eventDateStr);
    final endD = formatEventDate(toDateStr ?? eventDateStr ?? fromDateStr);
    final startT = (fromTimeStr ?? '').trim();
    final endT = (toTimeStr ?? '').trim();

    final bool isSameDate = endD.isEmpty || startD == endD;

    if (isSameDate) {
      final StringBuffer timeBuf = StringBuffer();
      if (startT.isNotEmpty && endT.isNotEmpty) {
        timeBuf.write('$startT - $endT');
      } else if (startT.isNotEmpty) {
        timeBuf.write(startT);
      } else if (endT.isNotEmpty) {
        timeBuf.write(endT);
      }

      if (startD.isNotEmpty && timeBuf.isNotEmpty) {
        return '$startD, $timeBuf';
      } else if (startD.isNotEmpty) {
        return startD;
      } else {
        return timeBuf.toString();
      }
    } else {
      String startPart = startD;
      if (startT.isNotEmpty) {
        startPart = startD.isNotEmpty ? '$startD, $startT' : startT;
      }

      String endPart = endD;
      if (endT.isNotEmpty) {
        endPart = endD.isNotEmpty ? '$endD, $endT' : endT;
      }

      if (startPart.isNotEmpty && endPart.isNotEmpty) {
        return '$startPart - $endPart';
      } else if (startPart.isNotEmpty) {
        return startPart;
      } else {
        return endPart;
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Description'] = this.description;
    data['EventDate'] = this.eventDate;
    data['EventDateStr'] = this.eventDateStr;
    data['EventID'] = this.eventID;
    data['EventName'] = this.eventName;
    data['EventTypeCode'] = this.eventTypeCode;
    data['EventTypeID'] = this.eventTypeID;
    data['FromDate'] = this.fromDate;
    data['FromDateStr'] = this.fromDateStr;
    data['FromTimeStr'] = this.fromTimeStr;
    data['GeoUnitID'] = this.geoUnitID;
    data['GeoUnitName'] = this.geoUnitName;
    data['OwnerSwayamsevakID'] = this.ownerSwayamsevakID;
    data['OwnerSwayamsevakMobileNumber'] = this.ownerSwayamsevakMobileNumber;
    data['OwnerSwayamsevakName'] = this.ownerSwayamsevakName;
    data['PraantID'] = this.praantID;
    data['PreparationDetail'] = this.preparationDetail;
    data['ToDate'] = this.toDate;
    data['ToDateStr'] = this.toDateStr;
    data['ToTimeStr'] = this.toTimeStr;
    data['Venue'] = this.venue;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['apekshitCnt'] = this.apekshitCnt;
    data['presentCnt'] = this.presentCnt;
    data['absentCnt'] = this.absentCnt;
    data['halfCnt'] = this.halfCnt;
    data['notSureCnt'] = this.notSureCnt;
    data['noResponseCnt'] = this.noResponseCnt;
    data['uppresentCnt'] = this.uppresentCnt;
    data['upabscentCnt'] = this.upabscentCnt;
    data['uphalftimeCnt'] = this.uphalftimeCnt;
    data['upisneewCnt'] = this.upisneewCnt;
    data['pStatus'] = this.pStatus;
    data['aStatus'] = this.aStatus;
    data['isowneralsopresent'] = this.isowneralsopresent;
    data['isfuture'] = this.isfuture;
    data['isSharing'] = this.isSharing;
    data['isanya'] = this.isanya;
    data['reason'] = this.reason;
    data['areason'] = this.areason;
    data['ViewOnly'] = this.viewonly;
    data['viewattend'] = this.viewattend;
    data['enableattendence'] = this.enableattendence;
    data['DisplayMonthYear'] = this.displayMonthYear;
    data['MonthYear'] = this.monthYear;
    data['isowner'] = this.isowner;
    data['issharing'] = this.issharing;
    data['isapekshit'] = this.isapekshit;
    data['isnew'] = this.isnew;
    /*if (this.eventFiles != null) {
      data['EventFiles'] = this.eventFiles!.map((v) => v.toJson()).toList();
    }*/
    return data;
  }
}

class Datafiles {
  String? filepath;
  int? eventid;
  int? pkid;

  Datafiles({this.filepath, this.eventid, this.pkid});

  Datafiles.fromJson(Map<String, dynamic> json) {
    filepath = (json['filepath'] ?? json['filepathname'] ?? json['FilePath'] ?? json['filePath'])?.toString();
    final rawEventId = json['Eventid'] ?? json['EventID'] ?? json['eventid'] ?? json['eventID'];
    eventid = rawEventId is int ? rawEventId : int.tryParse('${rawEventId ?? ''}');
    final rawPkid = json['Pkid'] ?? json['pkid'] ?? json['PkId'] ?? json['MediaPkId'] ?? json['mediaPkId'];
    pkid = rawPkid is int ? rawPkid : int.tryParse('${rawPkid ?? ''}');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['filepath'] = filepath;
    data['Eventid'] = eventid;
    data['Pkid'] = pkid;
    return data;
  }
}
