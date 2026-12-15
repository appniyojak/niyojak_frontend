class PendingModule {
  final String name;
  final List<String> keys;

  const PendingModule({
    required this.name,
    required this.keys,
  });

  factory PendingModule.fromJson(Map<String, dynamic> json) {
    return PendingModule(
      name: json['module']?.toString() ?? '',
      keys: json['pkeys'] != null ? List<String>.from(json['pkeys'].map((e) => e.toString())) : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'module': name,
      'pkeys': keys,
    };
  }
}

class SwayamsevakSearchItemModel {
  int? swayamsevakID;
  int? swayamsevakDaayitvaID;
  String? fullName;
  String? mobileNumber;
  String? email;
  int? daayitvaID;
  String? daayitvaName;
  int? daayitvaGeoUnitID;
  String? daayitvaGeoUnitName;
  String? daayitvaStartYear;
  int? levelID;
  String? levelName;
  String? vastigram;
  String? shaakha;
  int? praantID;
  int? isPravaasiDaayitva;
  String? daayitvaCode;
  String? aayaamName;
  String? gatividhiName;
  String? sansthaaName;
  String? socialOrganizationName;
  bool? canUseApp;
  bool? canEdit;
  int? preferredLanguageID;
  String? preferredLanguageCode;
  double? percentage;
  List<PendingModule>? pendingModules;

  SwayamsevakSearchItemModel({
    this.swayamsevakID,
    this.swayamsevakDaayitvaID,
    this.fullName,
    this.mobileNumber,
    this.email,
    this.daayitvaID,
    this.daayitvaName,
    this.daayitvaGeoUnitID,
    this.daayitvaGeoUnitName,
    this.daayitvaStartYear,
    this.levelID,
    this.levelName,
    this.vastigram,
    this.shaakha,
    this.praantID,
    this.isPravaasiDaayitva,
    this.daayitvaCode,
    this.aayaamName,
    this.gatividhiName,
    this.sansthaaName,
    this.socialOrganizationName,
    this.canUseApp,
    this.canEdit,
    this.preferredLanguageID,
    this.preferredLanguageCode,
    this.percentage,
    this.pendingModules,
  });

  String get effectiveDaayitvaName => daayitvaName ?? gatividhiName ?? aayaamName ?? sansthaaName ?? socialOrganizationName ?? '';

  factory SwayamsevakSearchItemModel.fromJson(Map<String, dynamic> json) {
    return SwayamsevakSearchItemModel(
      swayamsevakID: json['SwayamsevakID'] is int ? json['SwayamsevakID'] : int.tryParse('${json['SwayamsevakID']}'),
      swayamsevakDaayitvaID: json['SwayamsevakDaayitvaID'] is int ? json['SwayamsevakDaayitvaID'] : int.tryParse('${json['SwayamsevakDaayitvaID']}'),
      fullName: json['FullName']?.toString(),
      mobileNumber: json['MobileNumber']?.toString(),
      email: json['Email']?.toString(),
      daayitvaID: json['DaayitvaID'] is int ? json['DaayitvaID'] : int.tryParse('${json['DaayitvaID']}'),
      daayitvaName: json['DaayitvaName']?.toString(),
      daayitvaGeoUnitID: json['DaayitvaGeoUnitID'] is int ? json['DaayitvaGeoUnitID'] : int.tryParse('${json['DaayitvaGeoUnitID']}'),
      daayitvaGeoUnitName: json['DaayitvaGeoUnitName']?.toString(),
      daayitvaStartYear: json['DaayitvaStartYear']?.toString(),
      levelID: json['LevelID'] is int ? json['LevelID'] : int.tryParse('${json['LevelID']}'),
      levelName: json['LevelName']?.toString(),
      vastigram: json['vastigram']?.toString(),
      shaakha: json['shaakha']?.toString(),
      praantID: json['PraantID'] is int ? json['PraantID'] : int.tryParse('${json['PraantID']}'),
      isPravaasiDaayitva: json['IsPravaasiDaayitva'] is int ? json['IsPravaasiDaayitva'] : int.tryParse('${json['IsPravaasiDaayitva']}'),
      daayitvaCode: json['DaayitvaCode']?.toString(),
      aayaamName: json['AayaamName']?.toString(),
      gatividhiName: json['GatividhiName']?.toString(),
      sansthaaName: json['SansthaaName']?.toString(),
      socialOrganizationName: json['SocialOrganizationName']?.toString(),
      canUseApp: json['CanUseApp'] == true || json['CanUseApp'] == 1,
      canEdit: json['can_edit'] == true || json['can_edit'] == 1,
      preferredLanguageID: json['PreferredLanguageID'] is int ? json['PreferredLanguageID'] : int.tryParse('${json['PreferredLanguageID']}'),
      preferredLanguageCode: json['PreferredLanguageCode']?.toString(),
      percentage: (json['percentage'] != null) ? double.tryParse('${json['percentage']}') ?? 0.0 : 0.0,
      pendingModules: ((json['pendindpoints'] ?? json['pendingpoints']) as List?)?.map((e) => PendingModule.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'SwayamsevakID': swayamsevakID,
      'SwayamsevakDaayitvaID': swayamsevakDaayitvaID,
      'FullName': fullName,
      'MobileNumber': mobileNumber,
      'Email': email,
      'DaayitvaID': daayitvaID,
      'DaayitvaName': daayitvaName,
      'DaayitvaGeoUnitID': daayitvaGeoUnitID,
      'DaayitvaGeoUnitName': daayitvaGeoUnitName,
      'DaayitvaStartYear': daayitvaStartYear,
      'LevelID': levelID,
      'LevelName': levelName,
      'vastigram': vastigram,
      'shaakha': shaakha,
      'PraantID': praantID,
      'IsPravaasiDaayitva': isPravaasiDaayitva,
      'DaayitvaCode': daayitvaCode,
      'AayaamName': aayaamName,
      'GatividhiName': gatividhiName,
      'SansthaaName': sansthaaName,
      'SocialOrganizationName': socialOrganizationName,
      'CanUseApp': canUseApp,
      'can_edit': canEdit,
      'PreferredLanguageID': preferredLanguageID,
      'PreferredLanguageCode': preferredLanguageCode,
      'percentage': percentage,
      'pendindpoints': pendingModules?.map((m) => m.toJson()).toList(),
    };
  }

  dynamic operator [](String key) {
    switch (key) {
      case 'SwayamsevakID':
        return swayamsevakID;
      case 'SwayamsevakDaayitvaID':
        return swayamsevakDaayitvaID;
      case 'FullName':
        return fullName;
      case 'MobileNumber':
        return mobileNumber;
      case 'Email':
        return email;
      case 'DaayitvaID':
        return daayitvaID;
      case 'DaayitvaName':
        return daayitvaName;
      case 'DaayitvaGeoUnitID':
        return daayitvaGeoUnitID;
      case 'DaayitvaGeoUnitName':
        return daayitvaGeoUnitName;
      case 'DaayitvaStartYear':
        return daayitvaStartYear;
      case 'LevelID':
        return levelID;
      case 'LevelName':
        return levelName;
      case 'vastigram':
        return vastigram;
      case 'shaakha':
        return shaakha;
      case 'PraantID':
        return praantID;
      case 'IsPravaasiDaayitva':
        return isPravaasiDaayitva;
      case 'DaayitvaCode':
        return daayitvaCode;
      case 'AayaamName':
        return aayaamName;
      case 'GatividhiName':
        return gatividhiName;
      case 'SansthaaName':
        return sansthaaName;
      case 'SocialOrganizationName':
        return socialOrganizationName;
      case 'CanUseApp':
        return canUseApp;
      case 'can_edit':
        return canEdit;
      case 'percentage':
        return percentage;
      case 'pendindpoints':
        return pendingModules;
      default:
        return null;
    }
  }

  void operator []=(String key, dynamic value) {
    switch (key) {
      case 'can_edit':
        canEdit = value == true || value == 1;
        break;
      case 'percentage':
        percentage = double.tryParse('$value');
        break;
      default:
        break;
    }
  }
}
