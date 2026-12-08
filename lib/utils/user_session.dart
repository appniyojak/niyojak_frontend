import 'package:flutter/foundation.dart';

import '../providers/bals.dart';

/// Typed session holder backed by [UserDataBAL] and [AbhiyaanUserDataBAL],
/// enriched with locally cached master records ([GeoUnitMasterBAL],
/// [LevelMasterBAL], [DaayitvaMasterBAL]) so user-facing names resolve
/// dynamically in the active language without mutating role-check strings.
class UserSession extends ChangeNotifier {
  UserSession._();

  static final UserSession instance = UserSession._();

  /// Exposed for unit tests to instantiate isolated instances.
  @visibleForTesting
  UserSession.forTest();

  UserDataBAL? _user;
  AbhiyaanUserDataBAL? _abhiyaanUser;

  GeoUnitMasterBAL? _daayitvaGeoUnit;
  GeoUnitMasterBAL? _linkedVasti;
  GeoUnitMasterBAL? _linkedGraam;
  GeoUnitMasterBAL? _linkedShaakhaa;
  LevelMasterBAL? _levelMaster;
  DaayitvaMasterBAL? _daayitvaMaster;

  GeoUnitMasterBAL? _abhiyaanGeoUnit;
  LevelMasterBAL? _abhiyaanLevelMaster;

  String _languagePreference = 'Marathi';

  UserDataBAL? get user => _user;
  AbhiyaanUserDataBAL? get abhiyaanUser => _abhiyaanUser;

  GeoUnitMasterBAL? get daayitvaGeoUnit => _daayitvaGeoUnit;
  LevelMasterBAL? get levelMaster => _levelMaster;
  DaayitvaMasterBAL? get daayitvaMaster => _daayitvaMaster;
  GeoUnitMasterBAL? get abhiyaanGeoUnit => _abhiyaanGeoUnit;
  LevelMasterBAL? get abhiyaanLevelMaster => _abhiyaanLevelMaster;

  bool get isLoaded => _user != null;
  int get userId => _user?.swayamsevakID ?? 0;
  int get levelId => _user?.levelID ?? 0;
  int get daayitvaId => _user?.daayitvaID ?? 0;
  int get daayitvaGeoUnitId => _user?.daayitvaGeoUnitID ?? 0;
  String get fullName => _user?.fullName ?? '';
  String get mobileNumber => _user?.mobileNumber ?? '';
  String get languagePreference => _languagePreference;

  String _pickNonEmpty(String? primary, String? fallback) {
    if (primary != null && primary.trim().isNotEmpty) return primary;
    if (fallback != null && fallback.trim().isNotEmpty) return fallback;
    return '';
  }

  /// Localized GeoUnit name for the user's primary Daayitva GeoUnit.
  String get daayitvaGeoUnitName => _pickNonEmpty(_daayitvaGeoUnit?.localizedGeoUnitName, _user?.daayitvaGeoUnitName);

  /// Localized Level name for the user's primary LevelID.
  String get levelName => _pickNonEmpty(_levelMaster?.localizedLevelName, _user?.levelName);

  /// Localized Daayitva name for display in UI.
  String get daayitvaName => _pickNonEmpty(
        _daayitvaMaster?.localizedDaayitvaName,
        _pickNonEmpty(_user?.daayitvaNameforshow, _user?.daayitvaName),
      );

  /// Localized Linked Vasti name (falls back to login string if outside local GeoUnitMaster).
  String get linkedVastiName => _pickNonEmpty(_linkedVasti?.localizedGeoUnitName, _user?.linkedVastiName);

  /// Localized Linked Graam name (falls back to login string if outside local GeoUnitMaster).
  String get linkedGraamName => _pickNonEmpty(_linkedGraam?.localizedGeoUnitName, _user?.linkedGraamName);

  /// Localized Linked Shaakhaa name (falls back to login string if outside local ShaakhaListMaster/GeoUnitMaster).
  String get linkedShaakhaaName => _pickNonEmpty(_linkedShaakhaa?.localizedGeoUnitName, _user?.linkedShaakhaaName);

  /// Localized GeoUnit name for Abhiyaan user data.
  String get abhiyaanGeoUnitName => _pickNonEmpty(_abhiyaanGeoUnit?.localizedGeoUnitName, _abhiyaanUser?.geoUnitName);

  /// Localized Level name for Abhiyaan user data.
  String get abhiyaanLevelName => _pickNonEmpty(_abhiyaanLevelMaster?.localizedLevelName, _abhiyaanUser?.levelName);

  /// Abhiyaan Daayitva name.
  String get abhiyaanDaayitvaName => _abhiyaanUser?.daayityaName ?? '';

  void setUserData(
    UserDataBAL userData, {
    GeoUnitMasterBAL? daayitvaGeoUnit,
    GeoUnitMasterBAL? linkedVasti,
    GeoUnitMasterBAL? linkedGraam,
    GeoUnitMasterBAL? linkedShaakhaa,
    LevelMasterBAL? levelMaster,
    DaayitvaMasterBAL? daayitvaMaster,
  }) {
    _user = userData;
    _daayitvaGeoUnit = daayitvaGeoUnit;
    _linkedVasti = linkedVasti;
    _linkedGraam = linkedGraam;
    _linkedShaakhaa = linkedShaakhaa;
    _levelMaster = levelMaster;
    _daayitvaMaster = daayitvaMaster;
    if (userData.preferredLanguageCode != null && userData.preferredLanguageCode!.isNotEmpty) {
      _languagePreference = userData.preferredLanguageCode!;
    }
    notifyListeners();
  }

  void setAbhiyaanUserData(
    AbhiyaanUserDataBAL? abhiyaanData, {
    GeoUnitMasterBAL? geoUnit,
    LevelMasterBAL? levelMaster,
  }) {
    _abhiyaanUser = abhiyaanData;
    _abhiyaanGeoUnit = geoUnit;
    _abhiyaanLevelMaster = levelMaster;
    notifyListeners();
  }

  void setLanguage(String languageCode, [int? languageId]) {
    if (languageCode.isNotEmpty) {
      _languagePreference = languageCode;
      _user?.preferredLanguageCode = languageCode;
      _abhiyaanUser?.preferredLanguageCode = languageCode;
    }
    if (languageId != null) {
      _user?.preferredLanguageID = languageId;
      _abhiyaanUser?.preferredLanguageID = languageId;
    }
    notifyListeners();
  }

  void clear({bool preserveLanguage = false}) {
    _user = null;
    _abhiyaanUser = null;
    _daayitvaGeoUnit = null;
    _linkedVasti = null;
    _linkedGraam = null;
    _linkedShaakhaa = null;
    _levelMaster = null;
    _daayitvaMaster = null;
    _abhiyaanGeoUnit = null;
    _abhiyaanLevelMaster = null;
    if (!preserveLanguage) {
      _languagePreference = 'Marathi';
    }
    notifyListeners();
  }
}
