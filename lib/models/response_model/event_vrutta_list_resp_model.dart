class EventVruttaNewRespModel {
  String? message;
  String? status;
  Eventdetail? eventdetail;
  Vruttadetail? vruttadetail;
  UpasthitApekshitcount? apekshitcount;
  UpasthitApekshitcount? upasitcount;
  List<NamesModel>? apekshitAbsent;
  List<NamesModel>? apekshitHalfpresent;
  List<NamesModel>? apekshitPresent;
  List<NamesModel>? apekshitNotSure;
  List<NamesModel>? apekshitnoResponse;
  List<NamesModel>? upasitAbsent;
  List<NamesModel>? upasitNew;
  List<NamesModel>? upasitHalfpresent;
  List<NamesModel>? upasitExpected;
  List<NamesModel>? totalUpasthitname;
  List<NamesModel>? upasitPresent;
  List<NamesModel>? upasitNotSure;
  List<NamesModel>? upasitnoResponse;

  EventVruttaNewRespModel(
      {this.message,
      this.status,
      this.apekshitAbsent,
      this.apekshitHalfpresent,
      this.apekshitPresent,
      this.apekshitNotSure,
      this.apekshitcount,
      this.apekshitnoResponse,
      this.eventdetail,
      this.upasitAbsent,
      this.upasitNew,
      this.upasitHalfpresent,
      this.upasitExpected,
      this.totalUpasthitname,
      this.upasitPresent,
      this.upasitNotSure,
      this.upasitcount,
      this.upasitnoResponse,
      this.vruttadetail});

  EventVruttaNewRespModel.fromJson(Map<String, dynamic> json) {
    message = json['Message'];
    status = json['Status'];
    if (json['apekshitAbsent'] != null) {
      apekshitAbsent = <NamesModel>[];
      json['apekshitAbsent'].forEach((v) {
        apekshitAbsent!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['apekshitHalfpresent'] != null) {
      apekshitHalfpresent = <NamesModel>[];
      json['apekshitHalfpresent'].forEach((v) {
        apekshitHalfpresent!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['apekshitPresent'] != null) {
      apekshitPresent = <NamesModel>[];
      json['apekshitPresent'].forEach((v) {
        apekshitPresent!.add(new NamesModel.fromJson(v));
      });
    }
    final rawApekshitNotSure = json['apekshitNotSure'] ?? json['apekshitnotintrested'] ?? json['apekshitNotsure'] ?? json['apekshitnotSure'] ?? json['apekshitnotsure'];
    if (rawApekshitNotSure != null && rawApekshitNotSure is List) {
      apekshitNotSure = <NamesModel>[];
      for (final v in rawApekshitNotSure) {
        apekshitNotSure!.add(new NamesModel.fromJson(v));
      }
    }
    apekshitcount = json['apekshitcount'] != null ? new UpasthitApekshitcount.fromJson(json['apekshitcount']) : null;
    if (json['apekshitnoResponse'] != null) {
      apekshitnoResponse = <NamesModel>[];
      json['apekshitnoResponse'].forEach((v) {
        apekshitnoResponse!.add(new NamesModel.fromJson(v));
      });
    }
    eventdetail = json['eventdetail'] != null ? new Eventdetail.fromJson(json['eventdetail']) : null;
    if (json['upasitAbsent'] != null) {
      upasitAbsent = <NamesModel>[];
      json['upasitAbsent'].forEach((v) {
        upasitAbsent!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['upasitNew'] != null) {
      upasitNew = <NamesModel>[];
      json['upasitNew'].forEach((v) {
        upasitNew!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['upasitHalfpresent'] != null) {
      upasitHalfpresent = <NamesModel>[];
      json['upasitHalfpresent'].forEach((v) {
        upasitHalfpresent!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['upasitPresent'] != null) {
      upasitPresent = <NamesModel>[];
      json['upasitPresent'].forEach((v) {
        upasitPresent!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['upasitExpected'] != null) {
      upasitExpected = <NamesModel>[];
      json['upasitExpected'].forEach((v) {
        upasitExpected!.add(new NamesModel.fromJson(v));
      });
    }
    if (json['totalUpasthitname'] != null) {
      totalUpasthitname = <NamesModel>[];
      json['totalUpasthitname'].forEach((v) {
        totalUpasthitname!.add(new NamesModel.fromJson(v));
      });
    }
    final rawUpasitNotSure = json['upasitNotSure'] ?? json['upasitnotintrested'] ?? json['upasitNotsure'] ?? json['upasitnotSure'] ?? json['upasitnotsure'];
    if (rawUpasitNotSure != null && rawUpasitNotSure is List) {
      upasitNotSure = <NamesModel>[];
      for (final v in rawUpasitNotSure) {
        upasitNotSure!.add(new NamesModel.fromJson(v));
      }
    }
    upasitcount = json['upasitcount'] != null ? new UpasthitApekshitcount.fromJson(json['upasitcount']) : null;
    if (json['upasitnoResponse'] != null) {
      upasitnoResponse = <NamesModel>[];
      json['upasitnoResponse'].forEach((v) {
        upasitnoResponse!.add(new NamesModel.fromJson(v));
      });
    }
    vruttadetail = json['vruttadetail'] != null ? new Vruttadetail.fromJson(json['vruttadetail']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Message'] = this.message;
    data['Status'] = this.status;
    if (this.apekshitAbsent != null) {
      data['apekshitAbsent'] = this.apekshitAbsent!.map((v) => v.toJson()).toList();
    }
    if (this.apekshitHalfpresent != null) {
      data['apekshitHalfpresent'] = this.apekshitHalfpresent!.map((v) => v.toJson()).toList();
    }
    if (this.apekshitPresent != null) {
      data['apekshitPresent'] = this.apekshitPresent!.map((v) => v.toJson()).toList();
    }
    if (this.apekshitNotSure != null) {
      data['apekshitnotintrested'] = this.apekshitNotSure!.map((v) => v.toJson()).toList();
    }
    if (this.apekshitcount != null) {
      data['apekshitcount'] = this.apekshitcount!.toJson();
    }
    if (this.apekshitnoResponse != null) {
      data['apekshitnoResponse'] = this.apekshitnoResponse!.map((v) => v.toJson()).toList();
    }
    if (this.eventdetail != null) {
      data['eventdetail'] = this.eventdetail!.toJson();
    }
    if (this.upasitAbsent != null) {
      data['upasitAbsent'] = this.upasitAbsent!.map((v) => v.toJson()).toList();
    }
    if (this.upasitNew != null) {
      data['upasitNew'] = this.upasitNew!.map((v) => v.toJson()).toList();
    }
    if (this.upasitHalfpresent != null) {
      data['upasitHalfpresent'] = this.upasitHalfpresent!.map((v) => v.toJson()).toList();
    }
    if (this.upasitPresent != null) {
      data['upasitPresent'] = this.upasitPresent!.map((v) => v.toJson()).toList();
    }
    if (this.upasitExpected != null) {
      data['upasitExpected'] = this.upasitExpected!.map((v) => v.toJson()).toList();
    }
    if (this.totalUpasthitname != null) {
      data['totalUpasthitname'] = this.totalUpasthitname!.map((v) => v.toJson()).toList();
    }
    if (this.upasitNotSure != null) {
      data['upasitnotintrested'] = this.upasitNotSure!.map((v) => v.toJson()).toList();
    }
    if (this.upasitcount != null) {
      data['upasitcount'] = this.upasitcount!.toJson();
    }
    if (this.upasitnoResponse != null) {
      data['upasitnoResponse'] = this.upasitnoResponse!.map((v) => v.toJson()).toList();
    }
    if (this.vruttadetail != null) {
      data['vruttadetail'] = this.vruttadetail!.toJson();
    }
    return data;
  }
}

class NamesModel {
  int? expectedIsPresent;
  String? fullName;
  String? mobileNumber;
  int? swayamsevakID;
  String? dname;
  String? reason;

  NamesModel({this.expectedIsPresent, this.fullName, this.mobileNumber, this.swayamsevakID, this.dname, this.reason});

  NamesModel.fromJson(Map<String, dynamic> json) {
    expectedIsPresent = json['ExpectedIsPresent'];
    fullName = json['FullName'];
    mobileNumber = json['MobileNumber'];
    swayamsevakID = json['SwayamsevakID'];
    dname = json['dname'];
    reason = json['reason'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ExpectedIsPresent'] = this.expectedIsPresent;
    data['FullName'] = this.fullName;
    data['MobileNumber'] = this.mobileNumber;
    data['SwayamsevakID'] = this.swayamsevakID;
    data['dname'] = this.dname;
    data['reason'] = this.reason;
    return data;
  }
}

class UpasthitApekshitcount {
  int? isUpasthit;
  int? noResponseCnt;
  int? totalAbsentCnt;
  int? totalExpected;
  int? totalUpasthitCnt;
  int? totalHalfpresentCnt;
  int? totalPresentCnt;
  int? totalNotSureCnt;
  int? totalNewJoinedCnt;

  UpasthitApekshitcount(
      {this.isUpasthit,
      this.noResponseCnt,
      this.totalAbsentCnt,
      this.totalExpected,
      this.totalUpasthitCnt,
      this.totalHalfpresentCnt,
      this.totalPresentCnt,
      this.totalNotSureCnt,
      this.totalNewJoinedCnt});

  UpasthitApekshitcount.fromJson(Map<String, dynamic> json) {
    isUpasthit = json['isUpasthit'];
    noResponseCnt = json['noResponseCnt'];
    totalAbsentCnt = json['totalAbsentCnt'];
    totalExpected = json['totalExpected'];
    totalUpasthitCnt = json['totalUpasthitCnt'];
    totalHalfpresentCnt = json['totalHalfpresentCnt'];
    totalPresentCnt = json['totalPresentCnt'];
    totalNewJoinedCnt = json['totalNewJoinedCnt'];
    final rawNotSureCnt = json['totalNotSureCnt'] ?? json['totalnotintrestedCnt'] ?? json['totalNotsureCnt'] ?? json['notSureCnt'] ?? json['notsureCnt'];
    totalNotSureCnt = rawNotSureCnt is int ? rawNotSureCnt : (rawNotSureCnt != null ? int.tryParse('$rawNotSureCnt') : null);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isUpasthit'] = this.isUpasthit;
    data['noResponseCnt'] = this.noResponseCnt;
    data['totalAbsentCnt'] = this.totalAbsentCnt;
    data['totalExpected'] = this.totalExpected;
    data['totalUpasthitCnt'] = this.totalUpasthitCnt;
    data['totalHalfpresentCnt'] = this.totalHalfpresentCnt;
    data['totalPresentCnt'] = this.totalPresentCnt;
    data['totalnotintrestedCnt'] = this.totalNotSureCnt;
    data['totalNewJoinedCnt'] = this.totalNewJoinedCnt;
    return data;
  }
}

class Eventdetail {
  String? description;
  int? eventID;
  String? eventName;
  String? eventType;
  String? fromDate;
  String? fromTimeStr;
  int? ownerSwayamsevakID;
  String? ownerSwayamsevakMobileNumber;
  String? ownerSwayamsevakName;
  int? praantID;
  String? preparationDetail;
  String? toDate;
  String? toTimeStr;
  String? trail;
  String? venue;
  String? lat;
  String? lng;
  String? eventdate;

  Eventdetail(
      {this.description,
      this.eventID,
      this.eventName,
      this.eventType,
      this.fromDate,
      this.fromTimeStr,
      this.ownerSwayamsevakID,
      this.ownerSwayamsevakMobileNumber,
      this.ownerSwayamsevakName,
      this.praantID,
      this.preparationDetail,
      this.toDate,
      this.toTimeStr,
      this.trail,
      this.eventdate,
      this.venue,
      this.lat,
      this.lng});

  Eventdetail.fromJson(Map<String, dynamic> json) {
    description = json['Description'];
    eventID = json['EventID'];
    eventName = json['EventName'];
    eventType = json['EventType'];
    fromDate = json['FromDate'];
    fromTimeStr = json['FromTimeStr'];
    ownerSwayamsevakID = json['OwnerSwayamsevakID'];
    ownerSwayamsevakMobileNumber = json['OwnerSwayamsevakMobileNumber'];
    ownerSwayamsevakName = json['OwnerSwayamsevakName'];
    praantID = json['PraantID'];
    preparationDetail = json['PreparationDetail'];
    toDate = json['ToDate'];
    toTimeStr = json['ToTimeStr'];
    trail = json['Trail'];
    venue = json['Venue'];
    lat = (json['lat'] ?? json['Lat'])?.toString();
    lng = (json['lng'] ?? json['Lng'])?.toString();
    eventdate = json['eventdate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Description'] = this.description;
    data['EventID'] = this.eventID;
    data['EventName'] = this.eventName;
    data['EventType'] = this.eventType;
    data['FromDate'] = this.fromDate;
    data['FromTimeStr'] = this.fromTimeStr;
    data['OwnerSwayamsevakID'] = this.ownerSwayamsevakID;
    data['OwnerSwayamsevakMobileNumber'] = this.ownerSwayamsevakMobileNumber;
    data['OwnerSwayamsevakName'] = this.ownerSwayamsevakName;
    data['PraantID'] = this.praantID;
    data['PreparationDetail'] = this.preparationDetail;
    data['ToDate'] = this.toDate;
    data['ToTimeStr'] = this.toTimeStr;
    data['Trail'] = this.trail;
    data['Venue'] = this.venue;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['eventdate'] = this.eventdate;
    return data;
  }
}

class MediaFiles {
  int? pkid;
  String? filepathname;

  MediaFiles({this.pkid, this.filepathname});

  factory MediaFiles.fromJson(Map<String, dynamic> json) {
    return MediaFiles(
      pkid: int.tryParse((json['pkid'] ?? json['pkID'] ?? json['MediaPkId'] ?? json['mediaPkId'] ?? json['MediaID'] ?? json['mediaID'] ?? json['id'])?.toString() ?? ''),
      filepathname: json['filepathname'] ?? json['filepath'] ?? json['filePathName'] ?? json['filePath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pkid'] = pkid;
    data['filepathname'] = filepathname;
    return data;
  }
}

class Vruttadetail {
  List<MediaFiles>? filepath;
  String? mahiti;

  Vruttadetail({this.filepath, this.mahiti});

  /// Backward compatibility helper if any code needs the first filepath string
  String? get singleFilePath => (filepath != null && filepath!.isNotEmpty) ? filepath!.first.filepathname : null;

  Vruttadetail.fromJson(Map<String, dynamic> json) {
    mahiti = json['mahiti'];

    final rawMedia = json['filepath'] ?? json['MediaFiles'] ?? json['mediafiles'];
    if (rawMedia is List) {
      filepath = rawMedia.map((v) {
        if (v is Map<String, dynamic>) {
          return MediaFiles.fromJson(v);
        } else if (v is String) {
          return MediaFiles(pkid: 0, filepathname: v);
        }
        return MediaFiles.fromJson(Map<String, dynamic>.from(v));
      }).toList();
    } else if (rawMedia is String && rawMedia.trim().isNotEmpty) {
      filepath = [MediaFiles(pkid: 0, filepathname: rawMedia)];
    } else {
      filepath = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (filepath != null) {
      data['filepath'] = filepath!.map((v) => v.toJson()).toList();
    }
    data['mahiti'] = mahiti;
    return data;
  }
}

/*
class EventVruttaListRespModel {
  List<EventVruttaModel>? listEventVrutta;
  String? message;
  String? status;

  EventVruttaListRespModel({this.listEventVrutta, this.message, this.status});

  EventVruttaListRespModel.fromJson(Map<String, dynamic> json) {
    if (json['ListEventVrutta'] != null) {
      listEventVrutta = <EventVruttaModel>[];
      json['ListEventVrutta'].forEach((v) {
        listEventVrutta!.add(new EventVruttaModel.fromJson(v));
      });
    }
    message = json['Message'];
    status = json['Status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.listEventVrutta != null) {
      data['ListEventVrutta'] = this.listEventVrutta!.map((v) => v.toJson()).toList();
    }
    data['Message'] = this.message;
    data['Status'] = this.status;
    return data;
  }
}

class EventVruttaModel {
  String? binduTitle;
  String? eventDateStr;
  int? eventID;
  String? eventName;
  int? eventVruttaID;
  int? praantID;
  String? vruttaDetail;

  EventVruttaModel({this.binduTitle, this.eventDateStr, this.eventID, this.eventName, this.eventVruttaID, this.praantID, this.vruttaDetail});

  EventVruttaModel.fromJson(Map<String, dynamic> json) {
    binduTitle = json['BinduTitle'];
    eventDateStr = json['EventDateStr'];
    eventID = json['EventID'];
    eventName = json['EventName'];
    eventVruttaID = json['EventVruttaID'];
    praantID = json['PraantID'];
    vruttaDetail = json['VruttaDetail'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['BinduTitle'] = this.binduTitle;
    data['EventDateStr'] = this.eventDateStr;
    data['EventID'] = this.eventID;
    data['EventName'] = this.eventName;
    data['EventVruttaID'] = this.eventVruttaID;
    data['PraantID'] = this.praantID;
    data['VruttaDetail'] = this.vruttaDetail;
    return data;
  }
}
*/
