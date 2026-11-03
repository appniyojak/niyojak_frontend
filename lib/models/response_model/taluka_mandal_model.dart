// Corrected to match NagarVastisarvekshanReportformandalResponse (backend C#).
// Class names and existing field names are kept so existing UI code keeps working.
//
// Changes vs the old model:
//  1. Key fixes: 'GramCount' (Hinduvirayadi), 'gramCount' (Loksankhyaformandal).
//  2. Type fixes: Null? fields replaced with real types; social organization
//     MainAreaOfOperationID / AreaOfOperation types un-swapped.
//  3. Added missing keys: karyasankhya (value-count classes), mandal_* variants,
//     nagar_step_total, vasti_step_total.
//  4. The ten value-count classes now share one base class (same backend class).

List<T>? _parseList<T>(dynamic json, T Function(Map<String, dynamic>) fromJson) {
  if (json == null) return null;
  return (json as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
}

class TalukaMandalSampurnaModel {
  String? message;
  String? status;
  TalukamandalHinduvirayadi? talukamandalHinduvirayadi;
  TalukamandalMumbaikar? talukamandalMumbaikar;
  List<TalukamandalReligion>? talukamandalReligion;
  List<TalukamandalSamajikkaryakram>? talukamandalSamajikkaryakram;
  List<Talukamandalmahatvacesana>? talukamandalmahatvacesana;
  List<TalukamandalsarvekshanReportwithname>? talukamandalsarvekshanReportwithname;
  TalukamandalsarvekshanReportwithselectedlevel? talukamandalsarvekshanReportwithselectedlevel;
  List<Talukamandalupaasana>? talukamandalupaasana;
  List<TalukamandalListSwayamsevakCountByVyavasaayeeCategory>? talukamandalListSwayamsevakCountByVyavasaayeeCategory;
  List<TalukamandalListSwayamsevakCountByStudentCategory>? talukamandalListSwayamsevakCountByStudentCategory;
  List<TalukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation>? talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation;
  List<TalukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation>? talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation;
  List<TalukamandalListKaaryakartaaCountByAayaam>? talukamandalListKaaryakartaaCountByAayaam;
  List<TalukamandalListKaaryakartaaCountByGatividhi>? talukamandalListKaaryakartaaCountByGatividhi;
  Loksankhyaformandal? loksankhyaformandal;
  List<Talukamandalsajjanshakkati>? talukamandalsajjanshakkati;
  List<Talukamandalsajjanshakkati>? anyaprabhavidata;
  List<Talukamandaldurjanshakkati>? talukamandaldurjanshakkati;
  List<TalukamandalvividhSampradhaySatsangKendra>? talukamandalvividhSampradhaySatsangKendra;
  TalukamandalvividhKshetaCheKam? talukamandalvividhKshetaCheKam;
  List<TalukamandalSewaPrakalpa>? talukamandalSewaPrakalpa;

  TalukaMandalSampurnaModel({
    this.message,
    this.status,
    this.talukamandalHinduvirayadi,
    this.talukamandalMumbaikar,
    this.talukamandalReligion,
    this.talukamandalSamajikkaryakram,
    this.talukamandalmahatvacesana,
    this.talukamandalsarvekshanReportwithname,
    this.talukamandalsarvekshanReportwithselectedlevel,
    this.talukamandalupaasana,
    this.talukamandalListSwayamsevakCountByVyavasaayeeCategory,
    this.talukamandalListSwayamsevakCountByStudentCategory,
    this.talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation,
    this.talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation,
    this.talukamandalListKaaryakartaaCountByAayaam,
    this.talukamandalListKaaryakartaaCountByGatividhi,
    this.loksankhyaformandal,
    this.talukamandalsajjanshakkati,
    this.anyaprabhavidata,
    this.talukamandaldurjanshakkati,
    this.talukamandalvividhSampradhaySatsangKendra,
    this.talukamandalvividhKshetaCheKam,
    this.talukamandalSewaPrakalpa,
  });

  TalukaMandalSampurnaModel.fromJson(Map<String, dynamic> json) {
    message = json['Message'];
    status = json['Status'];
    talukamandalHinduvirayadi = json['talukamandalHinduvirayadi'] != null ? TalukamandalHinduvirayadi.fromJson(json['talukamandalHinduvirayadi']) : null;
    talukamandalMumbaikar = json['talukamandalMumbaikar'] != null ? TalukamandalMumbaikar.fromJson(json['talukamandalMumbaikar']) : null;
    talukamandalReligion = _parseList(json['talukamandalReligion'], TalukamandalReligion.fromJson);
    talukamandalSamajikkaryakram = _parseList(json['talukamandalSamajikkaryakram'], TalukamandalSamajikkaryakram.fromJson);
    talukamandalmahatvacesana = _parseList(json['talukamandalmahatvacesana'], Talukamandalmahatvacesana.fromJson);
    talukamandalsarvekshanReportwithname = _parseList(json['talukamandalsarvekshanReportwithname'], TalukamandalsarvekshanReportwithname.fromJson);
    talukamandalsarvekshanReportwithselectedlevel =
        json['talukamandalsarvekshanReportwithselectedlevel'] != null ? TalukamandalsarvekshanReportwithselectedlevel.fromJson(json['talukamandalsarvekshanReportwithselectedlevel']) : null;
    talukamandalupaasana = _parseList(json['talukamandalupaasana'], Talukamandalupaasana.fromJson);
    talukamandalListSwayamsevakCountByVyavasaayeeCategory = _parseList(json['talukamandalListSwayamsevakCountByVyavasaayeeCategory'], TalukamandalListSwayamsevakCountByVyavasaayeeCategory.fromJson);
    talukamandalListSwayamsevakCountByStudentCategory = _parseList(json['talukamandalListSwayamsevakCountByStudentCategory'], TalukamandalListSwayamsevakCountByStudentCategory.fromJson);
    talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation =
        _parseList(json['talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation'], TalukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation.fromJson);
    talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation =
        _parseList(json['talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation'], TalukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation.fromJson);
    talukamandalListKaaryakartaaCountByAayaam = _parseList(json['talukamandalListKaaryakartaaCountByAayaam'], TalukamandalListKaaryakartaaCountByAayaam.fromJson);
    talukamandalListKaaryakartaaCountByGatividhi = _parseList(json['talukamandalListKaaryakartaaCountByGatividhi'], TalukamandalListKaaryakartaaCountByGatividhi.fromJson);
    loksankhyaformandal = json['loksankhyaformandal'] != null ? Loksankhyaformandal.fromJson(json['loksankhyaformandal']) : null;
    talukamandalsajjanshakkati = _parseList(json['talukamandalsajjanshakkati'], Talukamandalsajjanshakkati.fromJson);
    anyaprabhavidata = _parseList(json['anyaprabhavidata'], Talukamandalsajjanshakkati.fromJson);
    talukamandaldurjanshakkati = _parseList(json['talukamandaldurjanshakkati'], Talukamandaldurjanshakkati.fromJson);
    talukamandalvividhSampradhaySatsangKendra = _parseList(json['talukamandalvividhSampradhaySatsangKendra'], TalukamandalvividhSampradhaySatsangKendra.fromJson);
    talukamandalvividhKshetaCheKam = json['talukamandalvividhKshetaCheKam'] != null ? TalukamandalvividhKshetaCheKam.fromJson(json['talukamandalvividhKshetaCheKam']) : null;
    talukamandalSewaPrakalpa = _parseList(json['talukamandalSewaPrakalpa'], TalukamandalSewaPrakalpa.fromJson);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Message'] = message;
    data['Status'] = status;
    data['talukamandalHinduvirayadi'] = talukamandalHinduvirayadi?.toJson();
    data['talukamandalMumbaikar'] = talukamandalMumbaikar?.toJson();
    data['talukamandalReligion'] = talukamandalReligion?.map((v) => v.toJson()).toList();
    data['talukamandalSamajikkaryakram'] = talukamandalSamajikkaryakram?.map((v) => v.toJson()).toList();
    data['talukamandalmahatvacesana'] = talukamandalmahatvacesana?.map((v) => v.toJson()).toList();
    data['talukamandalsarvekshanReportwithname'] = talukamandalsarvekshanReportwithname?.map((v) => v.toJson()).toList();
    data['talukamandalsarvekshanReportwithselectedlevel'] = talukamandalsarvekshanReportwithselectedlevel?.toJson();
    data['talukamandalupaasana'] = talukamandalupaasana?.map((v) => v.toJson()).toList();
    data['talukamandalListSwayamsevakCountByVyavasaayeeCategory'] = talukamandalListSwayamsevakCountByVyavasaayeeCategory?.map((v) => v.toJson()).toList();
    data['talukamandalListSwayamsevakCountByStudentCategory'] = talukamandalListSwayamsevakCountByStudentCategory?.map((v) => v.toJson()).toList();
    data['talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation'] = talukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation?.map((v) => v.toJson()).toList();
    data['talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation'] = talukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation?.map((v) => v.toJson()).toList();
    data['talukamandalListKaaryakartaaCountByAayaam'] = talukamandalListKaaryakartaaCountByAayaam?.map((v) => v.toJson()).toList();
    data['talukamandalListKaaryakartaaCountByGatividhi'] = talukamandalListKaaryakartaaCountByGatividhi?.map((v) => v.toJson()).toList();
    data['loksankhyaformandal'] = loksankhyaformandal?.toJson();
    data['talukamandalsajjanshakkati'] = talukamandalsajjanshakkati?.map((v) => v.toJson()).toList();
    data['anyaprabhavidata'] = anyaprabhavidata?.map((v) => v.toJson()).toList();
    data['talukamandaldurjanshakkati'] = talukamandaldurjanshakkati?.map((v) => v.toJson()).toList();
    data['talukamandalvividhSampradhaySatsangKendra'] = talukamandalvividhSampradhaySatsangKendra?.map((v) => v.toJson()).toList();
    data['talukamandalvividhKshetaCheKam'] = talukamandalvividhKshetaCheKam?.toJson();
    data['talukamandalSewaPrakalpa'] = talukamandalSewaPrakalpa?.map((v) => v.toJson()).toList();
    return data;
  }
}

// ---------------------------------------------------------------------------
// Backend class: valueCountformandal
// Keys: GramCount, MandalCount, sankhya, karyasankhya, value
// ---------------------------------------------------------------------------
class ValueCountForMandal {
  int? gramCount;
  int? mandalCount;
  int? sankhya;
  int? karyasankhya;
  String? value;

  ValueCountForMandal({this.gramCount, this.mandalCount, this.sankhya, this.karyasankhya, this.value});

  ValueCountForMandal.fromJson(Map<String, dynamic> json) {
    gramCount = json['GramCount'];
    mandalCount = json['MandalCount'];
    sankhya = json['sankhya'];
    karyasankhya = json['karyasankhya'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['GramCount'] = gramCount;
    data['MandalCount'] = mandalCount;
    data['sankhya'] = sankhya;
    data['karyasankhya'] = karyasankhya;
    data['value'] = value;
    return data;
  }
}

class TalukamandalHinduvirayadi extends ValueCountForMandal {
  TalukamandalHinduvirayadi({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalHinduvirayadi.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalMumbaikar extends ValueCountForMandal {
  TalukamandalMumbaikar({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalMumbaikar.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalReligion extends ValueCountForMandal {
  TalukamandalReligion({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalReligion.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalSamajikkaryakram extends ValueCountForMandal {
  TalukamandalSamajikkaryakram({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalSamajikkaryakram.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class Talukamandalmahatvacesana extends ValueCountForMandal {
  Talukamandalmahatvacesana({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  Talukamandalmahatvacesana.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class Talukamandalupaasana extends ValueCountForMandal {
  Talukamandalupaasana({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  Talukamandalupaasana.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalvividhSampradhaySatsangKendra extends ValueCountForMandal {
  TalukamandalvividhSampradhaySatsangKendra({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalvividhSampradhaySatsangKendra.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalvividhKshetaCheKam extends ValueCountForMandal {
  TalukamandalvividhKshetaCheKam({int? gramCount, int? mandalCount, int? sankhya, int? karyasankhya, String? value})
      : super(gramCount: gramCount, mandalCount: mandalCount, sankhya: sankhya, karyasankhya: karyasankhya, value: value);

  TalukamandalvividhKshetaCheKam.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

// ---------------------------------------------------------------------------
// Backend class: mainsubtypemodel
// Keys: sankhya, GramCount, maintype, subtype
// ---------------------------------------------------------------------------
class MainSubTypeModel {
  int? gramCount;
  String? maintype;
  int? sankhya;
  String? subtype;

  MainSubTypeModel({this.gramCount, this.maintype, this.sankhya, this.subtype});

  MainSubTypeModel.fromJson(Map<String, dynamic> json) {
    gramCount = json['GramCount'];
    maintype = json['maintype'];
    sankhya = json['sankhya'];
    subtype = json['subtype'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['GramCount'] = gramCount;
    data['maintype'] = maintype;
    data['sankhya'] = sankhya;
    data['subtype'] = subtype;
    return data;
  }
}

class Talukamandaldurjanshakkati extends MainSubTypeModel {
  Talukamandaldurjanshakkati({int? gramCount, String? maintype, int? sankhya, String? subtype}) : super(gramCount: gramCount, maintype: maintype, sankhya: sankhya, subtype: subtype);

  Talukamandaldurjanshakkati.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

class TalukamandalSewaPrakalpa extends MainSubTypeModel {
  TalukamandalSewaPrakalpa({int? gramCount, String? maintype, int? sankhya, String? subtype}) : super(gramCount: gramCount, maintype: maintype, sankhya: sankhya, subtype: subtype);

  TalukamandalSewaPrakalpa.fromJson(Map<String, dynamic> json) : super.fromJson(json);
}

// ---------------------------------------------------------------------------
// Backend class: NagarVastisarvekshanReportwithname
// The backend sends BOTH snake_case and camelCase variants for three mandal
// counts. Existing field bindings are unchanged; the other variant is added as
// a separate field (suffix Snake / Camel) so no data is hidden.
// ---------------------------------------------------------------------------
class TalukamandalsarvekshanReportwithname {
  int? geounitid;
  int? nagarAllStepsCompleteCount;
  int? mandalAllStepsCompleteCount; // key: mandalAllStepsCompleteCount
  int? nagarStep1CompleteCount;
  int? mandalStep1CompleteCount;
  int? nagarStep2CompleteCount;
  int? nagarStep3CompleteCount;
  int? mandalStep3CompleteCount;
  int? nagarStepStartedCount;
  int? mandalStepStartedCount; // key: mandalStepStartedCount
  int? nagarStepsNotstartedCount;
  int? mandalStepsNotstartedCount; // key: mandalStepsNotstartedCount
  int? nagarcount;
  int? mandalcount;
  String? name;
  int? vastiAllStepsCompleteCount;
  String? vastiAllStepsCompleteNames;
  int? vastiStep1CompleteCount;
  String? vastiStep1CompleteNames;
  int? vastiStep2CompleteCount;
  String? vastiStep2CompleteNames;
  int? vastiStep3CompleteCount;
  String? vastiStep3CompleteNames;
  int? vastiStepStartedCount;
  String? vastiStepStartedNames;
  int? vastiStepsNotstartedCount;
  String? vastiStepsNotstartedNames;
  int? vasticount;

  // Added (missing in old model)
  int? mandalStepStartedCountSnake; // key: mandal_step_started_count
  int? mandalAllStepsCompleteCountSnake; // key: mandal_all_steps_complete_count
  int? mandalStepsNotstartedCountSnake; // key: mandal_steps_notstarted_count
  int? nagarStepTotal; // key: nagar_step_total
  int? vastiStepTotal; // key: vasti_step_total

  TalukamandalsarvekshanReportwithname({
    this.geounitid,
    this.nagarAllStepsCompleteCount,
    this.mandalAllStepsCompleteCount,
    this.nagarStep1CompleteCount,
    this.mandalStep1CompleteCount,
    this.nagarStep2CompleteCount,
    this.nagarStep3CompleteCount,
    this.mandalStep3CompleteCount,
    this.mandalStepStartedCount,
    this.nagarStepStartedCount,
    this.nagarStepsNotstartedCount,
    this.mandalStepsNotstartedCount,
    this.nagarcount,
    this.mandalcount,
    this.name,
    this.vastiAllStepsCompleteCount,
    this.vastiAllStepsCompleteNames,
    this.vastiStep1CompleteCount,
    this.vastiStep1CompleteNames,
    this.vastiStep2CompleteCount,
    this.vastiStep2CompleteNames,
    this.vastiStep3CompleteCount,
    this.vastiStep3CompleteNames,
    this.vastiStepStartedCount,
    this.vastiStepStartedNames,
    this.vastiStepsNotstartedCount,
    this.vastiStepsNotstartedNames,
    this.vasticount,
    this.mandalStepStartedCountSnake,
    this.mandalAllStepsCompleteCountSnake,
    this.mandalStepsNotstartedCountSnake,
    this.nagarStepTotal,
    this.vastiStepTotal,
  });

  TalukamandalsarvekshanReportwithname.fromJson(Map<String, dynamic> json) {
    geounitid = json['geounitid'];
    nagarAllStepsCompleteCount = json['nagar_all_steps_complete_count'];
    mandalAllStepsCompleteCount = json['mandalAllStepsCompleteCount'];
    nagarStep1CompleteCount = json['nagar_step1_complete_count'];
    mandalStep1CompleteCount = json['mandal_step1_complete_count'];
    nagarStep2CompleteCount = json['nagar_step2_complete_count'];
    nagarStep3CompleteCount = json['nagar_step3_complete_count'];
    mandalStep3CompleteCount = json['mandal_step3_complete_count'];
    mandalStepStartedCount = json['mandalStepStartedCount'];
    nagarStepStartedCount = json['nagar_step_started_count'];
    nagarStepsNotstartedCount = json['nagar_steps_notstarted_count'];
    mandalStepsNotstartedCount = json['mandalStepsNotstartedCount'];
    nagarcount = json['nagarcount'];
    mandalcount = json['mandalcount'];
    name = json['name'];
    vastiAllStepsCompleteCount = json['vasti_all_steps_complete_count'];
    vastiAllStepsCompleteNames = json['vasti_all_steps_complete_names'];
    vastiStep1CompleteCount = json['vasti_step1_complete_count'];
    vastiStep1CompleteNames = json['vasti_step1_complete_names'];
    vastiStep2CompleteCount = json['vasti_step2_complete_count'];
    vastiStep2CompleteNames = json['vasti_step2_complete_names'];
    vastiStep3CompleteCount = json['vasti_step3_complete_count'];
    vastiStep3CompleteNames = json['vasti_step3_complete_names'];
    vastiStepStartedCount = json['vasti_step_started_count'];
    vastiStepStartedNames = json['vasti_step_started_names'];
    vastiStepsNotstartedCount = json['vasti_steps_notstarted_count'];
    vastiStepsNotstartedNames = json['vasti_steps_notstarted_names'];
    vasticount = json['vasticount'];
    mandalStepStartedCountSnake = json['mandal_step_started_count'];
    mandalAllStepsCompleteCountSnake = json['mandal_all_steps_complete_count'];
    mandalStepsNotstartedCountSnake = json['mandal_steps_notstarted_count'];
    nagarStepTotal = json['nagar_step_total'];
    vastiStepTotal = json['vasti_step_total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['geounitid'] = geounitid;
    data['nagar_all_steps_complete_count'] = nagarAllStepsCompleteCount;
    data['mandalAllStepsCompleteCount'] = mandalAllStepsCompleteCount;
    data['nagar_step1_complete_count'] = nagarStep1CompleteCount;
    data['mandal_step1_complete_count'] = mandalStep1CompleteCount;
    data['nagar_step2_complete_count'] = nagarStep2CompleteCount;
    data['nagar_step3_complete_count'] = nagarStep3CompleteCount;
    data['mandal_step3_complete_count'] = mandalStep3CompleteCount;
    data['mandalStepStartedCount'] = mandalStepStartedCount;
    data['nagar_step_started_count'] = nagarStepStartedCount;
    data['nagar_steps_notstarted_count'] = nagarStepsNotstartedCount;
    data['mandalStepsNotstartedCount'] = mandalStepsNotstartedCount;
    data['nagarcount'] = nagarcount;
    data['mandalcount'] = mandalcount;
    data['name'] = name;
    data['vasti_all_steps_complete_count'] = vastiAllStepsCompleteCount;
    data['vasti_all_steps_complete_names'] = vastiAllStepsCompleteNames;
    data['vasti_step1_complete_count'] = vastiStep1CompleteCount;
    data['vasti_step1_complete_names'] = vastiStep1CompleteNames;
    data['vasti_step2_complete_count'] = vastiStep2CompleteCount;
    data['vasti_step2_complete_names'] = vastiStep2CompleteNames;
    data['vasti_step3_complete_count'] = vastiStep3CompleteCount;
    data['vasti_step3_complete_names'] = vastiStep3CompleteNames;
    data['vasti_step_started_count'] = vastiStepStartedCount;
    data['vasti_step_started_names'] = vastiStepStartedNames;
    data['vasti_steps_notstarted_count'] = vastiStepsNotstartedCount;
    data['vasti_steps_notstarted_names'] = vastiStepsNotstartedNames;
    data['vasticount'] = vasticount;
    data['mandal_step_started_count'] = mandalStepStartedCountSnake;
    data['mandal_all_steps_complete_count'] = mandalAllStepsCompleteCountSnake;
    data['mandal_steps_notstarted_count'] = mandalStepsNotstartedCountSnake;
    data['nagar_step_total'] = nagarStepTotal;
    data['vasti_step_total'] = vastiStepTotal;
    return data;
  }
}

// ---------------------------------------------------------------------------
// Backend class: NagarVastisarvekshanReportwithname (same class, selected level)
// Existing bindings here use the snake_case mandal keys; the camelCase
// variants are added as separate fields (suffix Camel).
// ---------------------------------------------------------------------------
class TalukamandalsarvekshanReportwithselectedlevel {
  int? geounitid;
  int? mandalAllStepsCompleteCount; // key: mandal_all_steps_complete_count
  int? mandalStep1CompleteCount;
  int? mandalStepStartedCount; // key: mandal_step_started_count
  int? mandalStepsNotstartedCount; // key: mandal_steps_notstarted_count
  int? mandalcount;
  int? nagarAllStepsCompleteCount;
  int? nagarStep1CompleteCount;
  int? nagarStep2CompleteCount;
  int? nagarStep3CompleteCount;
  int? mandalStep3CompleteCount;
  int? nagarStepStartedCount;
  int? nagarStepsNotstartedCount;
  int? nagarcount;
  String? name;
  int? vastiAllStepsCompleteCount;
  String? vastiAllStepsCompleteNames;
  int? vastiStep1CompleteCount;
  String? vastiStep1CompleteNames;
  int? vastiStep2CompleteCount;
  String? vastiStep2CompleteNames;
  int? vastiStep3CompleteCount;
  String? vastiStep3CompleteNames;
  int? vastiStepStartedCount;
  String? vastiStepStartedNames;
  int? vastiStepsNotstartedCount;
  String? vastiStepsNotstartedNames;
  int? vasticount;

  // Added (missing in old model)
  int? mandalAllStepsCompleteCountCamel; // key: mandalAllStepsCompleteCount
  int? mandalStepStartedCountCamel; // key: mandalStepStartedCount
  int? mandalStepsNotstartedCountCamel; // key: mandalStepsNotstartedCount
  int? nagarStepTotal; // key: nagar_step_total
  int? vastiStepTotal; // key: vasti_step_total

  TalukamandalsarvekshanReportwithselectedlevel({
    this.geounitid,
    this.mandalAllStepsCompleteCount,
    this.mandalStep1CompleteCount,
    this.mandalStepStartedCount,
    this.mandalStepsNotstartedCount,
    this.mandalcount,
    this.nagarAllStepsCompleteCount,
    this.nagarStep1CompleteCount,
    this.nagarStep2CompleteCount,
    this.nagarStep3CompleteCount,
    this.mandalStep3CompleteCount,
    this.nagarStepStartedCount,
    this.nagarStepsNotstartedCount,
    this.nagarcount,
    this.name,
    this.vastiAllStepsCompleteCount,
    this.vastiAllStepsCompleteNames,
    this.vastiStep1CompleteCount,
    this.vastiStep1CompleteNames,
    this.vastiStep2CompleteCount,
    this.vastiStep2CompleteNames,
    this.vastiStep3CompleteCount,
    this.vastiStep3CompleteNames,
    this.vastiStepStartedCount,
    this.vastiStepStartedNames,
    this.vastiStepsNotstartedCount,
    this.vastiStepsNotstartedNames,
    this.vasticount,
    this.mandalAllStepsCompleteCountCamel,
    this.mandalStepStartedCountCamel,
    this.mandalStepsNotstartedCountCamel,
    this.nagarStepTotal,
    this.vastiStepTotal,
  });

  TalukamandalsarvekshanReportwithselectedlevel.fromJson(Map<String, dynamic> json) {
    geounitid = json['geounitid'];
    mandalAllStepsCompleteCount = json['mandal_all_steps_complete_count'];
    mandalStep1CompleteCount = json['mandal_step1_complete_count'];
    mandalStepStartedCount = json['mandal_step_started_count'];
    mandalStepsNotstartedCount = json['mandal_steps_notstarted_count'];
    mandalcount = json['mandalcount'];
    nagarAllStepsCompleteCount = json['nagar_all_steps_complete_count'];
    nagarStep1CompleteCount = json['nagar_step1_complete_count'];
    nagarStep2CompleteCount = json['nagar_step2_complete_count'];
    nagarStep3CompleteCount = json['nagar_step3_complete_count'];
    mandalStep3CompleteCount = json['mandal_step3_complete_count'];
    nagarStepStartedCount = json['nagar_step_started_count'];
    nagarStepsNotstartedCount = json['nagar_steps_notstarted_count'];
    nagarcount = json['nagarcount'];
    name = json['name'];
    vastiAllStepsCompleteCount = json['vasti_all_steps_complete_count'];
    vastiAllStepsCompleteNames = json['vasti_all_steps_complete_names'];
    vastiStep1CompleteCount = json['vasti_step1_complete_count'];
    vastiStep1CompleteNames = json['vasti_step1_complete_names'];
    vastiStep2CompleteCount = json['vasti_step2_complete_count'];
    vastiStep2CompleteNames = json['vasti_step2_complete_names'];
    vastiStep3CompleteCount = json['vasti_step3_complete_count'];
    vastiStep3CompleteNames = json['vasti_step3_complete_names'];
    vastiStepStartedCount = json['vasti_step_started_count'];
    vastiStepStartedNames = json['vasti_step_started_names'];
    vastiStepsNotstartedCount = json['vasti_steps_notstarted_count'];
    vastiStepsNotstartedNames = json['vasti_steps_notstarted_names'];
    vasticount = json['vasticount'];
    mandalAllStepsCompleteCountCamel = json['mandalAllStepsCompleteCount'];
    mandalStepStartedCountCamel = json['mandalStepStartedCount'];
    mandalStepsNotstartedCountCamel = json['mandalStepsNotstartedCount'];
    nagarStepTotal = json['nagar_step_total'];
    vastiStepTotal = json['vasti_step_total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['geounitid'] = geounitid;
    data['mandal_all_steps_complete_count'] = mandalAllStepsCompleteCount;
    data['mandal_step1_complete_count'] = mandalStep1CompleteCount;
    data['mandal_step_started_count'] = mandalStepStartedCount;
    data['mandal_steps_notstarted_count'] = mandalStepsNotstartedCount;
    data['mandalcount'] = mandalcount;
    data['nagar_all_steps_complete_count'] = nagarAllStepsCompleteCount;
    data['nagar_step1_complete_count'] = nagarStep1CompleteCount;
    data['nagar_step2_complete_count'] = nagarStep2CompleteCount;
    data['nagar_step3_complete_count'] = nagarStep3CompleteCount;
    data['mandal_step3_complete_count'] = mandalStep3CompleteCount;
    data['nagar_step_started_count'] = nagarStepStartedCount;
    data['nagar_steps_notstarted_count'] = nagarStepsNotstartedCount;
    data['nagarcount'] = nagarcount;
    data['name'] = name;
    data['vasti_all_steps_complete_count'] = vastiAllStepsCompleteCount;
    data['vasti_all_steps_complete_names'] = vastiAllStepsCompleteNames;
    data['vasti_step1_complete_count'] = vastiStep1CompleteCount;
    data['vasti_step1_complete_names'] = vastiStep1CompleteNames;
    data['vasti_step2_complete_count'] = vastiStep2CompleteCount;
    data['vasti_step2_complete_names'] = vastiStep2CompleteNames;
    data['vasti_step3_complete_count'] = vastiStep3CompleteCount;
    data['vasti_step3_complete_names'] = vastiStep3CompleteNames;
    data['vasti_step_started_count'] = vastiStepStartedCount;
    data['vasti_step_started_names'] = vastiStepStartedNames;
    data['vasti_steps_notstarted_count'] = vastiStepsNotstartedCount;
    data['vasti_steps_notstarted_names'] = vastiStepsNotstartedNames;
    data['vasticount'] = vasticount;
    data['mandalAllStepsCompleteCount'] = mandalAllStepsCompleteCountCamel;
    data['mandalStepStartedCount'] = mandalStepStartedCountCamel;
    data['mandalStepsNotstartedCount'] = mandalStepsNotstartedCountCamel;
    data['nagar_step_total'] = nagarStepTotal;
    data['vasti_step_total'] = vastiStepTotal;
    return data;
  }
}

// ---------------------------------------------------------------------------
// Count lists
// ---------------------------------------------------------------------------
class TalukamandalListSwayamsevakCountByVyavasaayeeCategory {
  int? countByVyavasaayeeCategory;
  int? vyavasaayeeCategoryID;
  String? vyavasaayeeCategoryName;

  TalukamandalListSwayamsevakCountByVyavasaayeeCategory({this.countByVyavasaayeeCategory, this.vyavasaayeeCategoryID, this.vyavasaayeeCategoryName});

  TalukamandalListSwayamsevakCountByVyavasaayeeCategory.fromJson(Map<String, dynamic> json) {
    countByVyavasaayeeCategory = json['CountByVyavasaayeeCategory'];
    vyavasaayeeCategoryID = json['VyavasaayeeCategoryID'];
    vyavasaayeeCategoryName = json['VyavasaayeeCategoryName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['CountByVyavasaayeeCategory'] = countByVyavasaayeeCategory;
    data['VyavasaayeeCategoryID'] = vyavasaayeeCategoryID;
    data['VyavasaayeeCategoryName'] = vyavasaayeeCategoryName;
    return data;
  }
}

class TalukamandalListSwayamsevakCountByStudentCategory {
  int? countByStudentCategory;
  int? studentCategoryID;
  String? studentCategoryName;

  TalukamandalListSwayamsevakCountByStudentCategory({this.countByStudentCategory, this.studentCategoryID, this.studentCategoryName});

  TalukamandalListSwayamsevakCountByStudentCategory.fromJson(Map<String, dynamic> json) {
    countByStudentCategory = json['CountByStudentCategory'];
    studentCategoryID = json['StudentCategoryID'];
    studentCategoryName = json['StudentCategoryName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['CountByStudentCategory'] = countByStudentCategory;
    data['StudentCategoryID'] = studentCategoryID;
    data['StudentCategoryName'] = studentCategoryName;
    return data;
  }
}

class TalukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation {
  String? areaOfOperation;
  int? areaOfOperationID;
  int? kaaryakartaaCount;

  TalukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation({this.areaOfOperation, this.areaOfOperationID, this.kaaryakartaaCount});

  TalukamandalListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation.fromJson(Map<String, dynamic> json) {
    areaOfOperation = json['AreaOfOperation'];
    areaOfOperationID = json['AreaOfOperationID'];
    kaaryakartaaCount = json['KaaryakartaaCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['AreaOfOperation'] = areaOfOperation;
    data['AreaOfOperationID'] = areaOfOperationID;
    data['KaaryakartaaCount'] = kaaryakartaaCount;
    return data;
  }
}

class TalukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation {
  int? mainAreaOfOperationID; // was String? (backend: Int32?)
  String? areaOfOperation; // was int? (backend: String)
  int? kaaryakartaaCount;

  TalukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation({this.mainAreaOfOperationID, this.areaOfOperation, this.kaaryakartaaCount});

  TalukamandalListSocialOrganizationKaaryakartaaCountByAreaOfOperation.fromJson(Map<String, dynamic> json) {
    mainAreaOfOperationID = json['MainAreaOfOperationID'];
    areaOfOperation = json['AreaOfOperation'];
    kaaryakartaaCount = json['KaaryakartaaCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['MainAreaOfOperationID'] = mainAreaOfOperationID;
    data['AreaOfOperation'] = areaOfOperation;
    data['KaaryakartaaCount'] = kaaryakartaaCount;
    return data;
  }
}

class TalukamandalListKaaryakartaaCountByAayaam {
  int? aayaamID;
  String? aayaamName;
  int? kaaryakartaaCount;

  TalukamandalListKaaryakartaaCountByAayaam({this.aayaamID, this.aayaamName, this.kaaryakartaaCount});

  TalukamandalListKaaryakartaaCountByAayaam.fromJson(Map<String, dynamic> json) {
    aayaamID = json['AayaamID'];
    aayaamName = json['AayaamName'];
    kaaryakartaaCount = json['KaaryakartaaCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['AayaamID'] = aayaamID;
    data['AayaamName'] = aayaamName;
    data['KaaryakartaaCount'] = kaaryakartaaCount;
    return data;
  }
}

class TalukamandalListKaaryakartaaCountByGatividhi {
  int? gatividhiID;
  String? gatividhiName;
  int? kaaryakartaaCount;

  TalukamandalListKaaryakartaaCountByGatividhi({this.gatividhiID, this.gatividhiName, this.kaaryakartaaCount});

  TalukamandalListKaaryakartaaCountByGatividhi.fromJson(Map<String, dynamic> json) {
    gatividhiID = json['GatividhiID'];
    gatividhiName = json['GatividhiName'];
    kaaryakartaaCount = json['KaaryakartaaCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['GatividhiID'] = gatividhiID;
    data['GatividhiName'] = gatividhiName;
    data['KaaryakartaaCount'] = kaaryakartaaCount;
    return data;
  }
}

// ---------------------------------------------------------------------------
// Backend class: loksankhyaformandal
// Fix: field graamcount now reads the key 'gramCount' (was 'graamcount').
// The Dart field name is unchanged so existing UI code keeps working.
// ---------------------------------------------------------------------------
class Loksankhyaformandal {
  int? aayaamKaaryakartaaCount;
  int? graamcount; // key: gramCount
  int? mandalCount;
  int? akhilBhaaratiyaKaaryakartaaCount;
  int? baalCount;
  int? bhaagKaaryakartaaCount;
  int? dailyShaakhaaKaaryakartaaCount;
  int? dwitiyaVarshaShikshitCount;
  int? gatividhiKaaryakartaaCount;
  int? graamKaaryakartaaCount;
  int? kshetraKaaryakartaaCount;
  int? maasikMilanKaaryakartaaCount;
  int? mahaanagarKaaryakartaaCount;
  int? mandalKaaryakartaaCount;
  int? nagarKaaryakartaaCount;
  int? noShikshanCount;
  int? praantKaaryakartaaCount;
  int? praathamikShikshitCount;
  int? prarambhikShikshitCount;
  int? prathamVarshaShikshitCount;
  int? pratidnyitCount;
  int? pravaaseeKaaryakartaaCount;
  int? proudhaVyavasaayeeCount;
  int? saaptaahikMilanKaaryakartaaCount;
  int? sanghaPreritSansthaaKaaryakartaaCount;
  int? shaharKaaryakartaaCount;
  int? shishuCount;
  int? socialOrganizationKaaryakartaaCount;
  int? tarunVidyaarthiCount;
  int? tarunVyavasaayeeCount;
  int? totalKaaryakartaaCount;
  int? trutiyaVarshaShikshitCount;
  int? unknownAgeCount;
  int? vastiKaaryakartaaCount;
  int? vibhaagKaaryakartaaCount;
  int? totalSwayamsevakCount;

  Loksankhyaformandal({
    this.aayaamKaaryakartaaCount,
    this.graamcount,
    this.mandalCount,
    this.akhilBhaaratiyaKaaryakartaaCount,
    this.baalCount,
    this.bhaagKaaryakartaaCount,
    this.dailyShaakhaaKaaryakartaaCount,
    this.dwitiyaVarshaShikshitCount,
    this.gatividhiKaaryakartaaCount,
    this.graamKaaryakartaaCount,
    this.kshetraKaaryakartaaCount,
    this.maasikMilanKaaryakartaaCount,
    this.mahaanagarKaaryakartaaCount,
    this.mandalKaaryakartaaCount,
    this.nagarKaaryakartaaCount,
    this.noShikshanCount,
    this.praantKaaryakartaaCount,
    this.praathamikShikshitCount,
    this.prarambhikShikshitCount,
    this.prathamVarshaShikshitCount,
    this.pratidnyitCount,
    this.pravaaseeKaaryakartaaCount,
    this.proudhaVyavasaayeeCount,
    this.saaptaahikMilanKaaryakartaaCount,
    this.sanghaPreritSansthaaKaaryakartaaCount,
    this.shaharKaaryakartaaCount,
    this.shishuCount,
    this.socialOrganizationKaaryakartaaCount,
    this.tarunVidyaarthiCount,
    this.tarunVyavasaayeeCount,
    this.totalKaaryakartaaCount,
    this.trutiyaVarshaShikshitCount,
    this.unknownAgeCount,
    this.vastiKaaryakartaaCount,
    this.totalSwayamsevakCount,
    this.vibhaagKaaryakartaaCount,
  });

  Loksankhyaformandal.fromJson(Map<String, dynamic> json) {
    aayaamKaaryakartaaCount = json['AayaamKaaryakartaaCount'];
    mandalCount = json['mandalCount'];
    graamcount = json['gramCount'];
    akhilBhaaratiyaKaaryakartaaCount = json['AkhilBhaaratiyaKaaryakartaaCount'];
    baalCount = json['BaalCount'];
    bhaagKaaryakartaaCount = json['BhaagKaaryakartaaCount'];
    dailyShaakhaaKaaryakartaaCount = json['DailyShaakhaaKaaryakartaaCount'];
    dwitiyaVarshaShikshitCount = json['DwitiyaVarshaShikshitCount'];
    gatividhiKaaryakartaaCount = json['GatividhiKaaryakartaaCount'];
    graamKaaryakartaaCount = json['GraamKaaryakartaaCount'];
    kshetraKaaryakartaaCount = json['KshetraKaaryakartaaCount'];
    maasikMilanKaaryakartaaCount = json['MaasikMilanKaaryakartaaCount'];
    mahaanagarKaaryakartaaCount = json['MahaanagarKaaryakartaaCount'];
    mandalKaaryakartaaCount = json['MandalKaaryakartaaCount'];
    nagarKaaryakartaaCount = json['NagarKaaryakartaaCount'];
    noShikshanCount = json['NoShikshanCount'];
    praantKaaryakartaaCount = json['PraantKaaryakartaaCount'];
    praathamikShikshitCount = json['PraathamikShikshitCount'];
    prarambhikShikshitCount = json['PrarambhikShikshitCount'];
    prathamVarshaShikshitCount = json['PrathamVarshaShikshitCount'];
    pratidnyitCount = json['PratidnyitCount'];
    pravaaseeKaaryakartaaCount = json['PravaaseeKaaryakartaaCount'];
    proudhaVyavasaayeeCount = json['ProudhaVyavasaayeeCount'];
    saaptaahikMilanKaaryakartaaCount = json['SaaptaahikMilanKaaryakartaaCount'];
    sanghaPreritSansthaaKaaryakartaaCount = json['SanghaPreritSansthaaKaaryakartaaCount'];
    shaharKaaryakartaaCount = json['ShaharKaaryakartaaCount'];
    shishuCount = json['ShishuCount'];
    socialOrganizationKaaryakartaaCount = json['SocialOrganizationKaaryakartaaCount'];
    tarunVidyaarthiCount = json['TarunVidyaarthiCount'];
    tarunVyavasaayeeCount = json['TarunVyavasaayeeCount'];
    totalKaaryakartaaCount = json['TotalKaaryakartaaCount'];
    trutiyaVarshaShikshitCount = json['TrutiyaVarshaShikshitCount'];
    unknownAgeCount = json['UnknownAgeCount'];
    vastiKaaryakartaaCount = json['VastiKaaryakartaaCount'];
    vibhaagKaaryakartaaCount = json['VibhaagKaaryakartaaCount'];
    totalSwayamsevakCount = json['totalSwayamsevakCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['AayaamKaaryakartaaCount'] = aayaamKaaryakartaaCount;
    data['gramCount'] = graamcount;
    data['mandalCount'] = mandalCount;
    data['AkhilBhaaratiyaKaaryakartaaCount'] = akhilBhaaratiyaKaaryakartaaCount;
    data['BaalCount'] = baalCount;
    data['BhaagKaaryakartaaCount'] = bhaagKaaryakartaaCount;
    data['DailyShaakhaaKaaryakartaaCount'] = dailyShaakhaaKaaryakartaaCount;
    data['DwitiyaVarshaShikshitCount'] = dwitiyaVarshaShikshitCount;
    data['GatividhiKaaryakartaaCount'] = gatividhiKaaryakartaaCount;
    data['GraamKaaryakartaaCount'] = graamKaaryakartaaCount;
    data['KshetraKaaryakartaaCount'] = kshetraKaaryakartaaCount;
    data['MaasikMilanKaaryakartaaCount'] = maasikMilanKaaryakartaaCount;
    data['MahaanagarKaaryakartaaCount'] = mahaanagarKaaryakartaaCount;
    data['MandalKaaryakartaaCount'] = mandalKaaryakartaaCount;
    data['NagarKaaryakartaaCount'] = nagarKaaryakartaaCount;
    data['NoShikshanCount'] = noShikshanCount;
    data['PraantKaaryakartaaCount'] = praantKaaryakartaaCount;
    data['PraathamikShikshitCount'] = praathamikShikshitCount;
    data['PrarambhikShikshitCount'] = prarambhikShikshitCount;
    data['PrathamVarshaShikshitCount'] = prathamVarshaShikshitCount;
    data['PratidnyitCount'] = pratidnyitCount;
    data['PravaaseeKaaryakartaaCount'] = pravaaseeKaaryakartaaCount;
    data['ProudhaVyavasaayeeCount'] = proudhaVyavasaayeeCount;
    data['SaaptaahikMilanKaaryakartaaCount'] = saaptaahikMilanKaaryakartaaCount;
    data['SanghaPreritSansthaaKaaryakartaaCount'] = sanghaPreritSansthaaKaaryakartaaCount;
    data['ShaharKaaryakartaaCount'] = shaharKaaryakartaaCount;
    data['ShishuCount'] = shishuCount;
    data['SocialOrganizationKaaryakartaaCount'] = socialOrganizationKaaryakartaaCount;
    data['TarunVidyaarthiCount'] = tarunVidyaarthiCount;
    data['TarunVyavasaayeeCount'] = tarunVyavasaayeeCount;
    data['TotalKaaryakartaaCount'] = totalKaaryakartaaCount;
    data['TrutiyaVarshaShikshitCount'] = trutiyaVarshaShikshitCount;
    data['UnknownAgeCount'] = unknownAgeCount;
    data['VastiKaaryakartaaCount'] = vastiKaaryakartaaCount;
    data['VibhaagKaaryakartaaCount'] = vibhaagKaaryakartaaCount;
    data['totalSwayamsevakCount'] = totalSwayamsevakCount;
    return data;
  }
}

// ---------------------------------------------------------------------------
// Backend class: sajjanShakkati (also used for anyaprabhavidata)
// ---------------------------------------------------------------------------
class Talukamandalsajjanshakkati {
  String? prabhavishetra;
  String? sajjanshakkati;
  String? samparkashiti;
  int? vasticnt;

  Talukamandalsajjanshakkati({this.prabhavishetra, this.sajjanshakkati, this.samparkashiti, this.vasticnt});

  Talukamandalsajjanshakkati.fromJson(Map<String, dynamic> json) {
    prabhavishetra = json['prabhavishetra'];
    sajjanshakkati = json['sajjanshakkati'];
    samparkashiti = json['samparkashiti'];
    vasticnt = json['vasticnt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['prabhavishetra'] = prabhavishetra;
    data['sajjanshakkati'] = sajjanshakkati;
    data['samparkashiti'] = samparkashiti;
    data['vasticnt'] = vasticnt;
    return data;
  }
}
