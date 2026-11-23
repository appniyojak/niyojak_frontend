class EvenMasterRespModel {
  List<EventMaster>? listEventMaster;
  String? message;
  String? status;

  EvenMasterRespModel({this.listEventMaster, this.message, this.status});

  EvenMasterRespModel.fromJson(Map<String, dynamic> json) {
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
  int? apekshitCnt;
  int? presentCnt;
  int? absentCnt;
  int? halfCnt;
  int? notSureCnt;
  int? pStatus;
  int? aStatus;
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

  EventMaster(
      {this.description,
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
      this.apekshitCnt,
      this.presentCnt,
      this.absentCnt,
      this.halfCnt,
      this.notSureCnt,
      this.pStatus,
      this.aStatus,
      this.isfuture,
      this.isSharing,
      this.isanya,
      this.reason,
      this.areason,
      this.enableattendence,
      this.viewonly,
      this.viewattend,
      this.displayMonthYear,
      this.monthYear});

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
    apekshitCnt = json['apekshitCnt'] is int ? json['apekshitCnt'] : int.tryParse('${json['apekshitCnt'] ?? ''}');
    presentCnt = json['presentCnt'] is int ? json['presentCnt'] : int.tryParse('${json['presentCnt'] ?? ''}');
    absentCnt = json['absentCnt'] is int ? json['absentCnt'] : int.tryParse('${json['absentCnt'] ?? ''}');
    halfCnt = json['halfCnt'] is int ? json['halfCnt'] : int.tryParse('${json['halfCnt'] ?? json['halfpresentCnt'] ?? json['totalHalfpresentCnt'] ?? json['HalfCnt']}');
    final rawNotSureCnt = json['notSureCnt'] ?? json['notsureCnt'] ?? json['totalNotSureCnt'] ?? json['totalNotsureCnt'] ?? json['notSureCount'] ?? json['notsureCount'] ?? json['NotSureCnt'] ?? json['NotsureCnt'];
    notSureCnt = rawNotSureCnt is int ? rawNotSureCnt : (rawNotSureCnt != null ? int.tryParse('$rawNotSureCnt') : null);
    pStatus = json['pStatus'];
    aStatus = json['aStatus'];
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
    data['apekshitCnt'] = this.apekshitCnt;
    data['presentCnt'] = this.presentCnt;
    data['absentCnt'] = this.absentCnt;
    data['halfCnt'] = this.halfCnt;
    data['notSureCnt'] = this.notSureCnt;
    data['pStatus'] = this.pStatus;
    data['aStatus'] = this.aStatus;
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
    return data;
  }
}
