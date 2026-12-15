import 'get_vasti_data_by_id_model.dart';

class SearchSajjanAnyaRespModel {
  String? status;
  String? message;
  List<Vastisarsajjanshakti>? sajjanlist;
  List<VastisarAnyaprabhavilokam>? annyalist;
  Vastisarsajjanshakti? sajjan;
  VastisarAnyaprabhavilokam? annya;

  SearchSajjanAnyaRespModel({this.status, this.message, this.sajjanlist, this.annyalist, this.sajjan, this.annya});

  SearchSajjanAnyaRespModel.fromJson(Map<String, dynamic> json) {
    status = json['Status'];
    message = json['Message'];
    if (json['sajjanlist'] != null) {
      sajjanlist = <Vastisarsajjanshakti>[];
      json['sajjanlist'].forEach((v) {
        sajjanlist!.add(new Vastisarsajjanshakti.fromJson(v));
      });
    }
    if (json['annyalist'] != null) {
      annyalist = <VastisarAnyaprabhavilokam>[];
      json['annyalist'].forEach((v) {
        annyalist!.add(new VastisarAnyaprabhavilokam.fromJson(v));
      });
    }
    sajjan = json['sajjan'] != null ? new Vastisarsajjanshakti.fromJson(json['sajjan']) : null;
    annya = json['annya'] != null ? new VastisarAnyaprabhavilokam.fromJson(json['annya']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Status'] = this.status;
    data['Message'] = this.message;
    if (this.sajjanlist != null) {
      data['sajjanlist'] = this.sajjanlist!.map((v) => v.toJson()).toList();
    }
    if (this.annyalist != null) {
      data['annyalist'] = this.annyalist!.map((v) => v.toJson()).toList();
    }
    if (this.sajjan != null) {
      data['sajjan'] = this.sajjan!.toJson();
    }
    if (this.annya != null) {
      data['annya'] = this.annya!.toJson();
    }
    return data;
  }
}

/*class Sajjanlist {
  int? pkid;
  int? vastiid;
  String? name;
  String? address;
  String? doorabhaash;
  int? shreneeid;
  int? samparksthitiid;
  int? prabhaavkshetrid;
  String? samparkasutranava;
  int? isactive;
  String? sanstheCheNaav;
  String? sansthechaKuthalaPadavar;
  int? visheshId;
  String? samparkasutraMobileNumber;
  int? isfemale;
  String? selectedName;
  String? selectedName1;
  String? selectedName2;
  String? selectedName3;
  String? vastigram;
  String? mandal;
  String? upnagar;
  String? nagar;
  String? bhaag;
  String? vibhag;
  String? mahanagar;

  Sajjanlist(
      {this.pkid,
      this.vastiid,
      this.name,
      this.address,
      this.doorabhaash,
      this.shreneeid,
      this.samparksthitiid,
      this.prabhaavkshetrid,
      this.samparkasutranava,
      this.isactive,
      this.sanstheCheNaav,
      this.sansthechaKuthalaPadavar,
      this.visheshId,
      this.samparkasutraMobileNumber,
      this.isfemale,
      this.selectedName,
      this.selectedName1,
      this.selectedName2,
      this.selectedName3,
      this.vastigram,
      this.mandal,
      this.upnagar,
      this.nagar,
      this.bhaag,
      this.vibhag,
      this.mahanagar});

  Sajjanlist.fromJson(Map<String, dynamic> json) {
    pkid = json['pkid'];
    vastiid = json['vastiid'];
    name = json['name'];
    address = json['address'];
    doorabhaash = json['doorabhaash'];
    shreneeid = json['shreneeid'];
    samparksthitiid = json['samparksthitiid'];
    prabhaavkshetrid = json['prabhaavkshetrid'];
    samparkasutranava = json['Samparkasutranava'];
    isactive = json['isactive'];
    sanstheCheNaav = json['sanstheCheNaav'];
    sansthechaKuthalaPadavar = json['sansthechaKuthalaPadavar'];
    visheshId = json['visheshId'];
    samparkasutraMobileNumber = json['samparkasutraMobileNumber'];
    isfemale = json['isfemale'];
    selectedName = json['selectedName'];
    selectedName1 = json['selectedName1'];
    selectedName2 = json['selectedName2'];
    selectedName3 = json['selectedName3'];
    vastigram = json['vastigram'];
    mandal = json['mandal'];
    upnagar = json['upnagar'];
    nagar = json['nagar'];
    bhaag = json['bhaag'];
    vibhag = json['vibhag'];
    mahanagar = json['mahanagar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pkid'] = this.pkid;
    data['vastiid'] = this.vastiid;
    data['name'] = this.name;
    data['address'] = this.address;
    data['doorabhaash'] = this.doorabhaash;
    data['shreneeid'] = this.shreneeid;
    data['samparksthitiid'] = this.samparksthitiid;
    data['prabhaavkshetrid'] = this.prabhaavkshetrid;
    data['Samparkasutranava'] = this.samparkasutranava;
    data['isactive'] = this.isactive;
    data['sanstheCheNaav'] = this.sanstheCheNaav;
    data['sansthechaKuthalaPadavar'] = this.sansthechaKuthalaPadavar;
    data['visheshId'] = this.visheshId;
    data['samparkasutraMobileNumber'] = this.samparkasutraMobileNumber;
    data['isfemale'] = this.isfemale;
    data['selectedName'] = this.selectedName;
    data['selectedName1'] = this.selectedName1;
    data['selectedName2'] = this.selectedName2;
    data['selectedName3'] = this.selectedName3;
    data['vastigram'] = this.vastigram;
    data['mandal'] = this.mandal;
    data['upnagar'] = this.upnagar;
    data['nagar'] = this.nagar;
    data['bhaag'] = this.bhaag;
    data['vibhag'] = this.vibhag;
    data['mahanagar'] = this.mahanagar;
    return data;
  }
}

class Annyalist {
  int? pkid;
  int? vastiid;
  String? name;
  String? address;
  String? doorabhaash;
  int? shreneeid;
  int? upshreneeid;
  int? upshreneeid2;
  int? visheshid;
  int? prabhaavkshetrid;
  String? anyavisesamahiti;
  int? samparksthitiid;
  String? samparkasutranav;
  int? isfemale;
  String? otherupshrenee;
  String? otherupshrenee2;
  String? othervishesh;
  String? samparkaSutraDoorbhash;
  String? selectedName;
  String? selectedName1;
  String? selectedName2;
  String? selectedName3;
  String? selectedName4;
  String? selectedName5;
  int? isactive;
  String? vastigram;
  String? mandal;
  String? upnagar;
  String? nagar;
  String? bhaag;
  String? vibhag;
  String? mahanagar;

  Annyalist(
      {this.pkid,
      this.vastiid,
      this.name,
      this.address,
      this.doorabhaash,
      this.shreneeid,
      this.upshreneeid,
      this.upshreneeid2,
      this.visheshid,
      this.prabhaavkshetrid,
      this.anyavisesamahiti,
      this.samparksthitiid,
      this.samparkasutranav,
      this.isfemale,
      this.otherupshrenee,
      this.otherupshrenee2,
      this.othervishesh,
      this.samparkaSutraDoorbhash,
      this.selectedName,
      this.selectedName1,
      this.selectedName2,
      this.selectedName3,
      this.selectedName4,
      this.selectedName5,
      this.isactive,
      this.vastigram,
      this.mandal,
      this.upnagar,
      this.nagar,
      this.bhaag,
      this.vibhag,
      this.mahanagar});

  Annyalist.fromJson(Map<String, dynamic> json) {
    pkid = json['pkid'];
    vastiid = json['vastiid'];
    name = json['name'];
    address = json['address'];
    doorabhaash = json['doorabhaash'];
    shreneeid = json['shreneeid'];
    upshreneeid = json['upshreneeid'];
    upshreneeid2 = json['upshreneeid2'];
    visheshid = json['visheshid'];
    prabhaavkshetrid = json['prabhaavkshetrid'];
    anyavisesamahiti = json['Anyavisesamahiti'];
    samparksthitiid = json['samparksthitiid'];
    samparkasutranav = json['Samparkasutranav'];
    isfemale = json['isfemale'];
    otherupshrenee = json['otherupshrenee'];
    otherupshrenee2 = json['otherupshrenee2'];
    othervishesh = json['othervishesh'];
    samparkaSutraDoorbhash = json['samparkaSutraDoorbhash'];
    selectedName = json['selectedName'];
    selectedName1 = json['selectedName1'];
    selectedName2 = json['selectedName2'];
    selectedName3 = json['selectedName3'];
    selectedName4 = json['selectedName4'];
    selectedName5 = json['selectedName5'];
    isactive = json['isactive'];
    vastigram = json['vastigram'];
    mandal = json['mandal'];
    upnagar = json['upnagar'];
    nagar = json['nagar'];
    bhaag = json['bhaag'];
    vibhag = json['vibhag'];
    mahanagar = json['mahanagar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pkid'] = this.pkid;
    data['vastiid'] = this.vastiid;
    data['name'] = this.name;
    data['address'] = this.address;
    data['doorabhaash'] = this.doorabhaash;
    data['shreneeid'] = this.shreneeid;
    data['upshreneeid'] = this.upshreneeid;
    data['upshreneeid2'] = this.upshreneeid2;
    data['visheshid'] = this.visheshid;
    data['prabhaavkshetrid'] = this.prabhaavkshetrid;
    data['Anyavisesamahiti'] = this.anyavisesamahiti;
    data['samparksthitiid'] = this.samparksthitiid;
    data['Samparkasutranav'] = this.samparkasutranav;
    data['isfemale'] = this.isfemale;
    data['otherupshrenee'] = this.otherupshrenee;
    data['otherupshrenee2'] = this.otherupshrenee2;
    data['othervishesh'] = this.othervishesh;
    data['samparkaSutraDoorbhash'] = this.samparkaSutraDoorbhash;
    data['selectedName'] = this.selectedName;
    data['selectedName1'] = this.selectedName1;
    data['selectedName2'] = this.selectedName2;
    data['selectedName3'] = this.selectedName3;
    data['selectedName4'] = this.selectedName4;
    data['selectedName5'] = this.selectedName5;
    data['isactive'] = this.isactive;
    data['vastigram'] = this.vastigram;
    data['mandal'] = this.mandal;
    data['upnagar'] = this.upnagar;
    data['nagar'] = this.nagar;
    data['bhaag'] = this.bhaag;
    data['vibhag'] = this.vibhag;
    data['mahanagar'] = this.mahanagar;
    return data;
  }
}*/
