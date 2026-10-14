class ShaakhaaVistarVruttaRespModel {
  String? status;
  String? message;
  VistaarVrutta? vrutta;

  ShaakhaaVistarVruttaRespModel({this.status, this.message, this.vrutta});

  ShaakhaaVistarVruttaRespModel.fromJson(Map<String, dynamic> json) {
    status = json['Status'];
    message = json['Message'];
    vrutta = json['Vrutta'] != null ? new VistaarVrutta.fromJson(json['Vrutta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Status'] = this.status;
    data['Message'] = this.message;
    if (this.vrutta != null) {
      data['Vrutta'] = this.vrutta!.toJson();
    }
    return data;
  }
}

class VistaarVrutta {
  int? shaakhaaVruttaID;
  int? pkid;
  int? praantID;
  int? shaakhaaID;
  String? shaakhaaName;
  String? vruttaDate;
  String? vruttaDateStr;
  int? shishuCount;
  int? newShishuCount;
  int? baalVidyaarthiCount;
  int? newBaalVidyaarthiCount;
  int? tarunVidyaarthiCount;
  int? newTarunVidyaarthiCount;
  int? tarunVyavasaayeeCount;
  int? newTarunVyavasaayeeCount;
  int? proudhaVyavasaayeeCount;
  int? newProudhaVyavasaayeeCount;
  int? matruskatiCount;
  int? newmatruskatiCount;
  int? totalCount;
  int? newtotalCount;
  int? abhyaagatCount;
  bool? isOptionalShaaririk;
  bool? isOptionalOther;
  String? remark;
  bool? isDoneDeepBreathing;
  bool? isDoneDandaPrahaar;
  bool? isDoneSooryaNamaskaar;
  bool? isDoneSanchalanAbhyaas;
  bool? isDoneSaanghikGeet;
  bool? isDoneAmrutaVachan;
  bool? isDoneSubhaashit;
  int? boudhikDaysId;
  String? sewaDaysId;
  bool? isDoneUrdhvapad;
  bool? isDoneBoodhKatha;
  bool? isDoneBoudhikDays;
  bool? isDoneSewaDays;
  String? anyaBoudhikDays;
  int? pravasiKaryakartaCount;
  int? anyaPravasiKaryakartaCount;

  //FOR DB
  int? uniqueKey;
  String? tablename;
  int? isdraft;

  VistaarVrutta(
      {this.shaakhaaVruttaID,
      this.pkid,
      this.praantID,
      this.shaakhaaID,
      this.shaakhaaName,
      this.vruttaDate,
      this.vruttaDateStr,
      this.shishuCount,
      this.newShishuCount,
      this.baalVidyaarthiCount,
      this.newBaalVidyaarthiCount,
      this.tarunVidyaarthiCount,
      this.newTarunVidyaarthiCount,
      this.tarunVyavasaayeeCount,
      this.newTarunVyavasaayeeCount,
      this.proudhaVyavasaayeeCount,
      this.newProudhaVyavasaayeeCount,
      this.matruskatiCount,
      this.newmatruskatiCount,
      this.totalCount,
      this.newtotalCount,
      this.abhyaagatCount,
      this.isOptionalShaaririk,
      this.isOptionalOther,
      this.remark,
      this.isDoneDeepBreathing,
      this.isDoneDandaPrahaar,
      this.isDoneSooryaNamaskaar,
      this.isDoneSanchalanAbhyaas,
      this.isDoneSaanghikGeet,
      this.isDoneAmrutaVachan,
      this.isDoneSubhaashit,
      this.boudhikDaysId,
      this.sewaDaysId,
      this.isDoneUrdhvapad,
      this.isDoneBoodhKatha,
      this.isDoneBoudhikDays,
      this.isDoneSewaDays,
      this.anyaBoudhikDays,
      this.pravasiKaryakartaCount,
      this.anyaPravasiKaryakartaCount,
      this.uniqueKey,
      this.tablename,
      this.isdraft});

  VistaarVrutta.fromJson(Map<String, dynamic> json) {
    shaakhaaVruttaID = json['ShaakhaaVruttaID'];
    pkid = json['pkid'];
    praantID = json['PraantID'];
    shaakhaaID = json['ShaakhaaID'];
    shaakhaaName = json['ShaakhaaName'];
    vruttaDate = json['VruttaDate'];
    vruttaDateStr = json['VruttaDateStr'];
    shishuCount = json["ShishuCount"] is int ? json["ShishuCount"] : int.tryParse(json["ShishuCount"]?.toString() ?? '');
    newShishuCount = json["NewShishuCount"] is int ? json["NewShishuCount"] : int.tryParse(json["NewShishuCount"]?.toString() ?? '');
    baalVidyaarthiCount = json["BaalVidyaarthiCount"] is int ? json["BaalVidyaarthiCount"] : int.tryParse(json["BaalVidyaarthiCount"]?.toString() ?? '');
    newBaalVidyaarthiCount = json["NewBaalVidyaarthiCount"] is int ? json["NewBaalVidyaarthiCount"] : int.tryParse(json["NewBaalVidyaarthiCount"]?.toString() ?? '');
    tarunVidyaarthiCount = json["TarunVidyaarthiCount"] is int ? json["TarunVidyaarthiCount"] : int.tryParse(json["TarunVidyaarthiCount"]?.toString() ?? '');
    newTarunVidyaarthiCount = json["NewTarunVidyaarthiCount"] is int ? json["NewTarunVidyaarthiCount"] : int.tryParse(json["NewTarunVidyaarthiCount"]?.toString() ?? '');
    tarunVyavasaayeeCount = json["TarunVyavasaayeeCount"] is int ? json["TarunVyavasaayeeCount"] : int.tryParse(json["TarunVyavasaayeeCount"]?.toString() ?? '');
    newTarunVyavasaayeeCount = json["NewTarunVyavasaayeeCount"] is int ? json["NewTarunVyavasaayeeCount"] : int.tryParse(json["NewTarunVyavasaayeeCount"]?.toString() ?? '');
    proudhaVyavasaayeeCount = json["ProudhaVyavasaayeeCount"] is int ? json["ProudhaVyavasaayeeCount"] : int.tryParse(json["ProudhaVyavasaayeeCount"]?.toString() ?? '');
    newProudhaVyavasaayeeCount = json["NewProudhaVyavasaayeeCount"] is int ? json["NewProudhaVyavasaayeeCount"] : int.tryParse(json["NewProudhaVyavasaayeeCount"]?.toString() ?? '');
    matruskatiCount = (json["matruskatiCount"] ?? json["MatruskatiCountCount"]) is int
        ? (json["matruskatiCount"] ?? json["MatruskatiCountCount"])
        : int.tryParse((json["matruskatiCount"] ?? json["MatruskatiCountCount"])?.toString() ?? '');
    newmatruskatiCount = (json["newmatruskatiCount"] ?? json["NewMatruskatiCountCount"]) is int
        ? (json["newmatruskatiCount"] ?? json["NewMatruskatiCountCount"])
        : int.tryParse((json["newmatruskatiCount"] ?? json["NewMatruskatiCountCount"])?.toString() ?? '');
    totalCount = json['totalCount'] is int ? json["totalCount"] : int.tryParse(json["totalCount"]?.toString() ?? '');
    newtotalCount = json['newtotalCount'] is int ? json["newtotalCount"] : int.tryParse(json["newtotalCount"]?.toString() ?? '');
    abhyaagatCount = json['AbhyaagatCount'] is int ? json["newtotalCount"] : int.tryParse(json["newtotalCount"]?.toString() ?? '');
    isOptionalShaaririk = json['IsOptionalShaaririk'] == 1 || json['IsOptionalShaaririk'] == true;
    isOptionalOther = json['IsOptionalOther'] == 1 || json['IsOptionalOther'] == true;
    remark = json['Remark'];
    isDoneDeepBreathing = json['IsDoneDeepBreathing'] == 1 || json['IsDoneDeepBreathing'] == true;
    isDoneDandaPrahaar = json['IsDoneDandaPrahaar'] == 1 || json['IsDoneDandaPrahaar'] == true;
    isDoneSooryaNamaskaar = json['IsDoneSooryaNamaskaar'] == 1 || json['IsDoneSooryaNamaskaar'] == true;
    isDoneSanchalanAbhyaas = json['IsDoneSanchalanAbhyaas'] == 1 || json['IsDoneSanchalanAbhyaas'] == true;
    isDoneSaanghikGeet = json['IsDoneSaanghikGeet'] == 1 || json['IsDoneSaanghikGeet'] == true;
    isDoneAmrutaVachan = json['IsDoneAmrutaVachan'] == 1 || json['IsDoneAmrutaVachan'] == true;
    isDoneSubhaashit = json['IsDoneSubhaashit'] == 1 || json['IsDoneSubhaashit'] == true;
    boudhikDaysId = json['BoudhikDaysId'] is int ? json["BoudhikDaysId"] : int.tryParse(json["BoudhikDaysId"]?.toString() ?? '');
    sewaDaysId = json['SewaDaysId'];
    isDoneUrdhvapad = json['IsDoneUrdhvapad'] == 1 || json['IsDoneUrdhvapad'] == true;
    isDoneBoodhKatha = json['IsDoneBoodhKatha'] == 1 || json['IsDoneBoodhKatha'] == true;
    isDoneBoudhikDays = json['IsDoneBoudhikDays'] == 1 || json['IsDoneBoudhikDays'] == true;
    isDoneSewaDays = json['IsDoneSewaDays'] == 1 || json['IsDoneSewaDays'] == true;
    anyaBoudhikDays = json['AnyaBoudhikDays'];
    pravasiKaryakartaCount = json['PravasiKaryakartaCount'] is int ? json["PravasiKaryakartaCount"] : int.tryParse(json["PravasiKaryakartaCount"]?.toString() ?? '');
    anyaPravasiKaryakartaCount = json['AnyaPravasiKaryakartaCount'] is int ? json["AnyaPravasiKaryakartaCount"] : int.tryParse(json["AnyaPravasiKaryakartaCount"]?.toString() ?? '');
    uniqueKey = json['UniqueKey'];
    tablename = json['tablename'];
    isdraft = json['isdraft'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ShaakhaaVruttaID'] = this.shaakhaaVruttaID;
    data['pkid'] = this.pkid;
    data['PraantID'] = this.praantID;
    data['ShaakhaaID'] = this.shaakhaaID;
    data['ShaakhaaName'] = this.shaakhaaName;
    data['VruttaDate'] = this.vruttaDate;
    data['VruttaDateStr'] = this.vruttaDateStr;
    data['ShishuCount'] = this.shishuCount;
    data['NewShishuCount'] = this.newShishuCount;
    data['BaalVidyaarthiCount'] = this.baalVidyaarthiCount;
    data['NewBaalVidyaarthiCount'] = this.newBaalVidyaarthiCount;
    data['TarunVidyaarthiCount'] = this.tarunVidyaarthiCount;
    data['NewTarunVidyaarthiCount'] = this.newTarunVidyaarthiCount;
    data['TarunVyavasaayeeCount'] = this.tarunVyavasaayeeCount;
    data['NewTarunVyavasaayeeCount'] = this.newTarunVyavasaayeeCount;
    data['ProudhaVyavasaayeeCount'] = this.proudhaVyavasaayeeCount;
    data['NewProudhaVyavasaayeeCount'] = this.newProudhaVyavasaayeeCount;
    data['matruskatiCount'] = this.matruskatiCount;
    data['newmatruskatiCount'] = this.newmatruskatiCount;
    data['totalCount'] = this.totalCount;
    data['newtotalCount'] = this.newtotalCount;
    data['AbhyaagatCount'] = this.abhyaagatCount;
    data['IsOptionalShaaririk'] = this.isOptionalShaaririk;
    data['IsOptionalOther'] = this.isOptionalOther;
    data['Remark'] = this.remark;
    data['IsDoneDeepBreathing'] = this.isDoneDeepBreathing;
    data['IsDoneDandaPrahaar'] = this.isDoneDandaPrahaar;
    data['IsDoneSooryaNamaskaar'] = this.isDoneSooryaNamaskaar;
    data['IsDoneSanchalanAbhyaas'] = this.isDoneSanchalanAbhyaas;
    data['IsDoneSaanghikGeet'] = this.isDoneSaanghikGeet;
    data['IsDoneAmrutaVachan'] = this.isDoneAmrutaVachan;
    data['IsDoneSubhaashit'] = this.isDoneSubhaashit;
    data['BoudhikDaysId'] = this.boudhikDaysId;
    data['SewaDaysId'] = this.sewaDaysId;
    data['IsDoneUrdhvapad'] = this.isDoneUrdhvapad;
    data['IsDoneBoodhKatha'] = this.isDoneBoodhKatha;
    data['IsDoneBoudhikDays'] = this.isDoneBoudhikDays;
    data['IsDoneSewaDays'] = this.isDoneSewaDays;
    data['AnyaBoudhikDays'] = this.anyaBoudhikDays;
    data['PravasiKaryakartaCount'] = this.pravasiKaryakartaCount;
    data['AnyaPravasiKaryakartaCount'] = this.anyaPravasiKaryakartaCount;
    data['UniqueKey'] = this.uniqueKey;
    data['tablename'] = this.tablename;
    data['isdraft'] = this.isdraft;
    return data;
  }
}
