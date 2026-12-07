import '../static_data.dart' as Statics;

/// Centralized, modular API endpoints organized by domain.
/// Each endpoint provides both relative path and absolute URL for backward compatibility.
class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => Statics.baseUrl;

  static String get baseUrlAPI => Statics.baseUrlAPI;

  static String get healthUrl => '$baseUrlAPI/health';
}

/// Authentication and User Management endpoints
class AuthEndpoints {
  AuthEndpoints._();

  static const String changeNotificationStatus = '/changenotificationstatus';
  static const String getOfflineNotificationList = '/getofflinenotificationlist';

  static String get checkUserStatusUrl => '${ApiEndpoints.baseUrlAPI}/checkuserstatus';

  static String get checkLogoutDateUrl => '${Statics.baseUrlAPI}/checklogoutdate';

  static String get validateAppUserUrl => '${Statics.baseUrlAPI}/ValidateAppUser';

  static String get userCanUseAppUrl => '${Statics.baseUrlAPI}/UserCanUseApp';

  static String get logoutAppUserUrl => '${Statics.baseUrlAPI}/logoutappuser';

  static String get changePasswordUrl => '${Statics.baseUrlAPI}/ChangePasswordForApp';

  static String get resetAppPasswordUrl => '${Statics.baseUrlAPI}/ResetAppPassword';

  static String get sendOtpForForgetPassUrl => '${Statics.baseUrlAPI}/sendotpforforgetpass';

  static String get saveSwayamsevakPasswordUrl => '${Statics.baseUrlAPI}/saveSwayamsevakpassword';

  static String get saveMyProfileUrl => '${Statics.baseUrlAPI}/SaveMyProfileAppData';
}

/// Event / Karyakram Module endpoints
class EventEndpoints {
  EventEndpoints._();

  static String get getEventListUrl => '${Statics.baseUrlAPI}/GetEventListForApp';

  static String get changeEventStatusUrl => '${Statics.baseUrlAPI}/ChangeEventStatusForSwayamsevak';

  static String get getEventStatusForAllUrl => '${Statics.baseUrlAPI}/GetEventStatusForAllSwayamsevak';

  static String get saveEventDataUrl => '${Statics.baseUrlAPI}/SaveEventDataForApp';

  static String get duplicateEventUrl => '${Statics.baseUrlAPI}/DublicateEvent';

  static String get getSwayamsevakCalendarUrl => '${Statics.baseUrlAPI}/GetSwayamsevakCalendarForApp';

  static String get getEventApekshitListUrl => '${Statics.baseUrlAPI}/GetEventApekshitListForApp';

  static String get saveEventApekshitUrl => '${Statics.baseUrlAPI}/SaveEventApekshitSwayamsevakForApp';

  static String get deleteEventApekshitUrl => '${Statics.baseUrlAPI}/DeleteEventApekshitSwayamsevakForApp';

  static String get deleteEvent => '${Statics.baseUrlAPI}/DeleteEvent';

  static String get changeEventOwnerUrl => '${Statics.baseUrlAPI}/ChangeEventOwnerForApp';

  static String get getEventVruttaListUrl => '${Statics.baseUrlAPI}/GetEventVruttaListForApp';

  static String get saveEventVruttaUrl => '${Statics.baseUrlAPI}/SaveEventVruttaForApp';

  static String get deleteEventVruttaUrl => '${Statics.baseUrlAPI}/DeleteEventVruttaForApp';

  static String get sendEventNotiUrl => '${Statics.baseUrlAPI}/sendeventnotitoswayamsevak';

  static String get checkEventStatusUrl => '${Statics.baseUrlAPI}/checkeventstatus';

  static String get deleteEventVruttaMediaUrl => '${Statics.baseUrlAPI}/deleteeventvruttamedia';

  static String get saveEventFilesUrl => '${Statics.baseUrlAPI}/SaveEventFiles';

  static String get deleteEventMediaUrl => '${Statics.baseUrlAPI}/deleteeventmedia';

  static String get getUpastitReportUrl => '${Statics.baseUrlAPI}/getupastitreport';
}

/// Shaakhaa & Vrutta Module endpoints
class ShaakhaaEndpoints {
  ShaakhaaEndpoints._();

  static String get getShaakhaasForGridUrl => '${Statics.baseUrlAPI}/GetShaakhaasForAppGrid';

  static String get getShaakhaaDetailsUrl => '${Statics.baseUrlAPI}/GetShaakhaaDetailsForApp';

  static String get saveShaakhaaAppDataUrl => '${Statics.baseUrlAPI}/SaveShaakhaaAppData';

  static String get deleteShaakhaaUrl => '${Statics.baseUrlAPI}/DeleteShaakhaaForApp';

  static String get getShaakhaaVruttaListUrl => '${Statics.baseUrlAPI}/GetShaakhaaVruttaListForApp';

  static String get getShaakhaaVruttaByDateUrl => '${Statics.baseUrlAPI}/GetShaakhaaVruttabydate';

  static String get saveShaakhaaVruttaUrl => '${Statics.baseUrlAPI}/SaveShaakhaaVruttaForApp';

  static String get deleteShaakhaaVruttaUrl => '${Statics.baseUrlAPI}/DeleteShaakhaaVruttaForApp';

  static String get syncShaakhaaVruttaDataUrl => '${Statics.baseUrlAPI}/SaveShaakhaaCoordinatesForApp';
}

/// Swayamsevak & Membership endpoints
class SwayamsevakEndpoints {
  SwayamsevakEndpoints._();

  static const String getBasicInfo = '/GetSwayamsevakBasicInfoForApp';
  static const String getOtherInfo = '/GetSwayamsevakOtherInfoForApp';
  static const String getSanghaShikshan = '/GetSwayamsevakSanghaShikshanShaaririkVishayForApp';
  static const String getOccupation = '/GetSwayamsevakOccupationForApp';
  static const String getDaayitva = '/GetSwayamsevakDaayitvaForApp';
  static const String getGhosh = '/GetSwayamsevakGhoshForApp';
  static const String getSwayamsevaksForGrid = '/GetSwayamsevaksForAppGrid';
  static const String swayamsevakExport = '/SwayamsevakExportForApp';
  static const String saveBasicInfo = '/SaveSwayamsevakBasicInfoForApp';
  static const String saveOtherInfo = '/SaveSwayamsevakOtherInfoForApp';
  static const String saveSanghaShikshan = '/SaveSwayamsevakSanghaShikshanShaaririkVishayForApp';
  static const String saveOccupation = '/SaveSwayamsevakOccupationForApp';
  static const String saveDaayitva = '/SaveSwayamsevakDaayitvaForApp';
  static const String saveGhosh = '/SaveSwayamsevakGhoshForApp';
  static const String getTransferForGrid = '/GetSwayamsevakTransferForAppGrid';
  static const String getTransferDetails = '/GetSwayamsevakTransferDetailsForApp';
  static const String saveTransfer = '/SaveSwayamsevakTransferForApp';
  static const String deleteTransfer = '/DeleteSwayamsevakTransferForApp';
  static const String deleteDaayitva = '/DeleteSwayamsevakDaayitvaForApp';
  static const String deleteSwayamsevak = '/DeleteSwayamsevakDataForApp';
  static const String getJoinRSSGrid = '/GetJoinRSSGridForApp';
  static const String saveJoinRSS = '/SaveJoinRSSForApp';
  static const String getJoinRSSData = '/GetJoinRSSDataForApp';
  static const String deleteJoinRSS = '/DeleteJoinRSSForApp';
  static const String getJoinRSSGridByStatus = '/GetJoinRSSGridByStatus';
  static const String getJoinRSSGridById = '/GetJoinRSSGridForAppbyid';

  static String get getBasicInfoUrl => '${Statics.baseUrlAPI}$getBasicInfo';

  static String get getSwayamsevaksForGridUrl => '${Statics.baseUrlAPI}$getSwayamsevaksForGrid';

  static String get saveBasicInfoUrl => '${Statics.baseUrlAPI}$saveBasicInfo';
}

/// Soochi (List) Management endpoints
class SoochiEndpoints {
  SoochiEndpoints._();

  static const String getSoochisForGrid = '/GetSoochisForAppGrid';
  static const String getSoochiDetails = '/GetSoochiDetailsForApp';
  static const String getSoochiMembers = '/GetSoochiMembersForApp';
  static const String getSoochiSharings = '/GetSoochiSharingsForApp';
  static const String saveSoochiData = '/SaveSoochiAppData';
  static const String saveSoochiMember = '/SaveSoochiMemberAppData';
  static const String saveSoochiSharing = '/SaveSoochiSharingAppData';
  static const String deleteSoochiMember = '/DeleteSoochiMemberAppData';
  static const String deleteSoochiSharing = '/DeleteSoochiSharingAppData';
  static const String deleteSoochi = '/DeleteSoochiForApp';
  static const String getSwayamsevakSoochis = '/GetSwayamsevakSoochisForApp';

  static String get getSoochisForGridUrl => '${Statics.baseUrlAPI}$getSoochisForGrid';

  static String get getSoochiDetailsUrl => '${Statics.baseUrlAPI}$getSoochiDetails';

  static String get saveSoochiDataUrl => '${Statics.baseUrlAPI}$saveSoochiData';
}

/// Abhiyaan Module endpoints
class AbhiyaanEndpoints {
  AbhiyaanEndpoints._();

  static const String getAbhiyan = '/GetAbhiyan';
  static const String saveAbhiyanSwayamsevak = '/SaveAbhiyanSwayamsevak';
  static const String getAbhiyanSwayamsevak = '/getAbhiyanSwayamsevak';
  static const String getAbhiyanGruhasampark = '/GetAbhiyanGruhasamparkResponse';
  static const String getVisheshVyakti = '/GruhasamparkVisheshVyakti';
  static const String saveAbhiyanGruhasampark = '/SaveUpdateAbhiyanGruhasampark';
  static const String updateVyaktiVishesh = '/updatevayktivishesh';
  static const String deleteAbhiyanGruhasampark = '/deleteabhiyangruhasampark';
  static const String deleteAbhiyanSwayamsevak = '/deleteabhiyanswayamsevak';
  static const String getSwayamsevaksForGruh = '/GetSwayamsevaksForGruh';
  static const String searchPramukhForGruh = '/searchSwayamsevakforpramukh';
  static const String saveAbhiyanKaryakarta = '/saveabhiyaanKaryakarta';
  static const String addPramukhToGruh = '/addpramukhtogruh';
  static const String saveAbhiyanSwayamsevakForGruh = '/SaveAbhiyanSwayamsevakForGruh';
  static const String getDataForGruhAbhiyaan = '/GetDataforGruhAbhiyaan';
  static const String getGruhSamparkReport = '/gruhsamparkareport';
  static const String getAbhiyaanGeoUnitList = '/getgeounitdataforabhiyaangruh';
  static const String addToToli = '/addtotoli';
  static const String saveDataForGruhAbhiyaan = '/SaveDataforGruhAbhiyaan';
  static const String addVisheshGruh = '/addvisheshgruh';
  static const String updateDataForGruhAbhiyaanAsPramukh = '/updatedataforgruhabhiyaanaspramukh';
  static const String getDataWhileAddUpdateUPLevelForGruh = '/GetDataWhileAddUpdateUPLevelForGruh';
  static const String checkExistsAbhiyaanKaryakarta = '/checkexistsabhiyaankaryakarta';
  static const String getAllAbhiyaanVruttaData = '/GetAllAbhiyaanVruttaData';
  static const String removeSwayamsevakToliInGruhAbhiyaan = '/removeswayamsevaktoliingruhabhiyaan';

  static String get getAbhiyanUrl => '${Statics.baseUrlAPI}$getAbhiyan';

  static String get saveAbhiyanGruhasamparkUrl => '${Statics.baseUrlAPI}$saveAbhiyanGruhasampark';
}

/// Sarvekshan (Survey) Module endpoints
class SarvekshanEndpoints {
  SarvekshanEndpoints._();

  static const String vastisarvekshanReport = '/VastisarvekshanReport';
  static const String nagarVastisarvekshanReport = '/NagarVastisarvekshanReport';
  static const String mandalVastisarvekshanReport = '/mandalVastisarvekshanReport';
  static const String nagarVastisarvekshanReportForMandal = '/NagarVastisarvekshanReportformandal';
  static const String getVastiSarvekshan = '/getvastiSarvekshan';
  static const String getVastisarvekshanMasterData = '/Vastisarvekshanmasterdata';
  static const String getMandalsarvekshanMasterData = '/Mandalsarvekshanmasterdata';
  static const String vastiSarvekshanStep1 = '/vastiSarvekshanstep1';
  static const String vastiSarvekshanStep2 = '/vastiSarvekshanstep2';
  static const String vastiSarvekshanStep3 = '/vastiSarvekshanstep3';
  static const String mandalSarvekshanStep1 = '/mandalSarvekshanstep1';
  static const String mandalSarvekshanStep2 = '/mandalSarvekshanstep2';
  static const String mandalSarvekshanStep3 = '/mandalSarvekshanstep3';
  static const String getDataWhileAddUpdateUPLevel = '/GetDataWhileAddUpdateUPLevel';

  static String get vastisarvekshanReportUrl => '${Statics.baseUrlAPI}$vastisarvekshanReport';

  static String get getVastiSarvekshanUrl => '${Statics.baseUrlAPI}$getVastiSarvekshan';
}
