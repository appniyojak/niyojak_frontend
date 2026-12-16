import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:archive/archive.dart' show Archive, ArchiveFile, ZipDecoder, ZipEncoder;
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:url_launcher/url_launcher.dart';

import '../assets/strings/strings.dart';
import '../helpers/static_data.dart' as Statics;
import '../models/request_model/shakha_pustika_list_requestmodel.dart';
import '../models/request_model/shakha_pustika_req_model.dart';
import '../models/request_model/shkaha_pustiks_byid_reqmodel.dart';
import '../models/response_model/AbhiyaanLoginDataResponse.dart';
import '../models/response_model/AbhiyaanSwayamsevakListResponse.dart';
import '../models/response_model/TulnatmakResponseModel.dart';
import '../models/response_model/bulk_excel_sajjan_anya_resp_model.dart';
import '../models/response_model/check_mobile_exists_resp_model.dart';
import '../models/response_model/event_attendance_resp_model.dart';
import '../models/response_model/event_master_list_resp_model.dart';
import '../models/response_model/event_vrutta_list_resp_model.dart';
import '../models/response_model/geounit_name_model.dart';
import '../models/response_model/get_vasti_data_by_id_model.dart';
import '../models/response_model/get_vijaya_dashami_geounit_data.dart';
import '../models/response_model/get_vijayadashmi_report_resp_model.dart';
import '../models/response_model/gruh_abhiyaan_report_model.dart';
import '../models/response_model/gruh_abhiyaan_vrutta_data_model.dart';
import '../models/response_model/hindu_sanmelan_model.dart';
import '../models/response_model/hindu_sanmelan_report_model.dart';
import '../models/response_model/home_screen_main_data_resp_model.dart';
import '../models/response_model/home_screen_names_resp_model.dart';
import '../models/response_model/home_shaakhaa_report_names_model.dart';
import '../models/response_model/mandalVastisarvekshanReportModel.dart';
import '../models/response_model/nagar_vasti_model.dart';
import '../models/response_model/names_data_model.dart';
import '../models/response_model/new_search_swayamsevak_model.dart';
import '../models/response_model/nirikshan_baithak_vrutta.dart';
import '../models/response_model/notification_list_model.dart';
import '../models/response_model/offline_shaakhaa_pustika_resp_model.dart';
import '../models/response_model/release_notes_model.dart';
import '../models/response_model/sadbhav_baithak_report_model.dart';
import '../models/response_model/sadbhav_baithak_resp_model.dart';
import '../models/response_model/sadbhav_baithak_vrutta_resp_model.dart';
import '../models/response_model/sankalit_data_names_model.dart';
import '../models/response_model/search_abhiyaan_karyakarta_model.dart';
import '../models/response_model/search_sajjan_anya_model.dart';
import '../models/response_model/shaakhaa_milan_report_models.dart';
import '../models/response_model/shaakhaa_milan_tulnatmak_model.dart';
import '../models/response_model/shaakhaa_report_models.dart';
import '../models/response_model/shaakhaa_vistaar_vrutta_resp_model.dart';
import '../models/response_model/shaakhaa_vistar_detail_resp_model.dart';
import '../models/response_model/shaakhaa_vistar_list_resp_model.dart';
import '../models/response_model/shaakhaa_vistar_report_repo_model.dart';
import '../models/response_model/shaakhaa_vrutta_report_home_resp_model.dart';
import '../models/response_model/shakha_pustika_byid_responsemodel.dart';
import '../models/response_model/shakha_pustika_list_response_model.dart';
import '../models/response_model/swayamsevak_nivas_sthan_count_model.dart';
import '../models/response_model/taluka_mandal_model.dart';
import '../models/response_model/upastit_report_resp_model.dart';
import '../models/response_model/upkhanda_upnagar_report_data_model.dart';
import '../models/response_model/vasti_sarvekshan_dropdown_model.dart';
import '../models/response_model/vasti_sarvekshan_resp_model.dart';
import '../models/response_model/vasti_survey_report_model.dart';
import '../models/response_model/vasti_up_data_model.dart';
import '../models/response_model/vijayaDashamiInitModel.dart';
import '../models/response_model/vijayadashmi_excel_resp_model.dart';
import '../models/response_model/yuva_sangam_model.dart';
import '../models/response_model/yuva_sangam_report_model.dart';
import '../models/response_model/yuva_sangam_vrutta_resp.dart';
import '../providers/bals.dart';
import '../repositories/event_repository.dart';
import '../utils/globals.dart';
import '../utils/user_session.dart';
import './database_helper.dart';
import 'media_downloader/media_downloader_service.dart';
import 'offline_data_api_repo.dart';
import 'updated_proj_structure/network_provider.dart';

const String _flavor = String.fromEnvironment('FLUTTER_APP_FLAVOR', defaultValue: 'dev');

const String baseUrl = _flavor == 'prod'
    ? 'http://114.79.135.131:8014'
    : _flavor == 'uat'
        ? 'http://94.136.191.127:8022'
        : 'http://94.136.191.127:8074';

const String baseUrlAPI = _flavor == 'prod'
    ? 'http://114.79.135.131:8014/WCFServices/NiyojakProdMobileApp.svc'
    : _flavor == 'uat'
        ? 'http://94.136.191.127:8022/WCFServices/NiyojakProdMobileApp.svc'
        : 'http://94.136.191.127:8074/WCFServices/NiyojakProdMobileApp.svc';

bool isDevelopment = _flavor == 'dev';
bool isUat = _flavor == 'uat';
bool isProduction = _flavor == 'prod';

// bool isDevelopment = baseUrl == 'http://94.136.191.127:8074';
//
// ///Production
// // const String baseUrl = 'http://114.79.135.131:8014';
// // const String baseUrlAPI = 'http://114.79.135.131:8014/WCFServices/NiyojakProdMobileApp.svc';
//
// /// Development
// const String baseUrl = 'http://94.136.191.127:8074';
// const String baseUrlAPI = 'http://94.136.191.127:8074/WCFServices/NiyojakProdMobileApp.svc';

///OLD Development
// const String baseUrl = 'http://108.181.165.29:8027';
// const String baseUrlAPI = 'http://108.181.165.29:8027/WCFServices/NiyojakProdMobileApp.svc';
// ========================================================================================

const String hearlthUrl = baseUrlAPI + '/health';

const String urlCheckUserStatus = baseUrlAPI + '/checkuserstatus';
const String urlCheckLoginDate = baseUrlAPI + '/checklogoutdate';
const String urlGetAbhiyaanList = baseUrlAPI + '/GetAbhiyan';
const String urlSaveAbhiyaanSwayamsevak = baseUrlAPI + '/SaveAbhiyanSwayamsevak';
const String urlGetAbhiyaanSwayamsevakList = baseUrlAPI + '/getAbhiyanSwayamsevak';
const String urlGetAbhiyaanGruhaSamparkList = baseUrlAPI + '/GetAbhiyanGruhasamparkResponse';
const String urlGetVisheshVyaktiList = baseUrlAPI + '/GruhasamparkVisheshVyakti';
const String urlSaveAbhiyaanGruhaSampark = baseUrlAPI + '/SaveUpdateAbhiyanGruhasampark';
const String updatevayktivishesh = baseUrlAPI + '/updatevayktivishesh';
const String urlValidateUser = baseUrlAPI + '/ValidateAppUser';
const String urlGetHelpVideosForApp = baseUrlAPI + '/GetHelpVideosForApp';
const String urlGetAnnualBaithakEkatritVruttaForApp = baseUrlAPI + '/GetAnnualBaithakEkatritVruttaForApp';
const String getSankalitBaithakVruttaDeatilsNames = baseUrlAPI + '/GetSankalitBaithakVruttaDeatilsNames';
const String urlSendMail = baseUrlAPI + '/sendmail';

//========================================================================================

const String urlUpdatedVersion = 'https://play.google.com/store/apps/details?id=com.softiq.niyojak_prod';
const String urlIOSUpdatedVersion = 'https://apps.apple.com/us/app/niyojak/id6451251464';
const String urlUserCanUseApp = baseUrlAPI + '/UserCanUseApp';
const String urlGetSwayamsevakBasicInfoForApp = baseUrlAPI + '/GetSwayamsevakBasicInfoForApp';
const String urlGetSwayamsevakOtherInfoForApp = baseUrlAPI + '/GetSwayamsevakOtherInfoForApp';
const String urlGetSwayamsevakSanghaShikshanShaaririkVishayForApp = baseUrlAPI + '/GetSwayamsevakSanghaShikshanShaaririkVishayForApp';
const String urlGetSwayamsevakOccupationForApp = baseUrlAPI + '/GetSwayamsevakOccupationForApp';
const String urlGetSwayamsevakDaayitvaForApp = baseUrlAPI + '/GetSwayamsevakDaayitvaForApp';
const String urlGetSwayamsevakGhoshForApp = baseUrlAPI + '/GetSwayamsevakGhoshForApp';
const String urlGetSwayamsevaksForAppGrid = baseUrlAPI + '/GetSwayamsevaksForAppGrid';
const String urlSwayamsevakExportForApp = baseUrlAPI + '/SwayamsevakExportForApp';
const String urlSaveSwayamsevakBasicInfoForApp = baseUrlAPI + '/SaveSwayamsevakBasicInfoForApp';
const String urlSaveSwayamsevakOtherInfoForApp = baseUrlAPI + '/SaveSwayamsevakOtherInfoForApp';
const String urlSaveSwayamsevakSanghaShikshanShaaririkVishayForApp = baseUrlAPI + '/SaveSwayamsevakSanghaShikshanShaaririkVishayForApp';
const String urlSaveSaveSwayamsevakOccupationForApp = baseUrlAPI + '/SaveSwayamsevakOccupationForApp';
const String urlSaveSwayamsevakDaayitvaForApp = baseUrlAPI + '/SaveSwayamsevakDaayitvaForApp';
const String urlSaveSwayamsevakGhoshForApp = baseUrlAPI + '/SaveSwayamsevakGhoshForApp';
const String urlGetSwayamsevakTransferForAppGrid = baseUrlAPI + '/GetSwayamsevakTransferForAppGrid';
const String urlGetSwayamsevakTransferDetailsForApp = baseUrlAPI + '/GetSwayamsevakTransferDetailsForApp';
const String urlSaveSwayamsevakTransferForApp = baseUrlAPI + '/SaveSwayamsevakTransferForApp';
const String urlDeleteSwayamsevakTransferForApp = baseUrlAPI + '/DeleteSwayamsevakTransferForApp';
const String deleteabhiyangruhasampark = baseUrlAPI + '/deleteabhiyangruhasampark';
const String deleteabhiyanswayamsevak = baseUrlAPI + '/deleteabhiyanswayamsevak';
const String urlResetDataForApp = baseUrlAPI + '/ResetDataForApp';
const String deleteUserDeviceToken = baseUrlAPI + '/logoutappuser';
const String urlGetShaakhaasForAppGrid = baseUrlAPI + '/GetShaakhaasForAppGrid';
const String urlGetAnnualBaithakNagarVruttaForApp = baseUrlAPI + '/GetAnnualBaithakNagarVruttaForApp';
const String urlSaveAnnualBaithakNagarVruttaForApp = baseUrlAPI + '/SaveAnnualBaithakNagarVruttaForApp';
const String urlGetAnnualBaithakShaakhaaVruttaForApp = baseUrlAPI + '/GetAnnualBaithakShaakhaaVruttaForApp';
const String GetAnnualBaithakShaakhaaVruttaForAppbyid = baseUrlAPI + '/GetAnnualBaithakShaakhaaVruttaForAppbyid';
const String urlSaveAnnualBaithakShaakhaaVruttaForApp = baseUrlAPI + '/SaveAnnualBaithakShaakhaaVruttaForApp';
const String urlGetAnnualBaithakShaakhaaViheenForApp = baseUrlAPI + '/GetAnnualBaithakShaakhaaViheenVruttaForApp';
const String urlSaveAnnualBaithakShaakhaaViheenForApp = baseUrlAPI + '/SaveAnnualBaithakShaakhaaViheenVruttaForApp';
const String urlGetAnnualBaithakMukhyaMaargForApp = baseUrlAPI + '/GetAnnualBaithakMukhyaMaargVruttaForApp';
const String urlSaveAnnualBaithakMukhyaMaargForApp = baseUrlAPI + '/SaveAnnualBaithakMukhyaMaargVruttaForApp';
const String urlGetAnnualBaithakGraamVikasForApp = baseUrlAPI + '/GetAnnualBaithakGraamVikasVruttaForApp';
const String urlSaveAnnualBaithakGraamVikasForApp = baseUrlAPI + '/SaveAnnualBaithakGraamVikasVruttaForApp';
const String urlGetShaakhaaDetailsForApp = baseUrlAPI + '/GetShaakhaaDetailsForApp';
const String urlSaveShaakhaaAppData = baseUrlAPI + '/SaveShaakhaaAppData';
const String urlGetSoochisForAppGrid = baseUrlAPI + '/GetSoochisForAppGrid';
const String urlGetSoochiDetailsForApp = baseUrlAPI + '/GetSoochiDetailsForApp';
const String urlGetSoochiMembersForApp = baseUrlAPI + '/GetSoochiMembersForApp';
const String urlGetSoochiSharingsForApp = baseUrlAPI + '/GetSoochiSharingsForApp';
const String urlSaveSoochiAppData = baseUrlAPI + '/SaveSoochiAppData';
const String urlSaveSoochiMemberAppData = baseUrlAPI + '/SaveSoochiMemberAppData';
const String urlSaveSoochiSharingAppData = baseUrlAPI + '/SaveSoochiSharingAppData';
const String urlDeleteSoochiMemberAppData = baseUrlAPI + '/DeleteSoochiMemberAppData';
const String urlDeleteSoochiSharingAppData = baseUrlAPI + '/DeleteSoochiSharingAppData';
const String urlDeleteSwayamsevakDaayitvaForApp = baseUrlAPI + '/DeleteSwayamsevakDaayitvaForApp';
const String urlIsVersionCompatibleForApp = baseUrlAPI + '/IsVersionCompatibleForApp';
const String urlChangePasswordForApp = baseUrlAPI + '/ChangePasswordForApp';
const String urlSaveMyProfileAppData = baseUrlAPI + '/SaveMyProfileAppData';
const String urlResetAppPassword = baseUrlAPI + '/ResetAppPassword';
const String urlGetJoinRSSGridForApp = baseUrlAPI + '/GetJoinRSSGridForApp';
const String urlSaveJoinRSSForApp = baseUrlAPI + '/SaveJoinRSSForApp';
const String saveupdatevijayadashamiutsav = baseUrlAPI + '/saveupdatevijayadashamiutsav';
const String savevijayadashamiutsavfiles = baseUrlAPI + '/savevijayadashamiutsavfiles';
const String deletevijayadashamiutsavfiles = baseUrlAPI + '/Deletevijayadashamiutsavfiles';
const String savesajjanskhatianyapravbhavilok = baseUrlAPI + '/savesajjanskhatianyapravbhavilok';
const String getvijayadashamiutsavbyid = baseUrlAPI + '/getvijayadashamiutsavbyid';
const String getvijayadashamiutsavreport = baseUrlAPI + '/vijayadashamiutsavreport';
const String vijayadashamiReportApi = baseUrlAPI + '/vijayadashamiReport';
const String urlGetJoinRSSDataForApp = baseUrlAPI + '/GetJoinRSSDataForApp';
const String urlDeleteJoinRSSForApp = baseUrlAPI + '/DeleteJoinRSSForApp';
const String urlRefreshHomeScreenForApp = baseUrlAPI + '/RefreshHomeScreenForApp';
const String urlUpkhandupnagarreport = baseUrlAPI + '/upkhandupnagarreport';
const String urlYestardayShaakhaaVruttaHome = baseUrlAPI + '/yestardayShaakhaaVrutta';
const String urlUpkhandupnagarreportforexcel = baseUrlAPI + '/upkhandupnagarreportforexcel';
const String urlVastisarvekshanReport = baseUrlAPI + '/VastisarvekshanReport';
const String urlNagarVastisarvekshanReport = baseUrlAPI + '/NagarVastisarvekshanReport';
const String getDataWhileAddUpdateUPLevel = baseUrlAPI + '/GetDataWhileAddUpdateUPLevel';
const String mandalVastisarvekshanReport = baseUrlAPI + '/mandalVastisarvekshanReport';
const String urlNagarVastisarvekshanReportForMandal = baseUrlAPI + '/NagarVastisarvekshanReportformandal';
const String urlGetShaakhaaPatForApp = baseUrlAPI + '/GetShaakhaaPatForApp';
const String urlGetSanghaPreritSansthaaForApp = baseUrlAPI + '/GetSanghaPreritSansthaaForApp';
const String urlGetEventListForApp = baseUrlAPI + '/GetEventListForApp';
const String urlChangeEventStatusForSwayamsevak = baseUrlAPI + '/ChangeEventStatusForSwayamsevak';
const String urlGetEventStatusForAllSwayamsevak = baseUrlAPI + '/GetEventStatusForAllSwayamsevak';
const String urlSaveEventDataForApp = baseUrlAPI + '/SaveEventDataForApp';
const String urlSaveDuplicateEventDataForApp = baseUrlAPI + '/DublicateEvent';
const String urlGetSwayamsevakCalendarForApp = baseUrlAPI + '/GetSwayamsevakCalendarForApp';
const String urlGetEventApekshitListForApp = baseUrlAPI + '/GetEventApekshitListForApp';
const String urlSaveEventApekshitSwayamsevakForApp = baseUrlAPI + '/SaveEventApekshitSwayamsevakForApp';
const String urlDeleteEventApekshitSwayamsevakForApp = baseUrlAPI + '/DeleteEventApekshitSwayamsevakForApp';
const String urlChangeEventOwnerForApp = baseUrlAPI + '/ChangeEventOwnerForApp';
const String urlGetEventVruttaListForApp = baseUrlAPI + '/GetEventVruttaListForApp';
const String urlSaveEventVruttaForApp = baseUrlAPI + '/SaveEventVruttaForApp';
const String urlDeleteEventVruttaForApp = baseUrlAPI + '/DeleteEventVruttaForApp';
const String urlDeleteEventVruttaMedia = baseUrlAPI + '/deleteeventvruttamedia';
const String urlSendEventNotiToSwayamsevak = baseUrlAPI + '/sendeventnotitoswayamsevak';
const String urlGetShaakhaaVruttaListForApp = baseUrlAPI + '/GetShaakhaaVruttaListForApp';
const String urlGetShaakhaaVruttabydate = baseUrlAPI + '/GetShaakhaaVruttabydate';
const String urlSaveShaakhaaVruttaForApp = baseUrlAPI + '/SaveShaakhaaVruttaForApp';
const String urlGetgeounitNamebyid = baseUrlAPI + '/GetgeounitNamebyid';
const String getupnagarmandaldataagainstnagar = baseUrlAPI + '/getupnagarmandaldataagainstnagar';
const String urlDeleteShaakhaaVruttaForApp = baseUrlAPI + '/DeleteShaakhaaVruttaForApp';
const String urlGetSwayamsevakSoochisForApp = baseUrlAPI + '/GetSwayamsevakSoochisForApp';
const String urlSaveShaakhaaCoordinatesForApp = baseUrlAPI + '/SaveShaakhaaCoordinatesForApp';
const String urlGetEducationUniversitysForApp = baseUrlAPI + '/GetEducationUniversitysForApp';
const String urlGetEducationInstitutionsForApp = baseUrlAPI + '/GetEducationInstitutionsForApp';
const String urlGetEducationProgramsForApp = baseUrlAPI + '/GetEducationProgramsForApp';
const String urlGetEducationCoursesForApp = baseUrlAPI + '/GetEducationCoursesForApp';
const String urlGetDistrictsForApp = baseUrlAPI + '/GetDistrictsForApp';
const String urlGetGeoUnitMasterForApp = baseUrlAPI + '/GetGeoUnitMasterForApp';
const String urlGetSwayamsevakDaayitvaPageData = baseUrlAPI + '/GetSwayamsevakDaayitvaPageData';
const String urlSaveSwayamsevakDaayitvaPageData = baseUrlAPI + '/SaveSwayamsevakDaayitvaPageData';
const String urlGetSwayamsevakDaayitvaDetailForApp = baseUrlAPI + '/GetSwayamsevakDaayitvaDetailForApp';
const String urlDeleteSoochiForApp = baseUrlAPI + '/DeleteSoochiForApp';
const String urlDeleteShaakhaaForApp = baseUrlAPI + '/DeleteShaakhaaForApp';
const String urlGetShaakhaaSewaVastiLinksForApp = baseUrlAPI + '/GetShaakhaaSewaVastiLinksForApp';
const String urlSaveShaakhaaSewaVastiLinkForApp = baseUrlAPI + '/SaveShaakhaaSewaVastiLinkForApp';
const String urlUpdategeounitNamebyid = baseUrlAPI + '/UpdategeounitNamebyid';
const String updatevastimasndalparent = baseUrlAPI + '/updatevastimasndalparent';
const String urlGetJoinRSSGridByStatus = baseUrlAPI + '/GetJoinRSSGridByStatus';
const String urlGetSewaVastiForApp = baseUrlAPI + '/GetSewaVastiForApp';
const String urlSaveSewaVastiForApp = baseUrlAPI + '/SaveSewaVastiForApp';
const String urlDeleteSewaVastiForApp = baseUrlAPI + '/DeleteSewaVastiForApp';
const String urlUserManualEnglish = baseUrl + '/UserManualEnglish.html';
const String urlUserManualMarathi = baseUrl + '/UserManualMarathi.html';
const String urlUserManualHindi = baseUrl + '/UserManualHindi.html';
const String urlDeleteSwayamsevakDataForApp = baseUrlAPI + '/DeleteSwayamsevakDataForApp';
const String urlGetNidhiSankalanVruttaForApp = baseUrlAPI + '/GetNidhiSankalanParticipantVisheshVyaktiForApp';
const String urlGetShaakhaaToliSadasyaForApp = baseUrlAPI + '/GetShaakhaaToliSadasyaForApp';
const String urlGetSankalpForApp = baseUrlAPI + '/GetSankalpAndKaaryaSthitiForApp';
const String urlSaveSankalForApp = baseUrlAPI + '/SaveSankalpForApp';
const String changesavamsevakcanedit = baseUrlAPI + '/changesavamsevakcanedit';
const String getnirikshanbhaithakvruttaforapp = baseUrlAPI + '/getvarshikbhaithakvruttaforapp';
const String tulnatmakEkatritVruttaForApp = baseUrlAPI + '/tulnatmakEkatritVruttaForApp';
const String getvastiSarvekshan = baseUrlAPI + '/getvastiSarvekshan';
const String getOtpForForgetPassWord = baseUrlAPI + '/sendotpforforgetpass';
const String forgotPasswordApi = baseUrlAPI + '/saveSwayamsevakpassword';
const String getofflinenotificationlist = baseUrlAPI + '/getofflinenotificationlist';
const String getVastisarvekshanmasterdata = baseUrlAPI + '/Vastisarvekshanmasterdata';
const String getMandalsarvekshanmasterdata = baseUrlAPI + '/Mandalsarvekshanmasterdata';
const String changenotificationstatus = baseUrlAPI + '/changenotificationstatus';
const String getJoinRSSGridForAppbyid = baseUrlAPI + '/GetJoinRSSGridForAppbyid';
const String vastiSarvekshanstep1Submit = baseUrlAPI + '/vastiSarvekshanstep1';
const String vastiSarvekshanstep2Submit = baseUrlAPI + '/vastiSarvekshanstep2';
const String vastiSarvekshanstep3Submit = baseUrlAPI + '/vastiSarvekshanstep3';
const String mandalSarvekshanstep1Submit = baseUrlAPI + '/mandalSarvekshanstep1';
const String mandalSarvekshanstep2Submit = baseUrlAPI + '/mandalSarvekshanstep2';
const String mandalSarvekshanstep3Submit = baseUrlAPI + '/mandalSarvekshanstep3';

const String getSwayamsevakForGruhApi = baseUrlAPI + '/GetSwayamsevaksForGruh';
const String searchPramukhForGruhApi = baseUrlAPI + '/searchSwayamsevakforpramukh';
const String saveSwayamsevakForGruhApi = baseUrlAPI + '/saveabhiyaanKaryakarta'; //'/SaveAbhiyanSwayamsevakForGruh';
const String saveAsPramukhForGruhApi = baseUrlAPI + '/addpramukhtogruh'; //'/SaveAbhiyanSwayamsevakForGruh';
const String addSwayamsevakInListForGruhApi = baseUrlAPI + '/SaveAbhiyanSwayamsevakForGruh';
const String getDataforGruhAbhiyaanApi = baseUrlAPI + '/GetDataforGruhAbhiyaan';
const String getReportforGruhAbhiyaanApi = baseUrlAPI + '/gruhsamparkareport';
const String getAbhiyaanGeoUnitListApi = baseUrlAPI + '/getgeounitdataforabhiyaangruh';
const String addToToliListApi = baseUrlAPI + '/addtotoli';
const String saveDataforGruhAbhiyaanApi = baseUrlAPI + '/SaveDataforGruhAbhiyaan';
const String addvisheshgruhApi = baseUrlAPI + '/addvisheshgruh';
const String saveDataforPramukhGruhAbhiyaanApi = baseUrlAPI + '/updatedataforgruhabhiyaanaspramukh';
const String getDataWhileAddUpdateUPLevelForGruh = baseUrlAPI + '/GetDataWhileAddUpdateUPLevelForGruh';
const String urlCheckExistsAbhiyaanKaryakarta = baseUrlAPI + '/checkexistsabhiyaankaryakarta';
const String urlGetAllAbhiyaanVruttaData = baseUrlAPI + '/GetAllAbhiyaanVruttaData';
const String urlRemoveSwayamsevakFromToli = baseUrlAPI + '/removeswayamsevaktoliingruhabhiyaan';

const String urlGetHinduSanmelanData = baseUrlAPI + '/getdataforhindusanmelan';
const String urlDeleteHinduSanmelanFiles = baseUrlAPI + '/deletehindusanmelanfiles';
const String urlSaveHinduSanmelanFiles = baseUrlAPI + '/savehindusanmelanfiles';
const String urlSaveHinduSanmelanForm = baseUrlAPI + '/savehindusanmelan';
const String urlSearchvisheshfromannya = baseUrlAPI + '/searchvisheshfromannya';
const String urlSavevisheshfromannya = baseUrlAPI + '/savevisheshfromannya';
const String urlHinduSanmelanReport = baseUrlAPI + '/hindusanmelanreport';

const String urlGetAllSadbhavKendra = baseUrlAPI + '/getallsadbhavkendra';
const String urlCheckKendraExists = baseUrlAPI + '/chkkendraexists';
const String urlCreateUpdateSadbhavKendra = baseUrlAPI + '/createupdatesadbhavkendra';
const String urlGetSadbhavKendraById = baseUrlAPI + '/getsadbhavkendrabyid';
const String urlGetAllSadbhavBaithak = baseUrlAPI + '/getallsadbhavkendrabaithak';
const String urlCreateBaithak = baseUrlAPI + '/createbaithak';
const String urlGetSadbhavBaithakVrutta = baseUrlAPI + '/getsadbhavbaithakvrutta';
const String urlSaveSadbhavBaithakVrutta = baseUrlAPI + '/savesadbhavbaithakvrutta';
const String urlDeleteSadbhavBaithak = baseUrlAPI + '/deletesadbhavbaithak';
const String urlSadbhavBaithakReport = baseUrlAPI + '/sadbhavbaithakreport';

const String urlGetAllPramukhJan = baseUrlAPI + '/getallpramukhjan';
const String urlCheckPramukhJanExists = baseUrlAPI + '/chkpramukhjanexists';
const String urlCreateUpdatePramukhJan = baseUrlAPI + '/createupdatepramukhjankendra';
const String urlGetPramukhJanById = baseUrlAPI + '/getpramukhjankendrabyid';
const String urlGetAllPramukhJanKaryakram = baseUrlAPI + '/getallpramukhjankendra';
const String urlCreatePramukhJan = baseUrlAPI + '/createpramukhjanbaithak';
const String urlGetPramukhJanVrutta = baseUrlAPI + '/getpramukhjanvrutta';
const String urlSavePramukhJanVrutta = baseUrlAPI + '/savepramukhjanvrutta';
const String urlDeletePramukhJan = baseUrlAPI + '/deletepramukhjan';
const String urlPramukhJanReport = baseUrlAPI + '/pramukhjanreport';

const String urlGetAllYuvaSangam = baseUrlAPI + '/getyuvasangammaster';
const String urlCreateUpdateYuvaSangam = baseUrlAPI + '/createyuvasangammaster';
const String urlEditYuvaSangamDate = baseUrlAPI + '/updateyuvasangammasterdate';
const String urlGetYuvaSangamVrutta = baseUrlAPI + '/getyuvasangamvrutta';
const String urlSaveYuvaSangamVrutta = baseUrlAPI + '/saveyuvasangamvrutta';
const String urlDeleteYuvaSangamJan = baseUrlAPI + '/deleteyuvasangammaster';
const String urlYuvaSangamReport = baseUrlAPI + '/yuvasangamreport';

const String urlGetShaakhaaVistarList = baseUrlAPI + '/GetvistarShaakhaasForAppGrid';
const String urlSaveShakhaaVistar = baseUrlAPI + '/saveshakhaavistar';
const String urlGetShaakhaaVistarById = baseUrlAPI + '/getskhaavistarbyid';
const String urlGetShaakhaaVistarVrutta = baseUrlAPI + '/GetVistarShaakhaaVruttaListForApp';
const String urlSaveShaakhaaVistarVrutta = baseUrlAPI + '/SaveVistarShaakhaaVrutta';
const String urlShaakhaaVistarReport = baseUrlAPI + '/GetVistarShaakhaaVruttaReport';
const String urlGeoShaakhaaForReport = baseUrlAPI + '/getshakhaforvistarreport';

const String urlVastiSarvekshanDataDump = baseUrlAPI + '/VastisarVekshanDataDump';
const String urlGetGeoUnitForVistarApi = baseUrlAPI + '/getgeounitdataforvistar';
const String urlGetReleaseNotes = baseUrlAPI + '/getreleasenote';

//Main Shakha/Milan Vrutta Report Apis
const String urlSVRShaakhaaDaily = baseUrlAPI + '/shakhaavruttareport_shakhaadaily';
const String urlSVRShaakhaaWeekly = baseUrlAPI + '/shakhaavruttareport_shakhaaweekly';
const String urlSVRShaakhaaMonthly = baseUrlAPI + '/shakhaavruttareport_shakhaamonthly';
const String urlSVRShaakhaaMultiMonthly = baseUrlAPI + '/shakhaavruttareport_shakhaamultimonthly';
const String urlSVRAllDaily = baseUrlAPI + '/shakhaavruttareport_alldaily';
const String urlSVRAllWeekly = baseUrlAPI + '/shakhaavruttareport_allweekly';
const String urlSVRAllMonthly = baseUrlAPI + '/shakhaavruttareport_allmonthly';
const String urlSVRAllMultiMonthly = baseUrlAPI + '/shakhaavruttareport_allmultimonthly';
const String urlSVRKaryakramRanking = baseUrlAPI + '/shakhaavruttareport_karyakram';
const String urlSVRMyShaakhaaRanking = baseUrlAPI + '/shakhaavruttareport_myshakhaa';
const String urlSVRTulnatmak = baseUrlAPI + '/shakhaavruttareport_tulnatmak';

const String urlHomeScreenNames = baseUrlAPI + '/RefreshHomeScreenForAppNames';
const String urlShaktiHomeScreenNames = baseUrlAPI + '/swayamsevaknivissthannames';
const String urlHomeShaakhaaVruttaNames = baseUrlAPI + '/yestardayShaakhaaVruttanames';

const String urlSearchSwayamsevakNew = baseUrlAPI + '/SearchSwayamsevak';
const String urlBulkExcelUploadSajjanAnya = baseUrlAPI + '/ExcelUploadsajjananya';

const String urlcreateupdateshaakhapustikaRequest = baseUrlAPI + '/createupdateshaakhapustika';
const String urlgetshaakhapustikalist = baseUrlAPI + '/getshaakhapustikalist';
const String urlgetshaakhapustikabyid = baseUrlAPI + '/getshaakhapustikabyid';

const String urlGetOfflineUserDataSync = baseUrlAPI + '/offlineuserdatasync';
const String urlGetOfflineShaakhaaPustikaThisMonth = baseUrlAPI + '/getofflineshaakhapustikathismonth';
const String urlsevavastiexceldownload = baseUrlAPI + '/sevavastiexceldownload';
const String urlsyncshaakhaavruttadata = baseUrlAPI + '/syncshaaandvistarvruttadata';

const String urlGetSajjanAndAnya = baseUrlAPI + '/getsajjanshaktiAnyaprabhavilokam';
const String urlGetSajjanAndAnyaById = baseUrlAPI + '/getsajjanshaktiAnyaprabhavilokambyid';
const String urlDeleteSajjanAnya = baseUrlAPI + '/deletesajjanshaktiAnyaprabhavilokam';
const String urlUpdateSajjan = baseUrlAPI + '/updatesajjanshaktibyid';
const String urlUpdateAnyaPrabhavi = baseUrlAPI + '/updateAnyaprabhavilokambyid';
const String urlChangeGeoForSajjanAnya = baseUrlAPI + '/changeGeoForSajjanAnya';
const String urlCheckMobileNoExists = baseUrlAPI + '/checkmobilenoexits';
const String urlSwayamsevakNivasSthanCount = baseUrlAPI + '/swayamsevaknivissthancount';
//////////////////////////////////////////////////////////////////////////////////////////
const String patchSuffix = '';
const String dbVersion = '8';
const int shaakhaaFrequencyDaily = 34;
const int shaakhaaFrequencyWeekly = 35;
const int shaakhaaFrequencyMonthly = 36;
const int baalSanyuktaVayogatID = 37;
const int tarunVidyaarthiVayogatID = 38;
const int tarunVyavasaayeeVayogatID = 39;
const int proudhaVyavasaayeeVayogatID = 40;
const int abPratinidhiSabhaa = 233;
const int praantikBaithak1 = 234;
const int praantikBaithak2 = 235;
// const int prachaarakBaithak = 236;
// const int kaaryakaariMandalBaithak = 237;
const int prachaarakBaithak = 238;
// const int kaaryakaariMandalBaithak = 242;

Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

Map<String, String> months = {'1': 'Jan', '2': 'Feb', '3': 'Mar', '4': 'Apr', '5': 'May', '6': 'Jun', '7': 'Jul', '8': 'Aug', '9': 'Sept', '10': 'Oct', '11': 'Nov', '12': 'Dec'};

Map<String, String> vaarshikotsavMonths = {
  '0': 'NotConducted',
  '1': 'January',
  '2': 'February',
  '3': 'March',
  '4': 'April',
  '5': 'May',
  '6': 'June',
  '7': 'July',
  '8': 'August',
  '9': 'September',
  '10': 'October',
  '11': 'November',
  '12': 'December',
};

int levelId = int.tryParse(Statics.userDetails["LevelID"]?.toString() ?? "0") ?? 0;

Map<String, dynamic> userDetails = {
  'userID': '',
  'MobileNumber': '',
  'languagePreference': 'Marathi',
  'isAuthorized': false,
  'isFirstLogin': false,
  'DaayitvaGeoUnitID': '',
  'DaayitvaGeoUnitName': '',
  'DaayitvaName': '',
  'LevelID': '',
  'LevelName': '',
  //'LevelNameForDisplay': '',
  'FullName': '',
  'isUpdatedVersion': false,
  'LinkedVastiID': '',
  'LinkedVastiName': '',
  'LinkedGraamID': '',
  'LinkedGraamName': '',
  'LinkedShaakhaaID': '',
  'LinkedShaakhaaName': '',
  'LinkedGeoUnitHierarchy': '',
  'LastLoginTimeStamp': '',
  'isLoggedIn': 'false',
  'IsPravaasiKaaryakartaa': false,
  'ShowShakhaSaptaha': '',
  'ShowPustika': '',
  'isvistaruser': '',
  'can_edit': '',
  'DaayitvaNameforshow': '',
  'DaayitvaId': '',
};

Map<String, dynamic> abhiyaanUserDetails = {
  "isEmpty": false,
  "AbhiyaDaayitvaID": 0,
  "AbhiyanSwayamsevakID": 0,
  "DaayityaName": "",
  "Email": "",
  "FullName": "",
  "GeoUnitID": 0,
  "GeoUnitName": "",
  "LevelName": "",
  "MobileNumber": "",
  "ParentBhaagID": 0,
  "ParentMahaanagarID": 0,
  "ParentMandalID": 0,
  "ParentNagarID": 0,
  "ParentVibhaagID": 0,
  "PreferredLanguageCode": "",
  "PreferredLanguageID": 0
};

Map<String, dynamic> levels = {
  'KshetraLevelID': '',
  'PraantLevelID': '',
  'MahaanagarLevelID': '',
  'VibhaagLevelID': '',
  'BhaagLevelID': '',
  'ShaharLevelID': '',
  'NagarLevelID': '',
  'UpaNagarLevelID': '',
  'MandalLevelID': '',
  'GraamLevelID': '',
  'VastiLevelID': '',
  'ShaakhaaLevelID': '',
};

Map<String, dynamic> abhiyaanGeoLevels = {
  'KshetraLevelID': '',
  'PraantLevelID': '',
  'MahaanagarLevelID': '',
  'VibhaagLevelID': '',
  'BhaagLevelID': '',
  'ShaharLevelID': '',
  'NagarLevelID': '',
  'MandalLevelID': '',
  'GraamLevelID': '',
  'VastiLevelID': '',
  'ShaakhaaLevelID': '',
};

Map<String, dynamic> dashboardData = {
  'ShishuCount': '',
  'BaalCount': '',
  'TarunVidyaarthiCount': '',
  'TarunVyavasaayeeCount': '',
  'ProudhaVyavasaayeeCount': '',
  'UnknownAgeCount': '',
  'TrutiyaVarshaShikshitCount': '',
  'DwitiyaVarshaShikshitCount': '',
  'PrathamVarshaShikshitCount': '',
  'PraathamikShikshitCount': '',
  'NoShikshanCount': '',
  'ShaakhaaKaaryakartaaCount': '',
  'VastiKaaryakartaaCount': '',
  'GraamKaaryakartaaCount': '',
  'MandalKaaryakartaaCount': '',
  'NagarKaaryakartaaCount': '',
  'ShaharKaaryakartaaCount': '',
  'BhaagKaaryakartaaCount': '',
  'VibhaagKaaryakartaaCount': '',
  'MahaanagarKaaryakartaaCount': '',
  'PraantKaaryakartaaCount': '',
  'Notificationcount': '',
  'KshetraKaaryakartaaCount': '',
  'PravaseeKaaryakartaaCount': '',
  'GatividhiKaaryakartaaCount': '',
  'AayaamKaaryakartaaCount': '',
  'SanghaPreritSansthaaKaaryakartaaCount': '',
  'TotalKaaryakartaaCount': '',
  'SocialOrganizationKaaryakartaaCount': '',
  'PratidnyitCount': '',
  'TotalSwayamsevakCount': '',
};

Map<String, dynamic> packageInfo = {'versionNumber': '', 'buildnumber': ''};

// List<ShaakhaaVruttaBAL> lstShaakhaaVrutta = [];

List<DashboardSadyaSthitiDataBAL> lstdashboardSadyaSthitiData = [];
List<GatividhiKaaryakartaaCountBAL> lstGatividhiKaaryakartaa = [];
List<AayaamKaaryakartaaCountBAL> lstAayaamKaaryakartaa = [];
List<PreritKaaryakartaaCountBAL> lstPreritKaaryakartaa = [];
List<SocialOrgKaaryakartaaCountBAL> lstSocialOrgKaaryakartaa = [];
List<StudentCategoryCountBAL> lstStudentCategory = [];
List<VyavasaayeeCategoryCountBAL> lstVyavasaayeeCategory = [];
List<YesterdayVruttaDetailBAL> lstYesterdayVruttaDetail = [];
List<YesterdayVruttaSummaryBAL> lstYesterdayVruttaSummary = [];
List<DashboardSadyaSthitiDataBAL> lstYesterdayPraantData = [];
List<SankalpByAadhaarBAL> lstSankalpByAadhaarData = [];
List<BhaugolikVistaarBAL> lstBhaugolikVistaar = [];
// List<BhaugolikVistaarBAL> lstLastMonthBhaugolikVistaar = [];
List<AppVersionBAL> lstAppVersion = [];

List<DashboardSadyaSthitiDataBAL> tgLstdashboardSadyaSthitiData = [];
List<GatividhiKaaryakartaaCountBAL> tgLstGatividhiKaaryakartaa = [];
List<AayaamKaaryakartaaCountBAL> tgLstAayaamKaaryakartaa = [];
List<PreritKaaryakartaaCountBAL> tgLstPreritKaaryakartaa = [];
List<SocialOrgKaaryakartaaCountBAL> tgLstSocialOrgKaaryakartaa = [];
List<StudentCategoryCountBAL> tgLstStudentCategory = [];
List<VyavasaayeeCategoryCountBAL> tgLstVyavasaayeeCategory = [];
List<YesterdayVruttaDetailBAL> tgLstYesterdayVruttaDetail = [];
List<YesterdayVruttaSummaryBAL> tgLstYesterdayVruttaSummary = [];
List<SankalpByAadhaarBAL> tgLstSankalpByAadhaarData = [];
List<BhaugolikVistaarBAL> tgLstBhaugolikVistaar = [];
// List<BhaugolikVistaarBAL> tgLstLastMonthBhaugolikVistaar = [];

// String getLabel(String key) {
//   if (userDetails['languagePreference'] == 'English')
//     return resEnglish[key].toString();
//   if (userDetails['languagePreference'] == 'Marathi')
//     return resMarathi[key].toString();
//   if (userDetails['languagePreference'] == 'Hindi')
//     return resHindi[key].toString();
//   return resMarathi[key].toString();
// }

int currentLang() {
  String language = userDetails['languagePreference'];
  if (language == 'Marathi') {
    return 0;
  }
  if (language == 'Hindi') {
    return 1;
  }

  if (language == 'English') {
    return 2;
  }

  // Default to Marathi if language not matched
  return 0;
}

String getLabel(String key, {bool returnKey = false}) {
  // final language = "English";
  // final language = "Hindi";
  // final language = "Marathi";
  final language = userDetails['languagePreference'].toString();

  final resources = switch (language) {
    'English' => resEnglish,
    'Hindi' => resHindi,
    'Marathi' => resMarathi,
    _ => resMarathi,
  };

  final label = resources[key]?.trim();

  if (label != null && label.isNotEmpty) {
    return label;
  }

  final marathiLabel = resMarathi[key]?.trim();

  if (marathiLabel != null && marathiLabel.isNotEmpty) {
    return marathiLabel;
  }

  return returnKey ? key : '--';
}

String getLocalizedValue({
  String? english,
  String? hindi,
  String? marathi,
  String? fallback,
  String? language,
}) {
  final lang = (language ?? userDetails['languagePreference']?.toString() ?? 'Marathi').trim().toLowerCase();
  if (lang == 'english' || lang == 'en') {
    if (english != null && english.trim().isNotEmpty) return english.trim();
  } else if (lang == 'hindi' || lang == 'hi') {
    if (hindi != null && hindi.trim().isNotEmpty) return hindi.trim();
  } else if (lang == 'marathi' || lang == 'mr') {
    if (marathi != null && marathi.trim().isNotEmpty) return marathi.trim();
  }

  // Fallback order: Marathi -> English -> Hindi -> fallback
  if (marathi != null && marathi.trim().isNotEmpty) return marathi.trim();
  if (english != null && english.trim().isNotEmpty) return english.trim();
  if (hindi != null && hindi.trim().isNotEmpty) return hindi.trim();
  return fallback?.trim() ?? '';
}

Size getDeviceSize(BuildContext context) {
  return MediaQuery.of(
    context,
    //nullOk: true,
  ).size;
}

Future<bool> isInternetConnected({bool showToast = true}) async {
  // final Connectivity _connectivity = Connectivity();
  // ConnectivityResult result = await _connectivity.checkConnectivity();
  // if (result == ConnectivityResult.mobile ||
  //     result == ConnectivityResult.wifi) {
  //   if (await DataConnectionChecker().hasConnection) return true;
  // }
  // return false;

  // Delegates directly to NetworkProvider's cached reachability
  final isOnline = await NetworkProvider.instance.confirmReachable();
  if (!isOnline && showToast) {
    Statics.showToast(Statics.getLabel('internetNotConnected'));
  }
  return isOnline;

  /*try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      return true;
    } else {
      if (showToast) Statics.showToast(Statics.getLabel('internetNotConnected'));
      return false;
    }
  } on SocketException catch (_) {
    if (showToast) Statics.showToast(Statics.getLabel('internetNotConnected'));
    return false;
  }*/
}

void showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(getLabel('errorOccurred')),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          child: Text(getLabel('okay')),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
      ],
    ),
  );
}

void showConfirmationBox(BuildContext context, String message, String action, String val) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(Statics.getLabel('AskConfirmation')),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          child: Text(Statics.getLabel('ConfirmationYes')),
          onPressed: () async {
            if (action == "ResetPassword") {
              var data = await resetPassword(val);
              if (data == "Password Reset Successfully")
                showToast(getLabel('PasswordResetSuccessfully'));
              else
                showToast(getLabel('CouldNotResetPassword'));
            } else if (action == "DeleteMember") {
              var data = await deleteSoochiMembers(val);
              if (data == "Soochi Member Deleted Successfully ")
                showToast(getLabel('SoochiMemberDeletedSuccessfully'));
              else
                showToast(getLabel('CouldnotDeleteSoochiMember'));
            }
            Navigator.of(ctx).pop();
          },
        ),
        TextButton(
          child: Text(Statics.getLabel('ConfirmationNo')),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
      ],
    ),
  );
}

void showMessageDialog(BuildContext context, String message, {String title = ""}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title == "" ? getLabel('alert') : title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          child: Text(getLabel('okay')),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
      ],
    ),
  );
}

void showHelpDialog(BuildContext context, String message, String title, String videoLabel, String videoLink) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(getLabel(title)),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Html(data: message)])),
      actions: <Widget>[
        if (videoLabel != '')
          TextButton(
            child: Text(videoLabel),
            onPressed: () {
              //launch('https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4');
              //launch('https://drive.google.com/file/d/16bQa5O280mnBxT3w1PXXIpwIrdsWIx62/view?ts=633ea5fd');
              launch(videoLink);
              //launch(baseUrl + '/Images/1Hindi.mp4');
            },
          ),
        TextButton(
          child: Text(getLabel('okay')),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
      ],
    ),
  );
}

void showToast(var message, {Toast? toastLength}) {
  Fluttertoast.showToast(
      msg: message, toastLength: toastLength ?? Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM, timeInSecForIosWeb: 1, backgroundColor: Colors.black, textColor: Colors.white, fontSize: 16.0);
}

Future<void> populateUserDetailsMap() async {
  var result = await DatabaseHelper.getData('Select * from UserDataMaster;');
  var resultLevels = await DatabaseHelper.getData('Select * from LevelMaster;');
  final List<LevelMasterBAL> allLevels = resultLevels.map<LevelMasterBAL>((e) => LevelMasterBAL.fromMap(e)).toList();

  for (var element in result) {
    var uData = UserDataBAL.fromMap(element);
    userDetails['userID'] = uData.swayamsevakID.toString();
    userDetails['MobileNumber'] = uData.mobileNumber.toString();
    final dbLang = uData.preferredLanguageCode?.trim() ?? '';
    if (dbLang.isNotEmpty && dbLang != 'null') {
      userDetails['languagePreference'] = dbLang;
      userDetails['PreferredLanguageCode'] = dbLang;
      try {
        final pref = await SharedPreferences.getInstance();
        await pref.setString("languagePreference", dbLang);
      } catch (_) {}
    } else {
      userDetails['PreferredLanguageCode'] = '';
    }
    userDetails['PreferredLanguageID'] = uData.preferredLanguageID;
    userDetails['isAuthorized'] = true;
    userDetails['isLoggedIn'] = 'true';
    userDetails['isFirstLogin'] = uData.isFirstLogin;

    userDetails['DaayitvaGeoUnitID'] = uData.daayitvaGeoUnitID.toString();
    userDetails['DaayitvaName'] = uData.daayitvaName.toString();
    userDetails['DaayitvaId'] = uData.daayitvaID.toString();

    print(" Level Id >>>>>>>>>>>>>>>>>>>>>>>>>>> ${uData.levelID}");

    userDetails['LevelID'] = uData.levelID.toString();
    userDetails['LevelName'] = uData.levelName.toString();
    //userDetails['LevelNameForDisplay'] = uData.levelNameForDisplay.toString();
    userDetails['FullName'] = uData.fullName.toString();
    userDetails['isUpdatedVersion'] = true;

    userDetails['LinkedVastiID'] = uData.linkedVastiID.toString();
    userDetails['LinkedGraamID'] = uData.linkedGraamID.toString();
    userDetails['LinkedShaakhaaID'] = uData.linkedShaakhaaID.toString();
    userDetails['LinkedGeoUnitHierarchy'] = uData.linkedGeoUnitHierarchy.toString();
    userDetails['LastLoginTimeStamp'] = uData.lastLoginTimeStamp;
    userDetails['isLoggedIn'] = uData.isLoggedIn;
    userDetails['IsPravaasiKaaryakartaa'] = uData.isPravaasiKaaryakartaa;
    userDetails['ShowShakhaSaptaha'] = uData.showShakhaSaptaha;
    userDetails['ShowPustika'] = uData.showPustika;
    userDetails['isvistaruser'] = uData.isvistaruser;

    // Resolve localized master records locally without altering role-check strings
    GeoUnitMasterBAL? daayitvaGeoUnit;
    GeoUnitMasterBAL? linkedVasti;
    GeoUnitMasterBAL? linkedGraam;
    GeoUnitMasterBAL? linkedShaakhaa;
    LevelMasterBAL? levelMaster;
    DaayitvaMasterBAL? daayitvaMaster;

    try {
      for (final lvl in allLevels) {
        if (lvl.levelID == uData.levelID) {
          levelMaster = lvl;
          break;
        }
      }
      if ((uData.daayitvaGeoUnitID ?? 0) > 0) {
        daayitvaGeoUnit = await getGeoUnitsByID(uData.daayitvaGeoUnitID.toString());
      }
      if ((uData.linkedVastiID ?? 0) > 0) {
        linkedVasti = await getGeoUnitsByID(uData.linkedVastiID.toString());
      }
      if ((uData.linkedGraamID ?? 0) > 0) {
        linkedGraam = await getGeoUnitsByID(uData.linkedGraamID.toString());
      }
      if ((uData.linkedShaakhaaID ?? 0) > 0) {
        linkedShaakhaa = await getLocalShaakhaaByID(uData.linkedShaakhaaID!);
      }
      if ((uData.daayitvaID ?? 0) > 0) {
        final dList = await getDaayitvaLDB('', '', uData.daayitvaID.toString());
        if (dList.isNotEmpty) daayitvaMaster = dList.first;
      }
    } catch (_) {}

    UserSession.instance.setUserData(
      uData,
      daayitvaGeoUnit: daayitvaGeoUnit,
      linkedVasti: linkedVasti,
      linkedGraam: linkedGraam,
      linkedShaakhaa: linkedShaakhaa,
      levelMaster: levelMaster,
      daayitvaMaster: daayitvaMaster,
    );

    userDetails['DaayitvaGeoUnitName'] = UserSession.instance.daayitvaGeoUnitName;
    userDetails['DaayitvaNameforshow'] = UserSession.instance.daayitvaName;
    userDetails['LinkedVastiName'] = UserSession.instance.linkedVastiName;
    userDetails['LinkedGraamName'] = UserSession.instance.linkedGraamName;
    userDetails['LinkedShaakhaaName'] = UserSession.instance.linkedShaakhaaName;
  }

  levelId = int.tryParse(Statics.userDetails["LevelID"]?.toString() ?? "0") ?? 0;

  allLevels.forEach((lvlItem) {
    if (lvlItem.levelName == 'Kshetra') {
      levels['KshetraLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Praant') {
      levels['PraantLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Mahaanagar') {
      levels['MahaanagarLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Vibhaag') {
      levels['VibhaagLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Bhaag') {
      levels['BhaagLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Shahar') {
      levels['ShaharLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Nagar') {
      levels['NagarLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Mandal') {
      levels['MandalLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Graam') {
      levels['GraamLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Vasti') {
      levels['VastiLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelName == 'Shaakhaa') {
      levels['ShaakhaaLevelID'] = lvlItem.levelID.toString();
    } else if (lvlItem.levelID == 13) {
      levels['UpaNagarLevelID'] = lvlItem.levelID.toString();
    }
  });
}

Future<void> populateUserAbhiyaanDetailsMap() async {
  var result = await DatabaseHelper.getData('Select * from AbhiyanSwayamsevakData;');

  if (result.isEmpty) {
    abhiyaanUserDetails["isEmpty"] = true;
    UserSession.instance.setAbhiyaanUserData(null);
  } else {
    final resultLevels = await DatabaseHelper.getData('Select * from LevelMaster;');
    final allLevels = resultLevels.map<LevelMasterBAL>((e) => LevelMasterBAL.fromMap(e)).toList();

    for (var element in result) {
      var uData = AbhiyaanUserDataBAL.fromJson(element);
      GeoUnitMasterBAL? geoUnit;
      LevelMasterBAL? levelMaster;

      try {
        if ((uData.geoUnitID ?? 0) > 0) {
          geoUnit = await getGeoUnitsByID(uData.geoUnitID.toString());
        }
        final targetLevelId = geoUnit?.levelID;
        if (targetLevelId != null) {
          for (final lvl in allLevels) {
            if (lvl.levelID == targetLevelId) {
              levelMaster = lvl;
              break;
            }
          }
        } else if ((uData.levelName ?? '').isNotEmpty) {
          for (final lvl in allLevels) {
            if (lvl.levelName == uData.levelName || lvl.levelEnglish == uData.levelName || lvl.levelHindi == uData.levelName || lvl.levelMarathi == uData.levelName) {
              levelMaster = lvl;
              break;
            }
          }
        }
      } catch (_) {}

      UserSession.instance.setAbhiyaanUserData(uData, geoUnit: geoUnit, levelMaster: levelMaster);

      abhiyaanUserDetails['AbhiyaDaayitvaID'] = uData.abhiyaDaayitvaID;
      abhiyaanUserDetails['AbhiyanSwayamsevakID'] = uData.abhiyanSwayamsevakID;
      abhiyaanUserDetails['DaayityaName'] = uData.daayityaName;
      abhiyaanUserDetails['Email'] = uData.email;
      abhiyaanUserDetails['FullName'] = uData.fullName;
      abhiyaanUserDetails['GeoUnitID'] = uData.geoUnitID;

      abhiyaanUserDetails['GeoUnitName'] = UserSession.instance.abhiyaanGeoUnitName;
      abhiyaanUserDetails['LevelName'] = UserSession.instance.abhiyaanLevelName;
      abhiyaanUserDetails['MobileNumber'] = uData.mobileNumber;
      abhiyaanUserDetails['ParentBhaagID'] = uData.parentBhaagID;
      abhiyaanUserDetails['ParentMahaanagarID'] = uData.parentMahaanagarID;

      abhiyaanUserDetails['ParentMandalID'] = uData.parentMandalID;
      abhiyaanUserDetails['ParentNagarID'] = uData.parentNagarID;
      abhiyaanUserDetails['ParentVibhaagID'] = uData.parentVibhaagID;
      abhiyaanUserDetails['PreferredLanguageCode'] = uData.preferredLanguageCode;

      abhiyaanUserDetails['PreferredLanguageID'] = uData.preferredLanguageID;
      abhiyaanUserDetails["isEmpty"] = false;
    }
  }
}

Future<void> populateDashboardDetailsMap() async {
  var result = await DatabaseHelper.getData('Select * from HomeScreenData;');

  result.forEach((element) {
    var uData = DashboardDataBAL.fromMap(element);
    dashboardData["ShishuCount"] = uData.shishuCount.toString();
    dashboardData["BaalCount"] = uData.baalCount.toString();
    dashboardData["TarunVidyaarthiCount"] = uData.tarunVidyaarthiCount.toString();
    dashboardData["TarunVyavasaayeeCount"] = uData.tarunVyavasaayeeCount.toString();
    dashboardData["ProudhaVyavasaayeeCount"] = uData.proudhaVyavasaayeeCount.toString();
    dashboardData["UnknownAgeCount"] = uData.unknownAgeCount.toString();
    dashboardData["TrutiyaVarshaShikshitCount"] = uData.trutiyaVarshaShikshitCount.toString();
    dashboardData["DwitiyaVarshaShikshitCount"] = uData.dwitiyaVarshaShikshitCount.toString();
    dashboardData["PrathamVarshaShikshitCount"] = uData.prathamVarshaShikshitCount.toString();
    dashboardData["PraathamikShikshitCount"] = uData.praathamikShikshitCount.toString();
    dashboardData["NoShikshanCount"] = uData.noShikshanCount.toString();
    dashboardData["ShaakhaaKaaryakartaaCount"] = uData.shaakhaaKaaryakartaaCount.toString();
    dashboardData["VastiKaaryakartaaCount"] = uData.vastiKaaryakartaaCount.toString();
    dashboardData["GraamKaaryakartaaCount"] = uData.graamKaaryakartaaCount.toString();
    dashboardData["MandalKaaryakartaaCount"] = uData.mandalKaaryakartaaCount.toString();
    dashboardData["NagarKaaryakartaaCount"] = uData.nagarKaaryakartaaCount.toString();
    dashboardData["ShaharKaaryakartaaCount"] = uData.shaharKaaryakartaaCount.toString();
    dashboardData["BhaagKaaryakartaaCount"] = uData.bhaagKaaryakartaaCount.toString();
    dashboardData["VibhaagKaaryakartaaCount"] = uData.vibhaagKaaryakartaaCount.toString();
    dashboardData["MahaanagarKaaryakartaaCount"] = uData.mahaanagarKaaryakartaaCount.toString();
    dashboardData["PraantKaaryakartaaCount"] = uData.praantKaaryakartaaCount.toString();
    dashboardData["Notificationcount"] = uData.notificationCount.toString();
    dashboardData["KshetraKaaryakartaaCount"] = uData.kshetraKaaryakartaaCount.toString();
    dashboardData["PravaseeKaaryakartaaCount"] = uData.pravaseeKaaryakartaaCount.toString();
    dashboardData["GatividhiKaaryakartaaCount"] = uData.gatividhiKaaryakartaaCount.toString();
    dashboardData["AayaamKaaryakartaaCount"] = uData.aayaamKaaryakartaaCount.toString();
    dashboardData["SanghaPreritSansthaaKaaryakartaaCount"] = uData.sanghaPreritSansthaaKaaryakartaaCount.toString();
    dashboardData["TotalKaaryakartaaCount"] = uData.totalKaaryakartaaCount.toString();
    dashboardData["SocialOrganizationKaaryakartaaCount"] = uData.socialOrganizationKaaryakartaaCount.toString();
    dashboardData["PratidnyitCount"] = uData.pratidnyitCount.toString();
    dashboardData["DailyShaakhaaKaaryakartaaCount"] = uData.dailyShaakhaaKaaryakartaaCount.toString();
    dashboardData["SaaptaahikMilanKaaryakartaaCount"] = uData.saaptaahikMilanKaaryakartaaCount.toString();
    dashboardData["MaasikMilanKaaryakartaaCount"] = uData.maasikMilanKaaryakartaaCount.toString();
    dashboardData["AkhilBhaaratiyaKaaryakartaaCount"] = uData.akhilBhaaratiyaKaaryakartaaCount.toString();
    dashboardData["TotalSwayamsevakCount"] = uData.totalSwayamsevakCount.toString();
  });
}

Future<List<StaticMasterBAL>> getStaticLDB(String entityType) async {
  print("getStaticLDB == $entityType");
  List<StaticMasterBAL> _staticMaster = [];

  var sqlQuery = "Select * from StaticMaster Where EntityType='" + entityType + "' ORDER BY DisplaySequence;";

  log(sqlQuery);

  var result = await DatabaseHelper.getData(sqlQuery);
  // log("resultresult =-=->  ${result}");
  result.forEach((element) {
    var info = StaticMasterBAL.fromMap(element);
    _staticMaster.add(info);
  });
  log("_staticMaster.length >>>> ${_staticMaster.length}");
  return _staticMaster;
}

Future<List<StaticMasterBAL>> getKrayakramList() async {
  List<StaticMasterBAL> _karyakramList = [];

  var sqlQuery = "select * from StaticMaster where EntityType='shaakhapustika';";

  log(sqlQuery);

  var result = await DatabaseHelper.getData(sqlQuery);
  // log("resultresult =-=->  ${result}");
  result.forEach((element) {
    var info = StaticMasterBAL.fromMap(element);
    _karyakramList.add(info);
  });
  return _karyakramList;
}

Future<List<StateMasterBAL>> getStateLDB(String type) async {
  List<StateMasterBAL> _stateMaster = [];
  try {
    var result = await DatabaseHelper.getData(
      "Select * from StateMaster" + (type == "Current" ? " Where StateName = 'MAHARASHTRA' OR  StateName = 'GOA' OR StateName = 'महाराष्ट्र' OR StateName = 'गोवा';" : ";"),
    );

    result.forEach((element) {
      var info = StateMasterBAL.fromMap(element);
      _stateMaster.add(info);
    });
  } on Exception catch (error) {
    showToast(error);
  }
  return _stateMaster;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitsLDB(String levelID, String unitName) async {
  List<GeoUnitMasterBAL> _geoUnitMasterBAL = [];
  var result;

  result = await DatabaseHelper.getData(
    "Select GeoUnitMaster.* , " +
        " CASE GeoUnitMaster.LevelID WHEN 9 THEN GeoUnitMaster.GeoUnitName  " +
        " WHEN 8 THEN GeoUnitMaster.GeoUnitName || '-' ||Mahaanagar.GeoUnitName  " +
        " WHEN 7 THEN GeoUnitMaster.GeoUnitName || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName " +
        " WHEN 6 THEN GeoUnitMaster.GeoUnitName || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName " +
        " WHEN 5 THEN GeoUnitMaster.GeoUnitName || '-' || IFNULL(Nagar.GeoUnitName,'') || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName  " +
        " WHEN 4 THEN GeoUnitMaster.GeoUnitName || '-' || IFNULL(Shahar.GeoUnitName,'') || '-' || IFNULL(Nagar.GeoUnitName,'') || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName " +
        " WHEN 3 THEN GeoUnitMaster.GeoUnitName || '-' || IFNULL(Mandal.GeoUnitName,'') || '-' || IFNULL(Shahar.GeoUnitName,'') || '-' || IFNULL(Nagar.GeoUnitName,'') || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName  " +
        " WHEN 2 THEN GeoUnitMaster.GeoUnitName || (CASE WHEN GeoUnitMaster.HasGraaminKshetra THEN '-' || IFNULL(Mandal.GeoUnitName,'') || '-' || IFNULL(Shahar.GeoUnitName,'')  ELSE '' END) || '-' || IFNULL(Nagar.GeoUnitName,'') || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName  " +
        " WHEN 1 THEN GeoUnitMaster.GeoUnitName || '-' || IFNULL(Vasti.GeoUnitName,'') || (CASE WHEN GeoUnitMaster.HasGraaminKshetra THEN '-' || IFNULL(Graam.GeoUnitName,'') || '-' || IFNULL(Mandal.GeoUnitName,'') || '-' || IFNULL(Shahar.GeoUnitName,'') ELSE '' END) || '-' || IFNULL(Nagar.GeoUnitName,'') || '-' || Bhaag.GeoUnitName " +
        " || '-' || Vibhaag.GeoUnitName || '-' ||Mahaanagar.GeoUnitName  " +
        " ELSE  GeoUnitMaster.GeoUnitName END as FullName from GeoUnitMaster " +
        " LEFT JOIN LevelMaster ON LevelMaster.LevelID = GeoUnitMaster.LevelID " +
        " LEFT JOIN GeoUnitMaster AS Kshetra ON Kshetra.GeoUnitID = GeoUnitMaster.ParentKshetraID " +
        " LEFT JOIN GeoUnitMaster AS Praant ON Praant.GeoUnitID = GeoUnitMaster.ParentPraantID " +
        " LEFT JOIN GeoUnitMaster AS Mahaanagar ON Mahaanagar.GeoUnitID = GeoUnitMaster.ParentMahaanagarID " +
        " LEFT JOIN GeoUnitMaster AS Vibhaag ON Vibhaag.GeoUnitID = GeoUnitMaster.ParentVibhaagID " +
        " LEFT JOIN GeoUnitMaster AS Bhaag ON Bhaag.GeoUnitID = GeoUnitMaster.ParentBhaagID " +
        " LEFT JOIN GeoUnitMaster AS Nagar ON Nagar.GeoUnitID = GeoUnitMaster.ParentNagarID " +
        " LEFT JOIN GeoUnitMaster AS Shahar ON Shahar.GeoUnitID = GeoUnitMaster.ParentShaharID " +
        " LEFT JOIN GeoUnitMaster AS Mandal ON Mandal.GeoUnitID = GeoUnitMaster.ParentMandalID " +
        " LEFT JOIN GeoUnitMaster AS Graam ON Graam.GeoUnitID = GeoUnitMaster.ParentGraamID " +
        " LEFT JOIN GeoUnitMaster AS Vasti ON Vasti.GeoUnitID = GeoUnitMaster.ParentVastiID " +
        " where GeoUnitMaster.LevelID = " +
        levelID +
        (unitName == "" ? "" : " AND GeoUnitMaster.GeoUnitName LIKE \'$unitName%\'") +
        ";",
  );

  result.forEach((element) {
    var info = GeoUnitMasterBAL.fromJson(element);
    _geoUnitMasterBAL.add(info);
  });
  return _geoUnitMasterBAL;
}

Future<List<LevelMasterBAL>> getLevelLDB() async {
  List<LevelMasterBAL> _levelMasterBAL = [];
  var result = await DatabaseHelper.getData("Select * from LevelMaster;");

  result.forEach((element) {
    var info = LevelMasterBAL.fromMap(element);
    _levelMasterBAL.add(info);
  });

  return _levelMasterBAL;
}

Future<List<AayaamMasterBAL>> getAayamLDB() async {
  List<AayaamMasterBAL> _aayamMasterBAL = [];
  var result = await DatabaseHelper.getData("Select * from AayaamMaster;");

  result.forEach((element) {
    var info = AayaamMasterBAL.fromMap(element);
    _aayamMasterBAL.add(info);
  });

  return _aayamMasterBAL;
}

Future<List<GatividhiMasterBAL>> getGatividhiLDB() async {
  List<GatividhiMasterBAL> _gatividhiMasterBAL = [];
  var result = await DatabaseHelper.getData("Select * from GatividhiMaster;");

  result.forEach((element) {
    var info = GatividhiMasterBAL.fromMap(element);
    _gatividhiMasterBAL.add(info);
  });

  return _gatividhiMasterBAL;
}

Future<Map<int, GatividhiMasterBAL>> getGatividhiMapLDB() async {
  final list = await getGatividhiLDB();
  return {
    for (final item in list)
      if (item.gatividhiID != null) item.gatividhiID!: item
  };
}

Future<Map<int, AayaamMasterBAL>> getAayaamMapLDB() async {
  final list = await getAayamLDB();
  return {
    for (final item in list)
      if (item.aayaamID != null) item.aayaamID!: item
  };
}

Future<Map<int, StaticMasterBAL>> getStaticMapLDB() async {
  final result = await DatabaseHelper.getData("Select * from StaticMaster;");
  final Map<int, StaticMasterBAL> map = {};
  for (final element in result) {
    final info = StaticMasterBAL.fromMap(element);
    if (info.staticID != null) {
      map[info.staticID!] = info;
    }
  }
  return map;
}

String getLocalizedGatividhi(Map<int, GatividhiMasterBAL> map, int? id, String? fallback) {
  if (id != null && map.containsKey(id)) {
    final name = map[id]!.localizedGatividhiName;
    if (name.isNotEmpty) return name;
  }
  return fallback ?? '';
}

String getLocalizedAayaam(Map<int, AayaamMasterBAL> map, int? id, String? fallback) {
  if (id != null && map.containsKey(id)) {
    final name = map[id]!.localizedAayaamName;
    if (name.isNotEmpty) return name;
  }
  return fallback ?? '';
}

String getLocalizedStatic(Map<int, StaticMasterBAL> map, int? id, String? fallback) {
  if (id != null && map.containsKey(id)) {
    final name = map[id]!.localizedCodeForDisplay;
    if (name.isNotEmpty) return name;
  }
  return fallback ?? '';
}

const Map<String, String> _sansthaLabelKeys = {
  "धार्मिक": "dhaarmik",
  "सामाजिक": "saamaajik",
  "शैक्षणिक": "saiksanik",
  "सेवा": "seva",
  "सांस्कृतिक": "saanskrtik",
  "अन्य": "otherEnter",
};

String getLocalizedSansthaType(String? rawValue) {
  if (rawValue == null || rawValue.isEmpty) return rawValue ?? '';
  final key = _sansthaLabelKeys[rawValue];
  return key != null ? getLabel(key) : rawValue;
}

const Map<String, String> _genderForWhomLabelKeys = {
  "महिला": "Female",
  "पुरुष": "Male",
  "दोघांसाठी": "forBoth",
};

String getLocalizedGenderForWhom(String? rawValue) {
  if (rawValue == null || rawValue.isEmpty) return rawValue ?? '';
  final key = _genderForWhomLabelKeys[rawValue];
  return key != null ? getLabel(key) : rawValue;
}

const Map<String, String> _visheshTypeLabelKeys = {
  "अनुकूल": "favorable",
  "प्रतिकूल": "unfavorable",
  "तटस्थ": "neutral",
  "संघाशी जुडू इच्छितात": "wantToJoinSangh",
  "जुने स्वयंसेवक": "oldSwayamsevak",
  "अन्य": "otherEnter",
};

String getLocalizedVisheshType(String? rawValue) {
  if (rawValue == null || rawValue.isEmpty) return rawValue ?? '';
  final key = _visheshTypeLabelKeys[rawValue];
  return key != null ? getLabel(key) : rawValue;
}

const Map<String, String> _abhiyaanDaayitvaLabelKeys = {
  "अभियान प्रमुख": "abhiyaanPramukhKey",
  "अभियान सह प्रमुख": "abhiyaanSahPramukh",
  "अभियान टोळी सदस्य": "abhiyaanToliSadasya",
};

String getLocalizedAbhiyaanDaayitva(String? rawValue) {
  if (rawValue == null || rawValue.isEmpty) return rawValue ?? '';
  final key = _abhiyaanDaayitvaLabelKeys[rawValue];
  return key != null ? getLabel(key) : rawValue;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevel(String levelID) async {
  var result = await DatabaseHelper.getData('Select * from GeoUnitMaster WHERE LevelID=' + levelID + '  ORDER BY GeoUnitMaster.DisplaySequence;');

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

//===================================================================================================================================================================
Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevelAndParentForVasti(String levelID, String parentID, String parentType, String pattern) async {
  String? add = '';
  if (levelID == "9") {
    add = " AND GeoUnitID in  (select ParentMahaanagarID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "8") {
    add = " AND  GeoUnitID in  (select ParentVibhaagID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "7") {
    add = " AND GeoUnitID in  (select ParentBhaagID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "6") {
    add = " AND GeoUnitID in  (select ParentNagarID from GeoUnitMaster where LevelID=2)";
  }

  if (parentID == '') parentID = '0';
  String strSql = "Select * from GeoUnitMaster WHERE LevelID=" +
      levelID +
      add +
      (parentType != ""
          ? parentType == "Praant"
              ? " AND ParentPraantID=" + parentID
              : parentType == "Mahaanagar"
                  ? " AND ParentMahaanagarID=" + parentID
                  : parentType == "Vibhaag"
                      ? " AND COALESCE(ParentVibhaagID,0)=" + parentID
                      : parentType == "Bhaag"
                          ? " AND ParentBhaagID=" + parentID
                          : parentType == "Shahar"
                              ? " AND ParentShaharID=" + parentID
                              : parentType == "Nagar"
                                  ? " AND ParentNagarID=" + parentID
                                  : parentType == "upnagarUpkhanda"
                                      ? " AND ParentUpaNagarID=" + parentID
                                      : parentType == "Mandal"
                                          ? " AND ParentMandalID=" + parentID
                                          : parentType == "Graam"
                                              ? " AND ParentGraamID=" + parentID
                                              : parentType == "Vasti"
                                                  ? " AND ParentVastiID=" + parentID
                                                  : ""
          : "") +
      (pattern == "" ? "" : " AND GeoUnitMaster.GeoUnitName LIKE \'$pattern%\'") +
      " ORDER BY GeoUnitMaster.DisplaySequence;";
  // print("strSql ==> $strSql");
  var result = await DatabaseHelper.getData(strSql);

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevelAndParentForMandal(String levelID, String parentID, String parentType, String pattern) async {
  String? add = '';
  if (levelID == "9") {
    // add = "AND GeoUnitID in  (select ParentMahaanagarID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "8") {
    add = " AND  GeoUnitID in  (select ParentVibhaagID from GeoUnitMaster where LevelID=4)";
  } else if (levelID == "7") {
    add = " AND GeoUnitID in  (select ParentBhaagID from GeoUnitMaster where LevelID=4)";
  } else if (levelID == "6") {
    add = " AND GeoUnitID in  (select ParentNagarID from GeoUnitMaster where LevelID=4)";
    // } else if (levelID == "13") {
    //   add = " AND GeoUnitID in  (select ParentUpaNagarID from GeoUnitMaster where LevelID=13)";
  }

  if (parentID == '') parentID = '0';
  String strSql = "Select * from GeoUnitMaster WHERE LevelID=" +
      levelID +
      add +
      (parentType != ""
          ? parentType == "Praant"
              ? " AND ParentPraantID=" + parentID
              : parentType == "Mahaanagar"
                  ? " AND ParentMahaanagarID=" + parentID
                  : parentType == "Vibhaag"
                      ? " AND COALESCE(ParentVibhaagID,0)=" + parentID
                      : parentType == "Bhaag"
                          ? " AND ParentBhaagID=" + parentID
                          : parentType == "Shahar"
                              ? " AND ParentShaharID=" + parentID
                              : parentType == "Nagar"
                                  ? " AND ParentNagarID=" + parentID
                                  : parentType == "upnagarUpkhanda"
                                      ? " AND ParentUpaNagarID=" + parentID
                                      : parentType == "Mandal"
                                          ? " AND ParentMandalID=" + parentID
                                          : parentType == "Graam"
                                              ? " AND ParentGraamID=" + parentID
                                              : parentType == "Vasti"
                                                  ? " AND ParentVastiID=" + parentID
                                                  : ""
          : "") +
      (pattern == "" ? "" : " AND GeoUnitMaster.GeoUnitName LIKE \'$pattern%\'") +
      " ORDER BY GeoUnitMaster.DisplaySequence;";
  // print("strSql ==> $strSql");
  var result = await DatabaseHelper.getData(strSql);

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevelAndParentForUpnagar(String levelID, String parentID, String parentType, String pattern) async {
  String? add = '';
  if (levelID == "9") {
    // add = "AND GeoUnitID in  (select ParentMahaanagarID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "8") {
    add = " AND  GeoUnitID in  (select ParentVibhaagID from GeoUnitMaster where LevelID=13)";
  } else if (levelID == "7") {
    add = " AND GeoUnitID in  (select ParentBhaagID from GeoUnitMaster where LevelID=13)";
  } else if (levelID == "6") {
    add = " AND GeoUnitID in  (select ParentNagarID from GeoUnitMaster where LevelID=13)";
  }

  if (parentID == '') parentID = '0';
  String strSql = "Select * from GeoUnitMaster WHERE LevelID=" +
      levelID +
      add +
      (parentType != ""
          ? parentType == "Praant"
              ? " AND ParentPraantID=" + parentID
              : parentType == "Mahaanagar"
                  ? " AND ParentMahaanagarID=" + parentID
                  : parentType == "Vibhaag"
                      ? " AND COALESCE(ParentVibhaagID,0)=" + parentID
                      : parentType == "Bhaag"
                          ? " AND ParentBhaagID=" + parentID
                          : parentType == "Shahar"
                              ? " AND ParentShaharID=" + parentID
                              : parentType == "Nagar"
                                  ? " AND ParentNagarID=" + parentID
                                  : parentType == "upnagarUpkhanda"
                                      ? " AND ParentUpaNagarID=" + parentID
                                      : parentType == "Mandal"
                                          ? " AND ParentMandalID=" + parentID
                                          : parentType == "Graam"
                                              ? " AND ParentGraamID=" + parentID
                                              : parentType == "Vasti"
                                                  ? " AND ParentVastiID=" + parentID
                                                  : ""
          : "") +
      (pattern == "" ? "" : " AND GeoUnitMaster.GeoUnitName LIKE \'$pattern%\'") +
      " ORDER BY GeoUnitMaster.DisplaySequence;";
  // print("strSql ==> $strSql");
  var result = await DatabaseHelper.getData(strSql);

  // print(strSql);

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevelAndParentForShaakhaa(String levelID, String parentID, String parentType, String pattern) async {
  String? add = '';
  if (levelID == "9") {
    // add = "AND GeoUnitID in  (select ParentMahaanagarID from GeoUnitMaster where LevelID=2)";
  } else if (levelID == "8") {
    add = " AND  GeoUnitID in  (select ParentVibhaagID from GeoUnitMaster where LevelID=1)";
  } else if (levelID == "7") {
    add = " AND GeoUnitID in  (select ParentBhaagID from GeoUnitMaster where LevelID=1)";
  } else if (levelID == "6") {
    add = " AND GeoUnitID in  (select ParentNagarID from GeoUnitMaster where LevelID=1)";
  } else if (levelID == "4") {
    add = " AND GeoUnitID in  (select ParentMandalID from GeoUnitMaster where LevelID=1)";
  } else if (levelID == "3") {
    add = " AND GeoUnitID in  (select ParentgraamID from GeoUnitMaster where LevelID=1)";
  } else if (levelID == "2") {
    add = " AND GeoUnitID in  (select ParentvastiID from GeoUnitMaster where LevelID=1)";
  }

  if (parentID == '') parentID = '0';
  String strSql = "Select * from GeoUnitMaster WHERE LevelID=" +
      levelID +
      add +
      (parentType != ""
          ? parentType == "Praant"
              ? " AND ParentPraantID=" + parentID
              : parentType == "Mahaanagar"
                  ? " AND ParentMahaanagarID=" + parentID
                  : parentType == "Vibhaag"
                      ? " AND COALESCE(ParentVibhaagID,0)=" + parentID
                      : parentType == "Bhaag"
                          ? " AND ParentBhaagID=" + parentID
                          : parentType == "Shahar"
                              ? " AND ParentShaharID=" + parentID
                              : parentType == "Nagar"
                                  ? " AND ParentNagarID=" + parentID
                                  : parentType == "upnagarUpkhanda"
                                      ? " AND ParentUpaNagarID=" + parentID
                                      : parentType == "Mandal"
                                          ? " AND ParentMandalID=" + parentID
                                          : parentType == "Graam"
                                              ? " AND ParentGraamID=" + parentID
                                              : parentType == "Vasti"
                                                  ? " AND ParentVastiID=" + parentID
                                                  : ""
          : "") +
      (pattern == "" ? "" : " AND GeoUnitMaster.GeoUnitName LIKE \'$pattern%\'") +
      " ORDER BY GeoUnitMaster.DisplaySequence;";
  // print("strSql ==> $strSql");
  var result = await DatabaseHelper.getData(strSql);

  // print(strSql);

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

Future<bool> isShaakhaaPresent(String? geounitid) async {
  if (geounitid == null || geounitid.isEmpty) return false;
  final strSql = "select * from GeoUnitMaster where LevelID=1 and (ParentGraamID=$geounitid OR ParentVastiID=$geounitid)";
  var result = await DatabaseHelper.getData(strSql);

  return result.length != 0;
}

//===================================================================================================================================================================

Future<List<GeoUnitMasterBAL>> getGeoUnitsByLevelAndParent(String levelID, String parentID, String parentType, String pattern, {bool isAbhiyaan = false, bool isSankalpit = false}) async {
  // print("isabhiyaan >>>>>>>>>>>>>>>>>>>>>> $isAbhiyaan");
  if (parentID == '') parentID = '0';
  String strSql = "Select * from ${isAbhiyaan ? "AbhiyaanGeoUnitMaster" : "GeoUnitMaster"} WHERE LevelID=" +
      levelID +
      (isSankalpit ? " AND issankalpit=0" : "") +
      (parentType != ""
          ? parentType == "Praant"
              ? " AND ParentPraantID=" + parentID
              : parentType == "Mahaanagar"
                  ? " AND ParentMahaanagarID=" + parentID
                  : parentType == "Vibhaag"
                      ? " AND ParentVibhaagID=" + parentID
                      : parentType == "Bhaag"
                          ? " AND ParentBhaagID=" + parentID
                          : parentType == "Shahar"
                              ? " AND ParentShaharID=" + parentID
                              : parentType == "Nagar"
                                  ? " AND ParentNagarID=" + parentID
                                  : parentType == "upnagarUpkhanda"
                                      ? " AND ParentUpaNagarID=" + parentID
                                      : parentType == "Mandal"
                                          ? " AND ParentMandalID=" + parentID
                                          : parentType == "Graam"
                                              ? " AND ParentGraamID=" + parentID
                                              : parentType == "Vasti"
                                                  ? " AND ParentVastiID=" + parentID
                                                  : ""
          : "") +
      (pattern == "" ? "" : " AND ${isAbhiyaan ? "AbhiyaanGeoUnitMaster" : "GeoUnitMaster"}.GeoUnitName LIKE \'$pattern%\'") +
      " ORDER BY ${isAbhiyaan ? "AbhiyaanGeoUnitMaster" : "GeoUnitMaster"}.DisplaySequence;";
  // print("strSql ==> $strSql");
  var result = await DatabaseHelper.getData(strSql);

  List<GeoUnitMasterBAL> _geounitList = <GeoUnitMasterBAL>[];
  result.forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      "",
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    _geounitList.add(info);
  });
  return _geounitList;
}

Future<GeoUnitMasterBAL?> getGeoUnitsByID(String geoUnitID) async {
  var result = await DatabaseHelper.getData(
    " Select GeoUnitMaster.*,GeoUnitMaster.GeoUnitName || '-' || LevelMaster.LevelName AS FullName, LevelMaster.LevelName " +
        "  from GeoUnitMaster Left JOIN LevelMaster ON LevelMaster.LevelID = GeoUnitMaster.LevelID " +
        " WHERE GeoUnitID=" +
        geoUnitID +
        ";",
  );

  GeoUnitMasterBAL _geounit;

  if (result.isNotEmpty) {
    _geounit = GeoUnitMasterBAL(
      result[0]['GeoUnitID'],
      result[0]['PraantID'],
      result[0]['LevelID'],
      result[0]['isnew'] ?? 0,
      result[0]['anya'] ?? 0,
      result[0]['GeoUnitName'],
      result[0]['FullName'],
      result[0]['LevelName'],
      result[0]['GeoUnitName'],
      result[0]['DisplaySequence'],
      null,
      result[0]['ParentKshetraID'],
      result[0]['ParentPraantID'],
      result[0]['ParentMahaanagarID'],
      result[0]['ParentVibhaagID'],
      result[0]['ParentBhaagID'],
      result[0]['ParentNagarID'],
      result[0]['ParentShaharID'],
      result[0]['ParentMandalID'],
      result[0]['ParentVastiID'],
      result[0]['ParentGraamID'],
      result[0]['ParentUpaNagarID'],
      result[0]['issankalpit'],
      result[0]['canEdit'] ?? false,
      result[0]['GeoUnitNameEnglish'],
      result[0]['GeoUnitNameMarathi'],
      result[0]['GeoUnitNameHindi'],
    );
    return _geounit;
  } else {
    return null;
  }
}

Future<GeoUnitMasterBAL?> getLocalShaakhaaByID(int geoUnitID) async {
  var result = await DatabaseHelper.getData(" Select * from GeoUnitMaster a inner join ShaakhaListMaster b ON a.GeoUnitID = b.GeoUnitID WHERE ShaakhaaID=$geoUnitID;");

  log("GEO QUERY EXEC >>>>>>>>>>>>>>> ${geoUnitID}\n ${result.length}\n ${result.firstOrNull}");

  GeoUnitMasterBAL _geounit;

  if (result.isNotEmpty) {
    _geounit = GeoUnitMasterBAL(
      result[0]['GeoUnitID'],
      result[0]['PraantID'],
      result[0]['LevelID'],
      result[0]['isnew'] ?? 0,
      result[0]['anya'] ?? result[0]['IsAnya'] ?? result[0]['isanya'] ?? 0,
      result[0]['GeoUnitName'],
      result[0]['FullName'],
      result[0]['LevelName'],
      result[0]['GeoUnitName'],
      result[0]['DisplaySequence'],
      null,
      result[0]['ParentKshetraID'],
      result[0]['ParentPraantID'],
      result[0]['ParentMahaanagarID'],
      result[0]['ParentVibhaagID'],
      result[0]['ParentBhaagID'],
      result[0]['ParentNagarID'],
      result[0]['ParentShaharID'],
      result[0]['ParentMandalID'],
      result[0]['ParentVastiID'],
      result[0]['ParentGraamID'],
      result[0]['ParentUpaNagarID'],
      result[0]['issankalpit'],
      result[0]['canEdit'],
      result[0]['GeoUnitNameEnglish'],
      result[0]['GeoUnitNameMarathi'],
      result[0]['GeoUnitNameHindi'],
    );
    return _geounit;
  } else {
    return null;
  }
}

Future<int> getTableLength(String tableName) async {
  var result = await DatabaseHelper.getData(" SELECT COUNT(1) as count FROM $tableName");

  int count = Sqflite.firstIntValue(result) ?? 0;

  log("getTableLength >>>>>>>>>>>>>>> ${count}");

  return count;
}

Future<GeoUnitMasterBAL?> getLocalVistarShaakhaaByIDGeoMaster(int geoUnitID) async {
  var result = await DatabaseHelper.getData(
    " Select * from VistarShaakhaListMaster WHERE ShaakhaaID=$geoUnitID;",
  );

  log("GEO QUERY EXEC getLocalVistarShaakhaaByIDGeoMaster >>>>>>>>>>>>>>> ${geoUnitID}\n ${result.length}\n ${result.firstOrNull}");

  GeoUnitMasterBAL _geounit;

  if (result.isNotEmpty) {
    _geounit = GeoUnitMasterBAL(
      result[0]['GeoUnitID'],
      result[0]['PraantID'],
      result[0]['LevelID'],
      result[0]['isnew'] ?? 0,
      result[0]['anya'] ?? result[0]['IsAnya'] ?? result[0]['isanya'] ?? 0,
      result[0]['GeoUnitName'],
      result[0]['FullName'],
      result[0]['LevelName'],
      result[0]['GeoUnitName'],
      result[0]['DisplaySequence'],
      null,
      result[0]['ParentKshetraID'],
      result[0]['ParentPraantID'],
      result[0]['ParentMahaanagarID'],
      result[0]['ParentVibhaagID'],
      result[0]['ParentBhaagID'],
      result[0]['ParentNagarID'],
      result[0]['ParentShaharID'],
      result[0]['ParentMandalID'],
      result[0]['ParentVastiID'],
      result[0]['ParentGraamID'],
      result[0]['ParentUpaNagarID'],
      result[0]['issankalpit'],
      result[0]['canEdit'],
      result[0]['GeoUnitNameEnglish'],
      result[0]['GeoUnitNameMarathi'],
      result[0]['GeoUnitNameHindi'],
    );
    return _geounit;
  } else {
    return null;
  }
}

Future<ShaakhaaList?> getLocalVistarShaakhaaByID(String geoUnitID) async {
  var result = await DatabaseHelper.getData(" Select * from VistarShaakhaListMaster WHERE ShaakhaaID=$geoUnitID;");

  log("GEO QUERY EXEC getLocalVistarShaakhaaByID >>>>>>>>>>>>>>> ${geoUnitID}\n ${result.length}\n ${result.firstOrNull}");

  if (result.isNotEmpty) {
    final _data = ShaakhaaList.fromJson(result.first);
    return _data;
  } else {
    return null;
  }
}

Future<List<DaayitvaMasterBAL>> getDaayitvaLDB(String _daayitvaForValue, String pattern, String _daayitvaValue) async {
  List<DaayitvaMasterBAL> _daayitvaMasterBAL = [];
  var result;
  if (_daayitvaValue != "") {
    result = await DatabaseHelper.getData("Select * from DaayitvaMaster WHERE DaayitvaID = " + _daayitvaValue + ";");
  } else if (_daayitvaForValue == "") {
    result = await DatabaseHelper.getData("Select * from DaayitvaMaster " +
        (pattern == "" ? "" : " WHERE (DaayitvaName LIKE \'$pattern%\' OR DaayitvaNameEnglish LIKE \'$pattern%\' OR DaayitvaNameHindi LIKE \'$pattern%\' OR DaayitvaNameMarathi LIKE \'$pattern%\')") +
        ";");
  } else {
    result = await DatabaseHelper.getData("Select * from DaayitvaMaster where DaayitvaForID = " +
        _daayitvaForValue +
        (pattern == "" ? "" : " AND (DaayitvaName LIKE \'$pattern%\' OR DaayitvaNameEnglish LIKE \'$pattern%\' OR DaayitvaNameHindi LIKE \'$pattern%\' OR DaayitvaNameMarathi LIKE \'$pattern%\')") +
        ";");
  }

  result.forEach((element) {
    var info = DaayitvaMasterBAL.fromMap(element);
    _daayitvaMasterBAL.add(info);
  });

  return _daayitvaMasterBAL;
}

Future<List<UserDataBAL>> getUserDataLDB() async {
  List<UserDataBAL> _userData = [];
  var result = await DatabaseHelper.getData("Select * from UserDataMaster;");

  result.forEach((element) {
    var info = UserDataBAL.fromMap(element);
    _userData.add(info);
  });

  return _userData;
}

Future<List<dynamic>> getHelpVideoList(String strInput) async {
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetHelpVideosForApp), headers: jHeaders, body: strInput);
  print(Uri.parse(urlGetHelpVideosForApp));
  print(strInput.toString());
  var responseBody = json.decode(response.body);
  log("Print the body for getHelpVideoList >>>>>>>>>>>>>>>>> $responseBody");

  return responseBody['HelpVideoList'];
}

// Future<List<ShaakhaaList>> getShaakhaaListData(Map<String, dynamic> inputJson) async {
//   bool? connected = await isInternetConnected();
//   bool isSelected(dynamic v) => v != null && v != -1 && v != 0;
//
//   final geoUnitId = inputJson["GeoUnitID"];
//   final frequencyId = inputJson["FrequencyID"];
//   final vayogatId = inputJson["VayogatID"];
//
//   final conditions = <String>[];
//   final args = <Object>[];
//
//   if (isSelected(geoUnitId)) {
//     conditions.add('''(
//     ParentBhaagID = ? OR ParentNagarID = ? OR ParentUpaNagarID = ?
//     OR ParentMandalID = ? OR ParentGraamID = ? OR ParentVastiID = ?
//   )''');
//     args.addAll(List.filled(6, geoUnitId as Object));
//   }
//
//   if (isSelected(frequencyId)) {
//     conditions.add('FrequencyID = ?');
//     args.add(frequencyId as Object);
//   }
//
//   if (isSelected(vayogatId)) {
//     conditions.add('VayogatID = ?');
//     args.add(vayogatId as Object);
//   }
//
//   // log(inputJson["GeoUnitID"].toString());
//   if (connected == true) {
//     // No internet — serve whatever we already have locally
//     //ParentMahanagarID = ? OR ParentVibhaagID = ? OR
//
//     if (Statics.levelId > 7 && Statics.levelId != 13) return [];
//
//     log("No internet — falling back to local ShaakhaListMaster data");
//
//     return await DatabaseHelper.getAllOfflineData<ShaakhaaList>(
//       tableName: 'ShaakhaListMaster',
//       fromMap: ShaakhaaList.fromJson,
//       where: conditions.isEmpty ? null : conditions.join(' AND '),
//       whereArgs: conditions.isEmpty ? null : args,
//     );
//   }
//   // showLoaderDialog(context);
//   Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
//
//   print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
//   log(urlGetShaakhaasForAppGrid);
//   try {
//     var response = await http.post(Uri.parse(urlGetShaakhaasForAppGrid), headers: jHeaders, body: jsonEncode(inputJson));
//
//     // Navigator.of(context, rootNavigator: true).pop();
//
//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = jsonDecode(response.body);
//
//       ShaakhaaVistarListRespModel model = ShaakhaaVistarListRespModel.fromJson(data);
//       log("ShaakhaaVistarListRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
//
//       return model.shaakhaaList ?? []; // ✅ return karna zaroori hai
//     } else {
//       print("Error: ${response.statusCode} - ${response.body}");
//
//       if (Statics.levelId > 7 && Statics.levelId != 13) return [];
//       // API call failed even though internet is available (server error, etc.)
//       // Fall back to local cache too, rather than showing nothing
//       log("API call failed with status ${response.statusCode} — falling back to local data");
//       return await DatabaseHelper.getAllOfflineData<ShaakhaaList>(
//         tableName: 'ShaakhaListMaster',
//         fromMap: ShaakhaaList.fromJson,
//         where: conditions.isEmpty ? null : conditions.join(' AND '),
//         whereArgs: conditions.isEmpty ? null : args,
//       );
//     }
//   } catch (e) {
//     // Navigator.of(context, rootNavigator: true).pop();
//     print("Exception: $e");
//     return [];
//   } finally {
//     // Navigator.of(context, rootNavigator: true).pop();
//   }
// }

Future<List<ShaakhaaList>?> getShaakhaaListData(Map<String, dynamic> inputJson) async {
  int norm(dynamic v) => (v == null || v == 0) ? -1 : v as int;
  final geo = norm(inputJson["GeoUnitID"]);
  final freq = norm(inputJson["FrequencyID"]);
  final vay = norm(inputJson["VayogatID"]);

  const whereCnd = '''
    (? = -1 OR (
      ParentBhaagID = ? OR ParentNagarID = ? OR ParentUpaNagarID = ?
      OR ParentMandalID = ? OR ParentGraamID = ? OR ParentVastiID = ?
    ))
    AND (? = -1 OR FrequencyID = ?)
    AND (? = -1 OR VayogatID = ?)
  ''';
  final whereArgs = [geo, ...List.filled(6, geo), freq, freq, vay, vay];

  return await OfflineDataApiRepo.getList<ShaakhaaList>(
    url: urlGetShaakhaasForAppGrid,
    body: inputJson,
    showInternetToast: false,
    parse: (json) => ShaakhaaVistarListRespModel.fromJson(json).shaakhaaList ?? [],
    fromLocal: () => DatabaseHelper.getAllOfflineData<ShaakhaaList>(
      tableName: 'ShaakhaListMaster',
      fromMap: ShaakhaaList.fromJson,
      where: whereCnd,
      whereArgs: whereArgs,
    ),
  );
}

Future<ShaakhaaMasterBAL?> getShaakhaaByID(String shaakhaaID) async {
  log("Shakha IDD :-  {$shaakhaaID}");

  return await OfflineDataApiRepo.getById<ShaakhaaMasterBAL?>(
    url: urlGetShaakhaaDetailsForApp,
    body: {"ShaakhaaID": shaakhaaID},
    showInternetToast: false,
    parse: (json) => CommonRespModel.fromJson(json).shaakhaaItem,
    fromLocal: () async {
      final _res = await DatabaseHelper.getAllOfflineData<ShaakhaaMasterBAL>(
        tableName: 'ShaakhaListMaster',
        fromMap: ShaakhaaMasterBAL.fromJson,
        where: 'ShaakhaaID = ?',
        whereArgs: [shaakhaaID],
      );
      return _res.firstOrNull;
    },
  );
}

Future<String> saveShaakhaaDetails(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("saveShaakhaaDetails:- $inputJson");
  var response = await http.post(Uri.parse(urlSaveShaakhaaAppData), headers: jHeaders, body: inputJson);
  log("saveShaakhaaDetails :- ${response.body.toString()}");
  var responseBody = json.decode(response.body);

  return responseBody['OutputShaakhaaID'].toString();
}

Future<List<dynamic>> getSoochiList(String searchPattern, bool includeOwnedSoochi, bool includeSharedSoochi) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  final body = {"AppUserID": userDetails['userID'], "SearchCriteria": searchPattern, "IncludeOwned": includeOwnedSoochi, "IncludeShared": includeSharedSoochi};

  log(jsonEncode(body));
  var response = await http.post(
    Uri.parse(urlGetSoochisForAppGrid),
    headers: jHeaders,
    body: json.encode(body),
  );

  var responseBody = json.decode(response.body);
  log("getSoochiList ==> ${responseBody['SoochiList']}");
  return responseBody['SoochiList'];
}

Future<dynamic> getSoochiDetails(var soochiID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  final body = {"SoochiID": soochiID, "AppUserID": userDetails["userID"]};

  log(jsonEncode(body));

  var response = await http.post(Uri.parse(urlGetSoochiDetailsForApp), headers: jHeaders, body: json.encode(body));

  var responseBody = json.decode(response.body);

  var data = responseBody['SoochiItem'];

  return SoochiMasterBAL(
      data["SoochiID"], data["PraantID"], data["SoochiName"], data["OwnerSwayamsevakID"], data["OwnerSwayamsevakFullName"], data["StatusID"], data["StatusCode"], data["Remark"], data["ispublish"]);
}

Future<List<dynamic>> getSoochiMembers(var soochiID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetSoochiMembersForApp), headers: jHeaders, body: json.encode({"SoochiID": soochiID, "AppUserID": userDetails["userID"]}));

  var responseBody = json.decode(response.body);

  log(json.encode(responseBody));

  return responseBody['MembersList'];
}

Future<List<dynamic>> getSoochiSharing(var soochiID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetSoochiSharingsForApp), headers: jHeaders, body: json.encode({"SoochiID": soochiID}));

  var responseBody = json.decode(response.body);
  log("urlGetSoochiSharingsForApp ==> $urlGetSoochiSharingsForApp");
  log("SoochiID ==> $soochiID");
  print("responseBodyresponseBody ==> $responseBody");

  return responseBody['SharingsList'];
}

Future<String> saveSoochiDetails(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveSoochiAppData), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);
  print("responseBodyresponseBody ==? $responseBody");
  return responseBody['OutputSoochiID'].toString();
}

Future<String> saveSoochiMembers(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveSoochiMemberAppData), headers: jHeaders, body: inputJson);
  print("responseresponseresponseresponse==>>  ${response.body}");
  var responseBody = json.decode(response.body);
  print("responseBodyresponseBodyresponseBodyresponseBody ::::---- $responseBody");
  return responseBody['OutputSoochiMemberID'].toString();
}

Future<String> saveSoochiSharing(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveSoochiSharingAppData), headers: jHeaders, body: inputJson);
  log("urlSaveSoochiSharingAppData ==> $urlSaveSoochiSharingAppData");
  log("response saveSoochiSharing ==> $inputJson");
  print("responseresponse ==> ${response.body}");
  var responseBody = json.decode(response.body);

  return responseBody['OutputSoochiSharingID'].toString();
}

Future<String> deleteSoochiMembers(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSoochiMemberAppData), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteSoochiSharing(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSoochiSharingAppData), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteSWDaayitva(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSwayamsevakDaayitvaForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteJoinRSS(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  print(inputJson);
  var response = await http.post(Uri.parse(urlDeleteJoinRSSForApp), headers: jHeaders, body: inputJson);
  print(response.body);
  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteSoochiForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSoochiForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteShaakhaaForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteShaakhaaForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

//Future<bool> isCompatibleVersion(String inputJson) async {
Future<dynamic> isCompatibleVersion(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  // This method checks if version is compatible and if data sync is required
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlIsVersionCompatibleForApp), headers: jHeaders, body: inputJson);

  print(Uri.parse(urlIsVersionCompatibleForApp));
  var responseBody = json.decode(response.body);
  // log(responseBody);
  //return responseBody['IsVersionCompatible'];
  return responseBody;
}

Future<String> updatePassword(String oldPass, String newpass) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  String strInput = "";

  strInput = json.encode({"AppUserID": userDetails["userID"], "PraantID": 1, "OldPassword": oldPass, "NewPassword": newpass});
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlChangePasswordForApp), headers: jHeaders, body: strInput);

  var responseBody = json.decode(response.body);
  print("Update Password ---   strInput => $strInput  \n   responseBody  $responseBody");
  var message = responseBody["Message"];
  if (message == "Operation failed - Incorrect Data; Please try again" || message == "Operation failed - Incorrect Old Password") {
    message = "Incorrect Old Password";
  } else {
    String strSql = "UPDATE UserDataMaster SET " +
        " IsFirstLogin = 0 "
            " WHERE SwayamsevakID = " +
        userDetails["userID"] +
        ";";
    await DatabaseHelper.executeQuery(strSql);
    message = "Password Changed sucessfully";
  }
  return message;
}

Future<bool> checkForTableExists(String table) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  String sql = "SELECT name, sql FROM sqlite_master WHERE type='table' AND name='" + table + "'";
  var result = await DatabaseHelper.getData(sql);
  if (result.length > 0) {
    //String fieldList = result.first.values.toList()[1];
    return true;
  }
  return false;
}

Future<void> _applyLocalProfileUpdate(String strFieldName, String strFieldValue, String strFieldValueCode) async {
  String strSql = "UPDATE UserDataMaster SET " +
      strFieldName +
      " = " +
      strFieldValue +
      (strFieldValueCode == "" ? "" : ", PreferredLanguageCode  = '" + strFieldValueCode + "' ") +
      " WHERE SwayamsevakID = " +
      userDetails["userID"] +
      ";";
  await DatabaseHelper.executeQuery(strSql);
  if (strFieldName == "PreferredLanguageID" && strFieldValueCode.isNotEmpty) {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString("languagePreference", strFieldValueCode);
    userDetails['languagePreference'] = strFieldValueCode;
    userDetails['PreferredLanguageCode'] = strFieldValueCode;
    UserSession.instance.setLanguage(strFieldValueCode, int.tryParse(strFieldValue));
  }
  await populateUserDetailsMap();
  await populateUserAbhiyaanDetailsMap();
}

Future<String> updateProfileData(String strFieldName, String strFieldValue, String strFieldValueCode) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    if (strFieldName == "PreferredLanguageID") {
      await _applyLocalProfileUpdate(strFieldName, strFieldValue, strFieldValueCode);
      return "Data Saved sucessfully";
    }
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  String strInput = json.encode({"SwayamsevakID": int.parse(userDetails["userID"]), "FieldName": strFieldName, "FieldValue": strFieldValue});

  var response = await http.post(Uri.parse(urlSaveMyProfileAppData), headers: jHeaders, body: strInput);

  var responseBody = json.decode(response.body);

  var message = responseBody["Message"];
  if (message.toString().startsWith("Operation failed")) {
    message = "Cannot Update Settings";
  } else {
    await _applyLocalProfileUpdate(strFieldName, strFieldValue, strFieldValueCode);
    message = "Data Saved sucessfully";
  }
  return message;
}

Future<String> resetPassword(String swayamSevakID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlResetAppPassword), headers: jHeaders, body: json.encode({"SwayamsevakID": swayamSevakID}));

  var responseBody = json.decode(response.body);

  return responseBody['Message'];
}

Future<HomeScreenData?> getDashboardData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlRefreshHomeScreenForApp);
  log("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlRefreshHomeScreenForApp), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      HomeScreenDataRespModel model = HomeScreenDataRespModel.fromJson(data);
      log("getDashboardData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.homeScreenData; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<dynamic> refreshDashboardData(String? userID, String? targetGeoUnitID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlRefreshHomeScreenForApp), headers: jHeaders, body: json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  print(json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  var responseBody = json.decode(response.body);

  // log("REPONSE >>>>>>>>>>>>>> ${jsonEncode(responseBody)}");

  var dataList = responseBody['HomeScreenData'];
  var listShaakhaaCountByVayogat = responseBody['HomeScreenData']['ListShaakhaaCountByVayogat'];
  var listKaaryakartaaCountByGatividhi = responseBody['HomeScreenData']['ListKaaryakartaaCountByGatividhi'];
  var listKaaryakartaaCountByAayaam = responseBody['HomeScreenData']['ListKaaryakartaaCountByAayaam'];
  var listKaaryakartaaCountByPreritSansthaa = responseBody['HomeScreenData']['ListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation'];
  var listKaaryakartaaCountBySocialOrg = responseBody['HomeScreenData']['ListSocialOrganizationKaaryakartaaCountByAreaOfOperation'];
  var listStudentCountByCategory = responseBody['HomeScreenData']['ListSwayamsevakCountByStudentCategory'];
  var listVyavasaayeeCountByCategory = responseBody['HomeScreenData']['ListSwayamsevakCountByVyavasaayeeCategory'];
  var listYesterdayVruttaDetail = responseBody['HomeScreenData']['ListYesterdayVrutta'];
  var listYesterdayVruttaSummary = responseBody['HomeScreenData']['ListYesterdayVruttaSummary'];
  var listYesterdayPraantShaakhaaCountByVayogat = responseBody['HomeScreenData']['ListYesterdayPraantShaakhaaCountByVayogat'];
  var listSankalpByAadhaar = responseBody['HomeScreenData']['ListSankalpByAadhaar'];
  var listBhaugolikVistaar = responseBody['HomeScreenData']['BhaugolikVistaarData'];
  // var listLastMonthBhaugolikVistaar = responseBody['HomeScreenData']['LastMonthBhaugolikVistaarData'];
  var listAppVersion = responseBody['HomeScreenData']['AppVersion'];
  var message = responseBody['Message'];

  if (message == "Home Screen Data Returned") {
    lstdashboardSadyaSthitiData = [];
    if (listShaakhaaCountByVayogat.length > 0) {
      int shaakhaa = 0, mandali = 0, maasik = 0, saaptaa = 0, sankalpitShaakhaa = 0, sankalpitSaaptaa = 0;
      int sankalpitMaasikMilanCount = 0, sankalpitSanghaMandaliCount = 0, registersanghMandali = 0, registermasikMilan = 0;

      int shaakhaaTotal = 0, mandaliTotal = 0, maasikTotal = 0, saaptaaTotal = 0, sankalpitMaasikMilanCountTotal = 0, sankalpitSanghaMandaliCountTotal = 0;
      int sankalpitShaakhaaTotal = 0, sankalpitSaaptaaTotal = 0;
      for (var data in listShaakhaaCountByVayogat) {
        shaakhaa = data['ShaakhaaCount'] == null ? 0 : data['ShaakhaaCount'];
        shaakhaaTotal = shaakhaaTotal + shaakhaa;

        mandali = data['SanghaMandaliCount'] == null ? 0 : data['SanghaMandaliCount'];
        mandaliTotal = mandaliTotal + mandali;

        saaptaa = data['SaaptaahikCount'] == null ? 0 : data['SaaptaahikCount'];
        saaptaaTotal = saaptaaTotal + saaptaa;

        maasik = data['MaasikMilanCount'] == null ? 0 : data['MaasikMilanCount'];
        maasikTotal = maasikTotal + maasik;

        sankalpitShaakhaa = data['SankalpitShaakhaaCount'] == null ? 0 : data['SankalpitShaakhaaCount'];
        sankalpitShaakhaaTotal = sankalpitShaakhaaTotal + sankalpitShaakhaa;

        sankalpitSaaptaa = data['SankalpitSaaptaahikCount'] == null ? 0 : data['SankalpitSaaptaahikCount'];
        sankalpitSaaptaaTotal = sankalpitSaaptaaTotal + sankalpitSaaptaa;

        sankalpitMaasikMilanCount = data['SankalpitMaasikMilanCount'] == null ? 0 : data['SankalpitMaasikMilanCount'];
        sankalpitMaasikMilanCountTotal = sankalpitMaasikMilanCountTotal + sankalpitMaasikMilanCount;

        sankalpitSanghaMandaliCount = data['SankalpitSanghaMandaliCount'] == null ? 0 : data['SankalpitSanghaMandaliCount'];
        sankalpitSanghaMandaliCountTotal = sankalpitSanghaMandaliCountTotal + sankalpitSanghaMandaliCount;

        lstdashboardSadyaSthitiData.add(
          new DashboardSadyaSthitiDataBAL(
            data['VayogatID'],
            data['VayogatCode'],
            shaakhaa,
            mandali,
            saaptaa,
            maasik,
            sankalpitShaakhaa,
            sankalpitSaaptaa,
            sankalpitMaasikMilanCount,
            sankalpitSanghaMandaliCount,
          ),
        );
      }
      // Totals row
      lstdashboardSadyaSthitiData.add(
        new DashboardSadyaSthitiDataBAL(
          -1,
          getLabel('Total'),
          shaakhaaTotal,
          mandaliTotal,
          saaptaaTotal,
          maasikTotal,
          sankalpitShaakhaaTotal,
          sankalpitSaaptaaTotal,
          sankalpitMaasikMilanCountTotal,
          sankalpitSanghaMandaliCountTotal,
        ),
      );
    }

    lstGatividhiKaaryakartaa = [];
    if (listKaaryakartaaCountByGatividhi.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByGatividhi) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        lstGatividhiKaaryakartaa.add(new GatividhiKaaryakartaaCountBAL(data['GatividhiID'], data['GatividhiName'], kartaaCount));
      }
      // Totals row
      lstGatividhiKaaryakartaa.add(new GatividhiKaaryakartaaCountBAL(0, getLabel('Total'), totalCount));
    }

    lstAayaamKaaryakartaa = [];
    if (listKaaryakartaaCountByAayaam.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByAayaam) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        lstAayaamKaaryakartaa.add(new AayaamKaaryakartaaCountBAL(data['AayaamID'], data['AayaamName'], kartaaCount));
      }
      // Totals row
      lstAayaamKaaryakartaa.add(new AayaamKaaryakartaaCountBAL(0, getLabel('Total'), totalCount));
    }

    lstPreritKaaryakartaa = [];
    if (listKaaryakartaaCountByPreritSansthaa.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByPreritSansthaa) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        lstPreritKaaryakartaa.add(
          new PreritKaaryakartaaCountBAL(
            // data['PreritAOOID'],
            // data['PreritAOOName'],
            data['AreaOfOperationID'],
            data['AreaOfOperation'],
            kartaaCount,
          ),
        );
      }
      // Totals row
      lstPreritKaaryakartaa.add(
        new PreritKaaryakartaaCountBAL(
          // data['PreritAOOID'],
          // data['PreritAOOName'],
          0,
          getLabel('Total'),
          totalCount,
        ),
      );
    }

    lstSocialOrgKaaryakartaa = [];
    if (listKaaryakartaaCountBySocialOrg.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountBySocialOrg) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        lstSocialOrgKaaryakartaa.add(
          new SocialOrgKaaryakartaaCountBAL(
            // data['MainAOOID'],
            // data['MainAOOName'],
            data['MainAreaOfOperationID'],
            data['AreaOfOperation'],
            kartaaCount,
          ),
        );
      }
      // Totals row
      lstSocialOrgKaaryakartaa.add(
        new SocialOrgKaaryakartaaCountBAL(
          // data['MainAOOID'],
          // data['MainAOOName'],
          0,
          getLabel('Total'),
          totalCount,
        ),
      );
    }

    lstStudentCategory = [];
    if (listStudentCountByCategory.length > 0) {
      int studentCount = 0, totalStudent = 0;
      for (var data in listStudentCountByCategory) {
        studentCount = (data['CountByStudentCategory'] == null ? 0 : data['CountByStudentCategory']);
        totalStudent = totalStudent + studentCount;
        lstStudentCategory.add(new StudentCategoryCountBAL(data['StudentCategoryID'], data['StudentCategoryName'], studentCount));
      }
      // Totals row
      lstStudentCategory.add(new StudentCategoryCountBAL(0, getLabel('Total'), totalStudent));
    }

    lstVyavasaayeeCategory = [];
    if (listVyavasaayeeCountByCategory.length > 0) {
      int vyavasaayeeCount = 0, totalVyavasaayee = 0;
      for (var data in listVyavasaayeeCountByCategory) {
        vyavasaayeeCount = (data['CountByVyavasaayeeCategory'] == null ? 0 : data['CountByVyavasaayeeCategory']);
        totalVyavasaayee = totalVyavasaayee + vyavasaayeeCount;
        lstVyavasaayeeCategory.add(new VyavasaayeeCategoryCountBAL(data['VyavasaayeeCategoryID'], data['VyavasaayeeCategoryName'], vyavasaayeeCount));
      }
      // Totals row
      lstVyavasaayeeCategory.add(new VyavasaayeeCategoryCountBAL(0, getLabel('Total'), totalVyavasaayee));
    }

    lstYesterdayVruttaDetail = [];
    if (listYesterdayVruttaDetail.length > 0) {
      int baalCnt = 0, totalBaal = 0, tarunVidyaarthiCnt = 0, totalTarunVidyaarthi = 0;
      int tarunVyavasaayeeCnt = 0, totalTarunVyavasaayee = 0, proudhCnt = 0, totalProudh = 0;
      int shishuCnt = 0, totalShishu = 0, abhyaagatCnt = 0, totalAbhyaagat = 0;
      for (var data in listYesterdayVruttaDetail) {
        baalCnt = (data['BaalVidyaarthiCount'] == null ? 0 : data['BaalVidyaarthiCount']);
        totalBaal = totalBaal + baalCnt;
        tarunVidyaarthiCnt = (data['TarunVidyaarthiCount'] == null ? 0 : data['TarunVidyaarthiCount']);
        totalTarunVidyaarthi = totalTarunVidyaarthi + tarunVidyaarthiCnt;
        tarunVyavasaayeeCnt = (data['TarunVyavasaayeeCount'] == null ? 0 : data['TarunVyavasaayeeCount']);
        totalTarunVyavasaayee = totalTarunVyavasaayee + tarunVyavasaayeeCnt;
        proudhCnt = (data['ProudhaVyavasaayeeCount'] == null ? 0 : data['ProudhaVyavasaayeeCount']);
        totalProudh = totalProudh + proudhCnt;
        shishuCnt = (data['ShishuCount'] == null ? 0 : data['ShishuCount']);
        totalShishu = totalShishu + shishuCnt;
        abhyaagatCnt = (data['AbhyaagatCount'] == null ? 0 : data['AbhyaagatCount']);
        totalAbhyaagat = totalAbhyaagat + abhyaagatCnt;
        lstYesterdayVruttaDetail.add(
          new YesterdayVruttaDetailBAL(
            data['GeoUnitID'],
            data['ShaakhaaID'],
            data['GeoUnitName'],
            data['FrequencyID'],
            data['FrequencyCode'],
            data['VayogatID'],
            data['VayogatCode'],
            shishuCnt,
            baalCnt,
            tarunVidyaarthiCnt,
            tarunVyavasaayeeCnt,
            proudhCnt,
            abhyaagatCnt,
          ),
        );
      }
      // Totals row
      lstYesterdayVruttaDetail.add(
        new YesterdayVruttaDetailBAL(0, 0, getLabel('Total'), 0, '', 0, '', totalShishu, totalBaal, totalTarunVidyaarthi, totalTarunVyavasaayee, totalProudh, totalAbhyaagat),
      );
    }

    lstYesterdayVruttaSummary = [];
    if (listYesterdayVruttaSummary.length > 0) {
      int shCnt = 0, totalShaakhaa = 0, spCnt = 0, totalSaaptaa = 0, mdCnt = 0, totalMandali = 0;
      for (var data in listYesterdayVruttaSummary) {
        shCnt = (data['ShaakhaaCount'] == null ? 0 : data['ShaakhaaCount']);
        totalShaakhaa = totalShaakhaa + shCnt;
        spCnt = (data['SaaptaahikCount'] == null ? 0 : data['SaaptaahikCount']);
        totalSaaptaa = totalSaaptaa + spCnt;
        mdCnt = (data['MilanMandaliCount'] == null ? 0 : data['MilanMandaliCount']);
        totalMandali = totalMandali + mdCnt;
        lstYesterdayVruttaSummary.add(new YesterdayVruttaSummaryBAL(data['GeoUnitID'], data['GeoUnitName'], data['VayogatID'], data['VayogatCode'], shCnt, spCnt, mdCnt));
      }
      // Totals row
      lstYesterdayVruttaSummary.add(new YesterdayVruttaSummaryBAL(0, getLabel('Total'), 0, '', totalShaakhaa, totalSaaptaa, totalMandali));
    }

    lstYesterdayPraantData = [];
    if (listYesterdayPraantShaakhaaCountByVayogat.length > 0) {
      int shaakhaa = 0, saaptaa = 0;
      int shaakhaaTotal = 0, saaptaaTotal = 0;
      for (var data in listYesterdayPraantShaakhaaCountByVayogat) {
        shaakhaa = data['ShaakhaaCount'] == null ? 0 : data['ShaakhaaCount'];
        shaakhaaTotal = shaakhaaTotal + shaakhaa;
        saaptaa = data['SaaptaahikCount'] == null ? 0 : data['SaaptaahikCount'];
        saaptaaTotal = saaptaaTotal + saaptaa;
        lstYesterdayPraantData.add(new DashboardSadyaSthitiDataBAL(data['VayogatID'], data['VayogatCode'], shaakhaa, null, saaptaa, null, null, null, null, null));
      }
      // Totals row
      lstYesterdayPraantData.add(new DashboardSadyaSthitiDataBAL(0, getLabel('Total'), shaakhaaTotal, null, saaptaaTotal, null, null, null, null, null));
    }

    lstSankalpByAadhaarData = [];
    if (listSankalpByAadhaar.length > 0) {
      int maasikMilanCount = 0,
          sanghaMandaliCount = 0,
          shaakhaa = 0,
          saaptaa = 0,
          totalShaakhaa = 0,
          totalSaaptaa = 0,
          totalmaasikMilanCount = 0,
          totalsanghaMandaliCount = 0,
          totalsankalpitSanghaMandalikCount = 0,
          totalsankalpitMasikMilankCount = 0,
          sankalpitSanghaMandalikCount = 0,
          sankalpitMasikMilankCount = 0;
      for (var data in listSankalpByAadhaar) {
        shaakhaa = (data['SankalpitShaakhaaCount'] == null ? 0 : data['SankalpitShaakhaaCount']);
        totalShaakhaa = totalShaakhaa + shaakhaa;

        saaptaa = (data['SankalpitSaaptaahikCount'] == null ? 0 : data['SankalpitSaaptaahikCount']);
        totalSaaptaa = totalSaaptaa + saaptaa;

        sankalpitMasikMilankCount = (data['SankalpitMasikMilankCount'] == null ? 0 : data['SankalpitMasikMilankCount']);
        totalsankalpitMasikMilankCount = totalsankalpitMasikMilankCount + sankalpitMasikMilankCount;

        sankalpitSanghaMandalikCount = (data['SankalpitSanghaMandalikCount'] == null ? 0 : data['SankalpitSanghaMandalikCount']);
        totalsankalpitSanghaMandalikCount = totalsankalpitSanghaMandalikCount + sankalpitSanghaMandalikCount;

        if (shaakhaa == 0 && saaptaa == 0) continue;
        lstSankalpByAadhaarData.add(
          new SankalpByAadhaarBAL(data['VayogatID'], data['VayogatCode'], data['SankalpAadhaar'], shaakhaa, saaptaa, sankalpitMasikMilankCount, sankalpitSanghaMandalikCount),
        );
      }
      // Totals row
      lstSankalpByAadhaarData.add(new SankalpByAadhaarBAL(0, getLabel('Total'), '', totalShaakhaa, totalSaaptaa, totalsankalpitMasikMilankCount, totalsankalpitSanghaMandalikCount));
    }

    lstBhaugolikVistaar = [];
    if (listBhaugolikVistaar.length > 0) {
      if (listBhaugolikVistaar['TotalNagarCount'] != null && listBhaugolikVistaar['TotalNagarCount'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Nagar',
            listBhaugolikVistaar['TotalNagarCount'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCount'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCount'],
            listBhaugolikVistaar['MandaliYuktaNagarCount'],
            listBhaugolikVistaar['GatividhiYuktaNagarCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalNagarCountGraamin'] != null && listBhaugolikVistaar['TotalNagarCountGraamin'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'NagarGraamin',
            listBhaugolikVistaar['TotalNagarCountGraamin'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCountGraamin'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCountGraamin'],
            listBhaugolikVistaar['MandaliYuktaNagarCountGraamin'],
            listBhaugolikVistaar['GatividhiYuktaNagarCountGraamin'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalNagarCountShahari'] != null && listBhaugolikVistaar['TotalNagarCountShahari'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'NagarShahari',
            listBhaugolikVistaar['TotalNagarCountShahari'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCountShahari'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCountShahari'],
            listBhaugolikVistaar['MandaliYuktaNagarCountShahari'],
            listBhaugolikVistaar['GatividhiYuktaNagarCountShahari'],
          ),
        );
      }
      // if (listBhaugolikVistaar['TotalShaharCount'] != null && listBhaugolikVistaar['TotalShaharCount'] > 0){
      //   lstBhaugolikVistaar.add(new BhaugolikVistaarBAL(
      //     'Shahar',
      //     listBhaugolikVistaar['TotalShaharCount'],
      //     listBhaugolikVistaar['ShaakhaaYuktaShaharCount'],
      //     listBhaugolikVistaar['SaaptaahikYuktaShaharCount'],
      //     listBhaugolikVistaar['MandaliYuktaShaharCount'],
      //     listBhaugolikVistaar['GatividhiYuktaShaharCount']
      //   ));
      // }
      if (listBhaugolikVistaar['TotalMandalCount'] != null && listBhaugolikVistaar['TotalMandalCount'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Mandal',
            listBhaugolikVistaar['TotalMandalCount'],
            listBhaugolikVistaar['ShaakhaaYuktaMandalCount'],
            listBhaugolikVistaar['SaaptaahikYuktaMandalCount'],
            listBhaugolikVistaar['MandaliYuktaMandalCount'],
            listBhaugolikVistaar['GatividhiYuktaMandalCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalGraamCount'] != null && listBhaugolikVistaar['TotalGraamCount'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Graam',
            listBhaugolikVistaar['TotalGraamCount'],
            listBhaugolikVistaar['ShaakhaaYuktaGraamCount'],
            listBhaugolikVistaar['SaaptaahikYuktaGraamCount'],
            listBhaugolikVistaar['MandaliYuktaGraamCount'],
            listBhaugolikVistaar['GatividhiYuktaGraamCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalVastiCount'] != null && listBhaugolikVistaar['TotalVastiCount'] > 0) {
        lstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Vasti',
            listBhaugolikVistaar['TotalVastiCount'],
            listBhaugolikVistaar['ShaakhaaYuktaVastiCount'],
            listBhaugolikVistaar['SaaptaahikYuktaVastiCount'],
            listBhaugolikVistaar['MandaliYuktaVastiCount'],
            listBhaugolikVistaar['GatividhiYuktaVastiCount'],
          ),
        );
      }
    }

    // lstLastMonthBhaugolikVistaar = [];
    // if (listLastMonthBhaugolikVistaar != null && listLastMonthBhaugolikVistaar.length > 0) {
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCount'] != null && listLastMonthBhaugolikVistaar['TotalNagarCount'] > 0){
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Nagar',
    //       listLastMonthBhaugolikVistaar['TotalNagarCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'] != null && listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'] > 0){
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'NagarGraamin',
    //       listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCountGraamin']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCountShahari'] != null && listLastMonthBhaugolikVistaar['TotalNagarCountShahari'] > 0){
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'NagarShahari',
    //       listLastMonthBhaugolikVistaar['TotalNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCountShahari']
    //     ));
    //   }
    //   // if (listLastMonthBhaugolikVistaar['TotalShaharCount'] != null && listLastMonthBhaugolikVistaar['TotalShaharCount'] > 0){
    //   //   lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //   //     'Shahar',
    //   //     listLastMonthBhaugolikVistaar['TotalShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['ShaakhaaYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['SaaptaahikYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['MandaliYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['GatividhiYuktaShaharCount']
    //   //   ));
    //   // }
    //   if (listLastMonthBhaugolikVistaar['TotalMandalCount'] != null && listLastMonthBhaugolikVistaar['TotalMandalCount'] > 0) {
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Mandal',
    //       listLastMonthBhaugolikVistaar['TotalMandalCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaMandalCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalGraamCount'] != null && listLastMonthBhaugolikVistaar['TotalGraamCount'] > 0) {
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Graam',
    //       listLastMonthBhaugolikVistaar['TotalGraamCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaGraamCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalVastiCount'] != null && listLastMonthBhaugolikVistaar['TotalVastiCount'] > 0) {
    //     lstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Vasti',
    //       listLastMonthBhaugolikVistaar['TotalVastiCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaVastiCount']
    //     ));
    //   }
    // }

    lstAppVersion = [];
    if (listAppVersion.length > 0) {
      for (var data in listAppVersion) {
        lstAppVersion.add(new AppVersionBAL(data['VersionNumber'], data['BuildNumber']));
      }
    }

    // await DatabaseHelper.reCreate('HomeScreenData', dataList);
  }
  //return "Successfull";
  return responseBody;
}

Future<UpnagarUpkhandaReportModel?> upkhandUpnagarReportData({required String userID, required String? targetGeoUnitID, required String? type}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("API >>>>>>>>>>>>>> $urlUpkhandupnagarreport");

  log(json.encode({"iAppUserID": userID, "iGeoUnitID": targetGeoUnitID, "type": type}));

  var response = await http.post(Uri.parse(urlUpkhandupnagarreport), headers: jHeaders, body: json.encode({"iAppUserID": userID, "iGeoUnitID": targetGeoUnitID, "type": type}));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    final respData = UpnagarUpkhandaReportModel.fromJson(responseBody);
    log("Print the body for urlUpkhandupnagarreport >>>>>>>>>>>>>>>>> $responseBody");
    if (respData.status == "Success") {
      return respData;
    }
    return null;
  }
  return null;
}

Future<ShaakhaaVruttaReportHomeRespModel?> yestardayShaakhaaVruttaHomeReportData({required int userID, required int? targetGeoUnitID}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("API >>>>>>>>>>>>>> $urlYestardayShaakhaaVruttaHome");

  print(json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  var response = await http.post(Uri.parse(urlYestardayShaakhaaVruttaHome), headers: jHeaders, body: json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    final respData = ShaakhaaVruttaReportHomeRespModel.fromJson(responseBody);
    log("Print the body for urlYestardayShaakhaaVruttaHome >>>>>>>>>>>>>>>>> ${response.body}");
    if (respData.status == "Success") {
      return respData;
    }
    return null;
  }
  return null;
}

Future<UpnagarUpkhandaReportModel?> upkhandUpnagarReportForExcelData({required String userID, required String? targetGeoUnitID, BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("API >>>>>>>>>>>>>> $urlUpkhandupnagarreportforexcel");

  print(json.encode({"iAppUserID": userID, "iGeoUnitID": targetGeoUnitID, "type": ""}));

  var response = await http.post(Uri.parse(urlUpkhandupnagarreportforexcel), headers: jHeaders, body: json.encode({"iAppUserID": userID, "iGeoUnitID": targetGeoUnitID, "type": ""}));
  if (context != null) Navigator.of(context, rootNavigator: true).pop();
  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    final respData = UpnagarUpkhandaReportModel.fromJson(responseBody);
    log("Print the body for upkhandUpnagarReportForExcelData >>>>>>>>>>>>>>>>> ${jsonEncode(responseBody)}");
    if (respData.status == "Success") {
      return respData;
    }
    return null;
  }
  return null;
}

//===================================  NEW VastisarvekshanReport by Dom ===========================================================
Future<VastiSurveyReportModel?> vastisarvekshanReportData(context, String? userID, String? targetGeoUnitID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlVastisarvekshanReport), headers: jHeaders, body: json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  print(json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);

    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return VastiSurveyReportModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<Map<String, dynamic>?> createUpdateShaakhaPustika(CreateUpdateShaakhaPustikaRequest requestModel) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("API >>>>>>>>>>>>>> $urlcreateupdateshaakhapustikaRequest");
  log("REQ >>>>>>>>>>>>>> ${json.encode(requestModel.toJson())}");

  var response = await http.post(
    Uri.parse(urlcreateupdateshaakhapustikaRequest),
    headers: jHeaders,
    body: json.encode(requestModel.toJson()),
  );

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log("Print the body for urlcreateupdateshaakhapustikaRequest >>>>>>>>>>>>>>>>> ${response.body}");

    return responseBody; // return even on failure so you can show respData.message
  }
  return null;
}

Future<List<OfflineShaakhaPustika>?> getUpdateShakhaPustikaList(GetShaakhaPustikaListRequest ListRequestmodel) async {
  bool? connected = await isInternetConnected(showToast: false);
  if (connected != true) {
    final _userData = await MyAppGlobals.getUserDataDB();

    // No internet — serve whatever we already have locally
    log("No internet — falling back to local OfflineShaakhaPustika data");
    // log("No internet — ${ListRequestmodel.yearno}, ${ListRequestmodel.monthno}, ${ListRequestmodel.vayogatid}");
    return await DatabaseHelper.getAllOfflineData<OfflineShaakhaPustika>(
      tableName: 'OfflineShaakhaPustika',
      fromMap: OfflineShaakhaPustika.fromJson,
      where: 'yearno = ? AND monthno = ? AND vayogatid LIKE ?',
      whereArgs: [ListRequestmodel.yearno, ListRequestmodel.monthno, '%${levelId == 1 ? _userData.vayogatid : ListRequestmodel.vayogatid}%'],
    );
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("API >>>>>>>>>>>>>> $urlgetshaakhapustikalist");
  print(json.encode(ListRequestmodel.toJson()));

  var response = await http.post(
    Uri.parse(urlgetshaakhapustikalist),
    headers: jHeaders,
    body: json.encode(ListRequestmodel.toJson()),
  );
  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    final respData = GetShaakhaPustikaListRespModel.fromJson(responseBody);
    log("Print the body for urlcreateupdateshaakhapustikaRequest >>>>>>>>>>>>>>>>> ${response.body}");

    return respData.list; // return even on failure so you can show respData.message
  }

  // API call failed even though internet is available (server error, etc.)
  // Fall back to local cache too, rather than showing nothing
  log("API call failed with status ${response.statusCode} — falling back to local data");
  return await DatabaseHelper.getAllOfflineData<OfflineShaakhaPustika>(
    tableName: 'OfflineShaakhaPustika',
    fromMap: OfflineShaakhaPustika.fromJson,
    where: 'yearno = ? AND monthno = ? AND vayogatid LIKE ?',
    whereArgs: [ListRequestmodel.yearno, ListRequestmodel.monthno, '%${ListRequestmodel.vayogatid}%'],
  );
}

Future<OfflineShaakhaPustika?> getShaakhaPustikaById(int pkid) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    // No internet — serve whatever we already have locally
    log("No internet — falling back to local OfflineShaakhaPustika data");
    return await DatabaseHelper.getOneOfflineData<OfflineShaakhaPustika>(
      tableName: 'OfflineShaakhaPustika',
      fromMap: OfflineShaakhaPustika.fromJson,
      where: 'pkid = ?',
      whereArgs: [pkid],
    );
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  int id = pkid;
  log("API >>>>>>>>>>>>>> $urlgetshaakhapustikabyid");
  //print(json.encode(requestModel.toJson()));
  final requestModel = RequestModelById(id: id);
  log("requestmodel:${requestModel.toJson()}");
  var response = await http.post(
    Uri.parse(urlgetshaakhapustikabyid),
    headers: jHeaders,
    body: json.encode(requestModel.toJson()),
  );
  log("byid response:${response.statusCode}");
  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    final respData = GetShaakhaPustikaByIdRespModel.fromJson(responseBody);
    log("Print the body for urlGetShaakhaPustikaById >>>>>>>>>>>>>>>>> ${response.body}");
    return respData.data; // Status may be null like your list API — caller checks data != null
  }

  // API call failed even though internet is available (server error, etc.)
  // Fall back to local cache too, rather than showing nothing
  log("API call failed with status ${response.statusCode} — falling back to local data");
  return await DatabaseHelper.getOneOfflineData<OfflineShaakhaPustika>(
    tableName: 'OfflineShaakhaPustika',
    fromMap: OfflineShaakhaPustika.fromJson,
    where: 'pkid = ?',
    whereArgs: [pkid],
  );
}

SearchSajjanAnyaRespModel _parseSearchResponse(String body) => SearchSajjanAnyaRespModel.fromJson(json.decode(body));

Future<SearchSajjanAnyaRespModel?> getSajjanAndAnyaSearchData(Map<String, dynamic> inputData) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    // No internet — serve whatever we already have locally
    log("No internet — falling back to local OfflineShaakhaPustika data");
    return null;
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("API >>>>>>>>>>>>>> $urlGetSajjanAndAnya");
  //print(json.encode(requestModel.toJson()));
  log("requestmodel:${inputData}");
  var response = await http.post(
    Uri.parse(urlGetSajjanAndAnya),
    headers: jHeaders,
    body: json.encode(inputData),
  );
  log("byid response:${response.statusCode}");
  if (response.statusCode == 200) {
    final body = response.body;
    log("search response size: ${body.length} chars"); // don't log the full body

    // small payloads: parse inline; big ones: parse in a background isolate
    final respData = body.length > 100000 ? await compute(_parseSearchResponse, body) : _parseSearchResponse(body);

    return (respData.status == "Success" || respData.status == "200") ? respData : null;
  }

  // API call failed even though internet is available (server error, etc.)
  // Fall back to local cache too, rather than showing nothing
  log("API call failed with status ${response.statusCode} — falling back to local data");
  return null;
}

Future<SearchSajjanAnyaRespModel?> getSajjanAnyaByID(Map<String, dynamic> inputData) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    // No internet — serve whatever we already have locally
    log("No internet — falling back to local OfflineShaakhaPustika data");
    return null;
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("API >>>>>>>>>>>>>> $urlGetSajjanAndAnyaById");
  //print(json.encode(requestModel.toJson()));
  log("requestmodel:${inputData}");
  var response = await http.post(
    Uri.parse(urlGetSajjanAndAnyaById),
    headers: jHeaders,
    body: json.encode(inputData),
  );
  log("byid response:${response.statusCode}");
  if (response.statusCode == 200) {
    final body = response.body;
    log("search response size: ${body.length} chars"); // don't log the full body
    log("response: ${jsonDecode(body)} "); // don't log the full body

    // small payloads: parse inline; big ones: parse in a background isolate
    final respData = body.length > 100000 ? await compute(_parseSearchResponse, body) : _parseSearchResponse(body);

    return (respData.status == "Success" || respData.status == "200") ? respData : null;
  }

  // API call failed even though internet is available (server error, etc.)
  // Fall back to local cache too, rather than showing nothing
  log("API call failed with status ${response.statusCode} — falling back to local data");
  return null;
}

Future<({bool success, String message})> deleteSajjanAndAnyaData(Map<String, dynamic> inputData) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    log("No internet — cannot delete sajjan/anya");
    return (success: false, message: "internetNotConnected");
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("API >>>>>>>>>>>>>> $urlDeleteSajjanAnya");
  log("delete requestmodel:$inputData");

  try {
    var response = await http.post(
      Uri.parse(urlDeleteSajjanAnya),
      headers: jHeaders,
      body: json.encode(inputData),
    );
    log("delete response:${response.statusCode} ${response.body}");

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final status = body['Status']?.toString();
      final message = body['Message']?.toString() ?? '';
      final ok = status == "Success" || status == "200";
      return (success: ok, message: message);
    }
    return (success: false, message: "errorOccurred");
  } catch (e) {
    log("delete failed: $e");
    return (success: false, message: "errorOccurred");
  }
}

Future<({bool success, String message, int status})> updateSajjanAnyaData(Map<String, dynamic> inputData, bool isSajjan) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    log("No internet — cannot update sajjan/anya");
    return (success: false, message: "internetNotConnected", status: 500);
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("API >>>>>>>>>>>>>> ${isSajjan ? urlUpdateSajjan : urlUpdateAnyaPrabhavi}");
  // log("update requestmodel:$inputData");

  try {
    var response = await http.post(
      Uri.parse(isSajjan ? urlUpdateSajjan : urlUpdateAnyaPrabhavi),
      headers: jHeaders,
      body: json.encode(inputData),
    );
    log("update response:${response.statusCode} ${response.body}");

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final status = body['Status']?.toString();
      final message = body['Message']?.toString() ?? '';
      final ok = status == "Success" || status == "200";
      return (success: ok, message: message, status: int.tryParse(status ?? "0") ?? 200);
    }
    return (success: false, message: "errorOccurred", status: 500);
  } catch (e) {
    log("update failed: $e");
    return (success: false, message: "errorOccurred", status: 500);
  }
}

Future<({bool success, String message})> changeGeoForSajjanAnya({
  required int appUserID,
  required dynamic selectedSajjanIds,
  required dynamic selectedAnyaIds,
  required int vastiGramId,
}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return (success: false, message: getLabel('internetNotConnected'));
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  final body = {
    "AppUserID": appUserID,
    "selectedSajjanIds": selectedSajjanIds is Iterable ? selectedSajjanIds.join(',') : (selectedSajjanIds?.toString() ?? ""),
    "selectedAnyaIds": selectedAnyaIds is Iterable ? selectedAnyaIds.join(',') : (selectedAnyaIds?.toString() ?? ""),
    "vastiGramId": vastiGramId,
  };
  log("changeGeoForSajjanAnya request: ${jsonEncode(body)}");
  try {
    var response = await http.post(
      Uri.parse(urlChangeGeoForSajjanAnya),
      headers: jHeaders,
      body: json.encode(body),
    );
    log("changeGeoForSajjanAnya response: ${response.statusCode} ${response.body}");

    if (response.statusCode == 200) {
      final rawBody = response.body.trim();
      final cleanBody = rawBody.replaceAll('"', '').toLowerCase();
      if (cleanBody == '200' || cleanBody == 'success') {
        return (success: true, message: getLabel('GeoChangedSuccessfully', returnKey: true) == '--' ? 'Geo location changed successfully' : getLabel('GeoChangedSuccessfully'));
      }

      try {
        final decoded = json.decode(rawBody);
        if (decoded is Map) {
          final status = (decoded['Status'] ?? decoded['status'])?.toString().toLowerCase();
          final message = (decoded['Message'] ?? decoded['message'])?.toString() ?? '';
          if (status == '200' || status == 'success' || message.toLowerCase().contains('success')) {
            return (
              success: true,
              message: message.isNotEmpty ? message : (getLabel('GeoChangedSuccessfully', returnKey: true) == '--' ? 'Geo location changed successfully' : getLabel('GeoChangedSuccessfully'))
            );
          }
          return (success: false, message: message.isNotEmpty ? message : getLabel('unableToCompleteProcess'));
        }
      } catch (_) {
        if (cleanBody.contains('success') || cleanBody.contains('200')) {
          return (success: true, message: getLabel('GeoChangedSuccessfully', returnKey: true) == '--' ? 'Geo location changed successfully' : getLabel('GeoChangedSuccessfully'));
        }
      }

      return (success: true, message: getLabel('GeoChangedSuccessfully', returnKey: true) == '--' ? 'Geo location changed successfully' : getLabel('GeoChangedSuccessfully'));
    }
    return (success: false, message: getLabel('unableToCompleteProcess'));
  } catch (e, stack) {
    log("changeGeoForSajjanAnya error: $e\n$stack");
    return (success: false, message: getLabel('unableToCompleteProcess'));
  }
}

Future<void> syncOfflineUserSyncData(int syncVers, String tableName) async {
  bool? connected = await isInternetConnected();

  if (connected != true) {
    return;
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  final _body = {"cuserid": userDetails['userID'], "date": ""}; //"date": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())};

  log("API >>>>>>>>>>>>>> $urlGetOfflineUserDataSync");
  log("_body >>>>>>>>>>>>>> ${jsonEncode(_body)}");

  var response = await http.post(
    Uri.parse(urlGetOfflineUserDataSync),
    headers: jHeaders,
    body: json.encode(_body),
  );

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log("Print the body for syncOfflineUserSyncData >>>>>>>>>>>>>>>>> ${response.body}");

    List<Map<String, dynamic>> dataList3 = (responseBody['list'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList3.length > 0) {
      print("usrLogIn 17.2");

      // 1. Parse raw JSON into model instances

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'OfflineShaakhaPustika',
        items: dataList3,
        toMap: (item) => item,
        keyColumns: ['pkid'],
        hasUniqueConstraint: true, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList4 = (responseBody['vistarlist'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList4.length > 0) {
      print("usrLogIn 17.3");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'VistarShaakhaListMaster',
        items: dataList4,
        toMap: (item) => item,
        keyColumns: ['ShaakhaaID', 'GeoUnitID'],
        hasUniqueConstraint: false, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList5 = (responseBody['shaakhalist'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList5.length > 0) {
      print("usrLogIn 17.4");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'ShaakhaListMaster',
        items: dataList5,
        toMap: (item) => item,
        keyColumns: ['ShaakhaaID'],
        hasUniqueConstraint: false, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList6 = (responseBody['vistarvruttalist'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList6.length > 0) {
      print("usrLogIn 17.5");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'VistarShaakhaVruttaMaster',
        items: dataList6,
        toMap: (item) => item,
        keyColumns: ['pkid'],
        hasUniqueConstraint: true, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList7 = (responseBody['shaakhavruttalist'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList7.length > 0) {
      print("usrLogIn 17.6");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'ShaakhaVruttaMaster',
        items: dataList7,
        toMap: (item) => item,
        keyColumns: ['pkid'],
        hasUniqueConstraint: true, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList8 = (responseBody['mediaList'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList8.length > 0) {
      print("usrLogIn 17.7");

      await MediaDownloadService.instance.enqueueFromApiMediaList(dataList8);
    }

    List<Map<String, dynamic>> dataList9 = (responseBody['GeoUnitList'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList9.length > 0) {
      print("usrLogIn 17.8");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'GeoUnitMaster',
        items: dataList9,
        toMap: (item) => item,
        keyColumns: ['GeoUnitID'],
        hasUniqueConstraint: true, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList10 = (responseBody['Data'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList10.length > 0) {
      print("usrLogIn 17.9");

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'SewaSanskarData',
        items: dataList10,
        toMap: (item) => item,
        keyColumns: ['StaticID'],
        hasUniqueConstraint: false, // pkid is your PRIMARY KEY
      );
    }

    if (responseBody['deleteGeoUnitID'] != null && responseBody['deleteGeoUnitID'].toString().trim().isNotEmpty) {
      final _geoDeleteList = responseBody['deleteGeoUnitID'].toString().split(",").toList();

      await DatabaseHelper.deleteBulkByKeyIn(
        tableName: 'GeoUnitMaster',
        keyColumn: 'GeoUnitID',
        keyValues: _geoDeleteList,
      );
    }

    if (responseBody['deletedvruttapkID'] != null && responseBody['deletedvruttapkID'].toString().trim().isNotEmpty) {
      final _vruttaDeleteList = responseBody['deletedvruttapkID'].toString().split(",").toList();

      await DatabaseHelper.deleteBulkByKeyIn(
        tableName: 'ShaakhaVruttaMaster',
        keyColumn: 'pkid',
        keyValues: _vruttaDeleteList,
      );
    }

    return;
  }

  return;
}

Future<void> syncOfflineShaakhaaPustikaCurrentMonthData() async {
  bool? connected = await isInternetConnected();

  if (connected != true) {
    return;
  }

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  final _body = {"cuserid": userDetails['userID'], "date": ""}; //"date": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())};

  log("API >>>>>>>>>>>>>> $urlGetOfflineShaakhaaPustikaThisMonth");
  log("_body >>>>>>>>>>>>>> ${jsonEncode(_body)}");

  var response = await http.post(
    Uri.parse(urlGetOfflineShaakhaaPustikaThisMonth),
    headers: jHeaders,
    body: json.encode(_body),
  );

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log("Print the body for syncOfflineShaakhaaPustikaCurrentMonthData >>>>>>>>>>>>>>>>> ${response.body}");

    List<Map<String, dynamic>> dataList3 = (responseBody['list'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList3.length > 0) {
      print("usrLogIn 17.2");

      // 1. Parse raw JSON into model instances

// 2. Bulk upsert into the table
      final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
        tableName: 'OfflineShaakhaPustika',
        items: dataList3,
        toMap: (item) => item,
        keyColumns: ['pkid'],
        hasUniqueConstraint: true, // pkid is your PRIMARY KEY
      );
    }

    List<Map<String, dynamic>> dataList8 = (responseBody['mediaList'] as List).map((item) => item as Map<String, dynamic>).toList();
    if (dataList8.length > 0) {
      print("usrLogIn 17.7");

      await MediaDownloadService.instance.enqueueFromApiMediaList(dataList8);
    }

    return;
  }

  return;
}

Future<void> checkCurrentMonthDataAndSyncIfMissing({
  required String tableName,
  required Future<void> Function() syncFn,
  String yearColumn = 'yearno',
  String monthColumn = 'monthno',
}) async {
  final now = DateTime.now();
  final db = await DatabaseHelper.database;

  final rows = await db.query(
    tableName,
    columns: ['pkid'],
    where: '$yearColumn = ? AND $monthColumn = ?',
    whereArgs: [now.year, now.month],
    limit: 1,
  );

  if (rows.isNotEmpty) {
    return; // current month's data already present locally — no API call needed
  }

  await syncFn();
}

Future<NagarVastiSampurnaModel?> vastisarvekshanAllReportData(context, String? userID, String? targetGeoUnitID, String? levelType) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response =
      await http.post(Uri.parse(urlNagarVastisarvekshanReport), headers: jHeaders, body: json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}));

  print(json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}));
  log("api ==>  $urlNagarVastisarvekshanReport");
  log("response ==>  $response");
  // log("response ==>  ${jsonEncode(response.body)}");

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return NagarVastiSampurnaModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<GetVijayadashamiInitModel?> getSajjanAndAnyaGuestData(context, String? userID, String? targetGeoUnitID, String? levelID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(getDataWhileAddUpdateUPLevelForGruh);
  print(json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0", "isnagar": int.parse(levelID ?? "6")}));

  var response = await http.post(
    Uri.parse(getDataWhileAddUpdateUPLevelForGruh),
    headers: jHeaders,
    body: json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0", "isnagar": int.parse(levelID ?? "6")}),
  );
  // log("response ==>  $response");
  log("response ==>  ${jsonDecode(response.body)}");

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return GetVijayadashamiInitModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<int?> checkExistAbhiyanKaryakartaData(int? userID, String searchCriteria, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlCheckExistsAbhiyaanKaryakarta);
  print(json.encode({"AppUserID": userID ?? 0, "SearchCriteria": searchCriteria}));

  var response = await http.post(
    Uri.parse(urlCheckExistsAbhiyaanKaryakarta),
    headers: jHeaders,
    body: json.encode({"AppUserID": userID, "SearchCriteria": searchCriteria}),
  );
  // log("response ==>  $response");
  log("response ==>  ${jsonDecode(response.body)}");
  if (context != null) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);

    return responseBody["alreadyexists"]; //1 means exists
  } else {
    log("Error: ${response.statusCode}");

    return null;
  }
}

Future<GetVijayadashamiInitModel?> getVijayadashamiInitData(context, String? userID, String? targetGeoUnitID, String? levelID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(getDataWhileAddUpdateUPLevel);
  print(json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0", "isnagar": int.parse(levelID ?? "6")}));

  var response = await http.post(
    Uri.parse(getDataWhileAddUpdateUPLevel),
    headers: jHeaders,
    body: json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0", "isnagar": int.parse(levelID ?? "6")}),
  );
  // log("response ==>  $response");
  log("response ==>  ${jsonDecode(response.body)}");

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return GetVijayadashamiInitModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<MandalVastisarvekshanReportModel?> vastisarvekshanOnlyMandalReportData(context, String? userID, String? targetGeoUnitID, String? levelType) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }

  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response =
      await http.post(Uri.parse(mandalVastisarvekshanReport), headers: jHeaders, body: json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}));

  print(json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}));
  log("response ==>  $response");
  // log("response ==>  ${jsonEncode(response.body)}");

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return MandalVastisarvekshanReportModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<TalukaMandalSampurnaModel?> vastisarvekshanAllReportDataForMandal(context, String? userID, String? targetGeoUnitID, String? levelType) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  print("${userID}  --- $targetGeoUnitID  ");
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlNagarVastisarvekshanReportForMandal),
    headers: jHeaders,
    body: json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}),
  );

  print(json.encode({"AppUserID": userID, "GeoUnitID": int.tryParse(targetGeoUnitID ?? "0") ?? 0, "type": levelType}));
  log("response ==>  $response");
  // log("response ==>  ${jsonEncode(response.body)}");

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return TalukaMandalSampurnaModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

//==========================================================================================================================
Future<Notes?> getVersionReleaseNotes() async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.get(Uri.parse(urlGetReleaseNotes), headers: jHeaders);
  print(urlGetReleaseNotes);

  if (response.statusCode == 200) {
    final responseData = json.decode(response.body);
    // log(responseData);

    ReleaseNotesRespModel model = ReleaseNotesRespModel.fromJson(responseData);

    if (model.status == "200" || model.status == "Success") {
      // log("AHSVc havhc ha schvahscv ajhb sJKCBkj ABScjkbaj c >>>>>>>>>>>>> ${jsonEncode(responseData)}");

      return model.notes;
    }
    return null;
  } else {
    log("Error: ${response.statusCode}");
    return null;
  }
}

//==========================================================================================================================
Future<NotificationListModel?> getNotificationDataList(String? userID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(getofflinenotificationlist), headers: jHeaders, body: json.encode({"SwayamsevakID": userID}));

  print(json.encode({"SwayamsevakID": userID}));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log("getNotificationDataList ==>>  ${responseBody}");
    return NotificationListModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    return null;
  }
}

//====================================   Vasti Sarvekshan API CALLL ===============================================================================
Future<VastisarvekshanDropDownDataModel?> getVastiSurveyDropDownList(String? userID, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(getVastisarvekshanmasterdata), headers: jHeaders, body: json.encode({"SwayamsevakID": userID}));

  print(getVastisarvekshanmasterdata);
  print(json.encode({"SwayamsevakID": userID}));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    log("getVastiSurveyDropDownList ==>>  ${responseBody}");
    return VastisarvekshanDropDownDataModel.fromJson(responseBody);
  } else {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    log("Error: ${response.statusCode}");
    return null;
  }
}

Future<dynamic> getDashboardDataByGeoUnit(String userID, String targetGeoUnitID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlRefreshHomeScreenForApp), headers: jHeaders, body: json.encode({"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}));
  var responseBody = json.decode(response.body);

  print("request :- ${{"AppUserID": userID, "TargetGeoUnitID": targetGeoUnitID}}");
  log("response body getDashboardDataByGeoUnit:--  ${responseBody}");

  var dataList = responseBody['HomeScreenData'];
  var listShaakhaaCountByVayogat = responseBody['HomeScreenData']['ListShaakhaaCountByVayogat'];
  var listKaaryakartaaCountByGatividhi = responseBody['HomeScreenData']['ListKaaryakartaaCountByGatividhi'];
  var listKaaryakartaaCountByAayaam = responseBody['HomeScreenData']['ListKaaryakartaaCountByAayaam'];
  var listKaaryakartaaCountByPreritSansthaa = responseBody['HomeScreenData']['ListSanghaPreritSansthaaKaaryakartaaCountByAreaOfOperation'];
  var listKaaryakartaaCountBySocialOrg = responseBody['HomeScreenData']['ListSocialOrganizationKaaryakartaaCountByAreaOfOperation'];
  var listStudentCountByCategory = responseBody['HomeScreenData']['ListSwayamsevakCountByStudentCategory'];
  var listVyavasaayeeCountByCategory = responseBody['HomeScreenData']['ListSwayamsevakCountByVyavasaayeeCategory'];
  var listYesterdayVruttaDetail = responseBody['HomeScreenData']['ListYesterdayVrutta'];
  var listYesterdayVruttaSummary = responseBody['HomeScreenData']['ListYesterdayVruttaSummary'];
  var listSankalpByAadhaar = responseBody['HomeScreenData']['ListSankalpByAadhaar'];
  var listBhaugolikVistaar = responseBody['HomeScreenData']['BhaugolikVistaarData'];
  // var listLastMonthBhaugolikVistaar = responseBody['HomeScreenData']['LastMonthBhaugolikVistaarData'];
  final offline = responseBody['HomeScreenData']['offlineconfiglist'];
  var message = responseBody['Message'];

  if (message == "Home Screen Data Returned") {
    for (final item in offline) {
      final String tableName = item['tablename'];
      final int apiSyncVersion = item['SyncVersion'] ?? 0;

      // Get SyncVersion from local DB
      final int localSyncVersion = await DatabaseHelper.getLocalSyncVersion(tableName);

      log("printing >>>>>>>>>>>> $tableName >>>>>>>>>>>> ${apiSyncVersion}");

      if (apiSyncVersion == 1) {
        await syncOfflineUserSyncData(apiSyncVersion, tableName);
      }
    }

    tgLstdashboardSadyaSthitiData = [];
    if (listShaakhaaCountByVayogat.length > 0) {
      int shaakhaa = 0, mandali = 0, maasik = 0, saaptaa = 0, sankalpitShaakhaa = 0, sankalpitSaaptaa = 0;
      int shaakhaaTotal = 0, mandaliTotal = 0, maasikTotal = 0, saaptaaTotal = 0, sankalpitMaasikMilanCount = 0, sankalpitSanghaMandaliCount = 0;
      int sankalpitShaakhaaTotal = 0, sankalpitSaaptaaTotal = 0, sankalpitMaasikMilanTotal = 0, sankalpitSanghaMandaliTotal = 0;
      for (var data in listShaakhaaCountByVayogat) {
        shaakhaa = data['ShaakhaaCount'] == null ? 0 : data['ShaakhaaCount'];
        shaakhaaTotal = shaakhaaTotal + shaakhaa;
        mandali = data['SanghaMandaliCount'] == null ? 0 : data['SanghaMandaliCount'];
        mandaliTotal = mandaliTotal + mandali;
        saaptaa = data['SaaptaahikCount'] == null ? 0 : data['SaaptaahikCount'];
        saaptaaTotal = saaptaaTotal + saaptaa;
        maasik = data['MaasikMilanCount'] == null ? 0 : data['MaasikMilanCount'];
        maasikTotal = maasikTotal + maasik;
        sankalpitShaakhaa = data['SankalpitShaakhaaCount'] == null ? 0 : data['SankalpitShaakhaaCount'];
        sankalpitShaakhaaTotal = sankalpitShaakhaaTotal + sankalpitShaakhaa;
        sankalpitSaaptaa = data['SankalpitSaaptaahikCount'] == null ? 0 : data['SankalpitSaaptaahikCount'];
        sankalpitSaaptaaTotal = sankalpitSaaptaaTotal + sankalpitSaaptaa;
        sankalpitMaasikMilanCount = data['SankalpitMaasikMilanCount'] == null ? 0 : data['SankalpitMaasikMilanCount'];
        sankalpitMaasikMilanTotal = sankalpitMaasikMilanTotal + sankalpitMaasikMilanCount;
        sankalpitSanghaMandaliCount = data['SankalpitSanghaMandaliCount'] == null ? 0 : data['SankalpitSanghaMandaliCount'];
        sankalpitSanghaMandaliTotal = sankalpitSanghaMandaliTotal + sankalpitSanghaMandaliCount;
        tgLstdashboardSadyaSthitiData.add(
          new DashboardSadyaSthitiDataBAL(
            data['VayogatID'],
            data['VayogatCode'],
            shaakhaa,
            mandali,
            saaptaa,
            maasik,
            sankalpitShaakhaa,
            sankalpitSaaptaa,
            sankalpitMaasikMilanCount,
            sankalpitSanghaMandaliCount,
          ),
        );
      }
      // Totals row
      tgLstdashboardSadyaSthitiData.add(
        new DashboardSadyaSthitiDataBAL(
          -1,
          getLabel('Total'),
          shaakhaaTotal,
          mandaliTotal,
          saaptaaTotal,
          maasikTotal,
          sankalpitShaakhaaTotal,
          sankalpitSaaptaaTotal,
          sankalpitMaasikMilanTotal,
          sankalpitSanghaMandaliTotal,
        ),
      );
    }

    tgLstGatividhiKaaryakartaa = [];
    if (listKaaryakartaaCountByGatividhi.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByGatividhi) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        tgLstGatividhiKaaryakartaa.add(new GatividhiKaaryakartaaCountBAL(data['GatividhiID'], data['GatividhiName'], kartaaCount));
      }
      // Totals row
      tgLstGatividhiKaaryakartaa.add(new GatividhiKaaryakartaaCountBAL(0, getLabel('Total'), totalCount));
    }

    tgLstAayaamKaaryakartaa = [];
    if (listKaaryakartaaCountByAayaam.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByAayaam) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        tgLstAayaamKaaryakartaa.add(new AayaamKaaryakartaaCountBAL(data['AayaamID'], data['AayaamName'], kartaaCount));
      }
      //Totals row
      tgLstAayaamKaaryakartaa.add(new AayaamKaaryakartaaCountBAL(0, getLabel('Total'), totalCount));
    }

    tgLstAayaamKaaryakartaa.forEach((e) => log(jsonEncode(e.toJson())));
    log(tgLstAayaamKaaryakartaa.length.toString());

    tgLstPreritKaaryakartaa = [];
    if (listKaaryakartaaCountByPreritSansthaa.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountByPreritSansthaa) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        tgLstPreritKaaryakartaa.add(
          new PreritKaaryakartaaCountBAL(
            // data['PreritAOOID'],
            // data['PreritAOOName'],
            data['AreaOfOperationID'],
            data['AreaOfOperation'],
            kartaaCount,
          ),
        );
      }
      // Totals row
      tgLstPreritKaaryakartaa.add(
        new PreritKaaryakartaaCountBAL(
          // data['PreritAOOID'],
          // data['PreritAOOName'],
          0,
          getLabel('Total'),
          totalCount,
        ),
      );
    }

    tgLstSocialOrgKaaryakartaa = [];
    if (listKaaryakartaaCountBySocialOrg.length > 0) {
      int kartaaCount = 0, totalCount = 0;
      for (var data in listKaaryakartaaCountBySocialOrg) {
        kartaaCount = (data['KaaryakartaaCount'] == null ? 0 : data['KaaryakartaaCount']);
        totalCount = totalCount + kartaaCount;
        tgLstSocialOrgKaaryakartaa.add(
          new SocialOrgKaaryakartaaCountBAL(
            // data['MainAOOID'],
            // data['MainAOOName'],
            data['MainAreaOfOperationID'],
            data['AreaOfOperation'],
            kartaaCount,
          ),
        );
      }
      // Totals row
      tgLstSocialOrgKaaryakartaa.add(
        new SocialOrgKaaryakartaaCountBAL(
          // data['MainAOOID'],
          // data['MainAOOName'],
          0,
          getLabel('Total'),
          totalCount,
        ),
      );
    }

    tgLstStudentCategory = [];
    if (listStudentCountByCategory.length > 0) {
      int studentCount = 0, totalStudent = 0;
      for (var data in listStudentCountByCategory) {
        studentCount = (data['CountByStudentCategory'] == null ? 0 : data['CountByStudentCategory']);
        totalStudent = totalStudent + studentCount;
        tgLstStudentCategory.add(new StudentCategoryCountBAL(data['StudentCategoryID'], data['StudentCategoryName'], studentCount));
      }
      // Totals row
      tgLstStudentCategory.add(new StudentCategoryCountBAL(0, getLabel('Total'), totalStudent));
    }

    tgLstVyavasaayeeCategory = [];
    if (listVyavasaayeeCountByCategory.length > 0) {
      int vyavasaayeeCount = 0, totalVyavasaayee = 0;
      for (var data in listVyavasaayeeCountByCategory) {
        vyavasaayeeCount = (data['CountByVyavasaayeeCategory'] == null ? 0 : data['CountByVyavasaayeeCategory']);
        totalVyavasaayee = totalVyavasaayee + vyavasaayeeCount;
        tgLstVyavasaayeeCategory.add(new VyavasaayeeCategoryCountBAL(data['VyavasaayeeCategoryID'], data['VyavasaayeeCategoryName'], vyavasaayeeCount));
      }
      // Totals row
      tgLstVyavasaayeeCategory.add(new VyavasaayeeCategoryCountBAL(0, getLabel('Total'), totalVyavasaayee));
    }

    tgLstYesterdayVruttaSummary = [];
    if (listYesterdayVruttaSummary.length > 0) {
      int shCnt = 0, totalShaakhaa = 0, spCnt = 0, totalSaaptaa = 0, mdCnt = 0, totalMandali = 0;
      for (var data in listYesterdayVruttaSummary) {
        shCnt = (data['ShaakhaaCount'] == null ? 0 : data['ShaakhaaCount']);
        totalShaakhaa = totalShaakhaa + shCnt;
        spCnt = (data['SaaptaahikCount'] == null ? 0 : data['SaaptaahikCount']);
        totalSaaptaa = totalSaaptaa + spCnt;
        mdCnt = (data['MilanMandaliCount'] == null ? 0 : data['MilanMandaliCount']);
        totalMandali = totalMandali + mdCnt;
        tgLstYesterdayVruttaSummary.add(new YesterdayVruttaSummaryBAL(data['GeoUnitID'], data['GeoUnitName'], data['VayogatID'], data['VayogatCode'], shCnt, spCnt, mdCnt));
      }
      // Totals row
      tgLstYesterdayVruttaSummary.add(new YesterdayVruttaSummaryBAL(0, getLabel('Total'), 0, '', totalShaakhaa, totalSaaptaa, totalMandali));
    }

    tgLstYesterdayVruttaDetail = [];
    if (listYesterdayVruttaDetail.length > 0) {
      int baalCnt = 0, totalBaal = 0, tarunVidyaarthiCnt = 0, totalTarunVidyaarthi = 0;
      int tarunVyavasaayeeCnt = 0, totalTarunVyavasaayee = 0, proudhCnt = 0, totalProudh = 0;
      int shishuCnt = 0, totalShishu = 0, abhyaagatCnt = 0, totalAbhyaagat = 0;
      for (var data in listYesterdayVruttaDetail) {
        baalCnt = (data['BaalVidyaarthiCount'] == null ? 0 : data['BaalVidyaarthiCount']);
        totalBaal = totalBaal + baalCnt;
        tarunVidyaarthiCnt = (data['TarunVidyaarthiCount'] == null ? 0 : data['TarunVidyaarthiCount']);
        totalTarunVidyaarthi = totalTarunVidyaarthi + tarunVidyaarthiCnt;
        tarunVyavasaayeeCnt = (data['TarunVyavasaayeeCount'] == null ? 0 : data['TarunVyavasaayeeCount']);
        totalTarunVyavasaayee = totalTarunVyavasaayee + tarunVyavasaayeeCnt;
        proudhCnt = (data['ProudhaVyavasaayeeCount'] == null ? 0 : data['ProudhaVyavasaayeeCount']);
        totalProudh = totalProudh + proudhCnt;
        shishuCnt = (data['ShishuCount'] == null ? 0 : data['ShishuCount']);
        totalShishu = totalShishu + shishuCnt;
        abhyaagatCnt = (data['AbhyaagatCount'] == null ? 0 : data['AbhyaagatCount']);
        totalAbhyaagat = totalAbhyaagat + abhyaagatCnt;
        tgLstYesterdayVruttaDetail.add(
          new YesterdayVruttaDetailBAL(
            data['GeoUnitID'],
            data['ShaakhaaID'],
            data['GeoUnitName'],
            data['FrequencyID'],
            data['FrequencyCode'],
            data['VayogatID'],
            data['VayogatCode'],
            shishuCnt,
            baalCnt,
            tarunVidyaarthiCnt,
            tarunVyavasaayeeCnt,
            proudhCnt,
            abhyaagatCnt,
          ),
        );
      }
      // Totals row
      tgLstYesterdayVruttaDetail.add(
        new YesterdayVruttaDetailBAL(0, 0, getLabel('Total'), 0, '', 0, '', totalShishu, totalBaal, totalTarunVidyaarthi, totalTarunVyavasaayee, totalProudh, totalAbhyaagat),
      );
    }

    tgLstSankalpByAadhaarData = [];
    if (listSankalpByAadhaar.length > 0) {
      int maasikMilanCount = 0,
          sanghaMandaliCount = 0,
          shaakhaa = 0,
          saaptaa = 0,
          totalShaakhaa = 0,
          totalSaaptaa = 0,
          totalmaasikMilanCount = 0,
          totalsanghaMandaliCount = 0,
          totalsankalpitSanghaMandalikCount = 0,
          totalsankalpitMasikMilankCount = 0,
          sankalpitSanghaMandalikCount = 0,
          sankalpitMasikMilankCount = 0;
      for (var data in listSankalpByAadhaar) {
        shaakhaa = (data['SankalpitShaakhaaCount'] == null ? 0 : data['SankalpitShaakhaaCount']);
        totalShaakhaa = totalShaakhaa + shaakhaa;

        saaptaa = (data['SankalpitSaaptaahikCount'] == null ? 0 : data['SankalpitSaaptaahikCount']);
        totalSaaptaa = totalSaaptaa + saaptaa;

        sankalpitMasikMilankCount = (data['SankalpitMasikMilankCount'] == null ? 0 : data['SankalpitMasikMilankCount']);
        totalsankalpitMasikMilankCount = totalsankalpitMasikMilankCount + sankalpitMasikMilankCount;

        sankalpitSanghaMandalikCount = (data['SankalpitSanghaMandalikCount'] == null ? 0 : data['SankalpitSanghaMandalikCount']);
        totalsankalpitSanghaMandalikCount = totalsankalpitSanghaMandalikCount + sankalpitSanghaMandalikCount;

        sanghaMandaliCount = (data['SanghaMandaliCount'] == null ? 0 : data['SanghaMandaliCount']);
        totalsanghaMandaliCount = totalsanghaMandaliCount + sanghaMandaliCount;

        maasikMilanCount = (data['MaasikMilanCount'] == null ? 0 : data['MaasikMilanCount']);
        totalmaasikMilanCount = totalmaasikMilanCount + maasikMilanCount;

        tgLstSankalpByAadhaarData.add(
          new SankalpByAadhaarBAL(data['VayogatID'], data['VayogatCode'], data['SankalpAadhaar'], shaakhaa, saaptaa, sankalpitMasikMilankCount, sankalpitSanghaMandalikCount),
        );
      }
      // Totals row
      tgLstSankalpByAadhaarData.add(new SankalpByAadhaarBAL(0, getLabel('Total'), '', totalShaakhaa, totalSaaptaa, totalsankalpitMasikMilankCount, totalsankalpitSanghaMandalikCount));
    }

    tgLstBhaugolikVistaar = [];
    if (listBhaugolikVistaar.length > 0) {
      if (listBhaugolikVistaar['TotalNagarCount'] != null && listBhaugolikVistaar['TotalNagarCount'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Nagar',
            listBhaugolikVistaar['TotalNagarCount'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCount'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCount'],
            listBhaugolikVistaar['MandaliYuktaNagarCount'],
            listBhaugolikVistaar['GatividhiYuktaNagarCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalUpNagarCount'] != null && listBhaugolikVistaar['TotalUpNagarCount'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'upnagarUpkhanda',
            listBhaugolikVistaar['TotalUpNagarCount'],
            listBhaugolikVistaar['ShaakhaaYuktaUpNagarCount'],
            listBhaugolikVistaar['SaaptaahikYuktaUpNagarCount'],
            listBhaugolikVistaar['MandaliYuktaUpNagarCount'],
            listBhaugolikVistaar['GatividhiYuktaUpNagarCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalNagarCountGraamin'] != null && listBhaugolikVistaar['TotalNagarCountGraamin'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'NagarGraamin',
            listBhaugolikVistaar['TotalNagarCountGraamin'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCountGraamin'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCountGraamin'],
            listBhaugolikVistaar['MandaliYuktaNagarCountGraamin'],
            listBhaugolikVistaar['GatividhiYuktaNagarCountGraamin'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalNagarCountShahari'] != null && listBhaugolikVistaar['TotalNagarCountShahari'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'NagarShahari',
            listBhaugolikVistaar['TotalNagarCountShahari'],
            listBhaugolikVistaar['ShaakhaaYuktaNagarCountShahari'],
            listBhaugolikVistaar['SaaptaahikYuktaNagarCountShahari'],
            listBhaugolikVistaar['MandaliYuktaNagarCountShahari'],
            listBhaugolikVistaar['GatividhiYuktaNagarCountShahari'],
          ),
        );
      }
      // if (listBhaugolikVistaar['TotalShaharCount'] != null && listBhaugolikVistaar['TotalShaharCount'] > 0){
      //   tgLstBhaugolikVistaar.add(new BhaugolikVistaarBAL(
      //     'Shahar',
      //     listBhaugolikVistaar['TotalShaharCount'],
      //     listBhaugolikVistaar['ShaakhaaYuktaShaharCount'],
      //     listBhaugolikVistaar['SaaptaahikYuktaShaharCount'],
      //     listBhaugolikVistaar['MandaliYuktaShaharCount'],
      //     listBhaugolikVistaar['GatividhiYuktaShaharCount']
      //   ));
      // }
      if (listBhaugolikVistaar['TotalMandalCount'] != null && listBhaugolikVistaar['TotalMandalCount'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Mandal',
            listBhaugolikVistaar['TotalMandalCount'],
            listBhaugolikVistaar['ShaakhaaYuktaMandalCount'],
            listBhaugolikVistaar['SaaptaahikYuktaMandalCount'],
            listBhaugolikVistaar['MandaliYuktaMandalCount'],
            listBhaugolikVistaar['GatividhiYuktaMandalCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalGraamCount'] != null && listBhaugolikVistaar['TotalGraamCount'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Graam',
            listBhaugolikVistaar['TotalGraamCount'],
            listBhaugolikVistaar['ShaakhaaYuktaGraamCount'],
            listBhaugolikVistaar['SaaptaahikYuktaGraamCount'],
            listBhaugolikVistaar['MandaliYuktaGraamCount'],
            listBhaugolikVistaar['GatividhiYuktaGraamCount'],
          ),
        );
      }
      if (listBhaugolikVistaar['TotalVastiCount'] != null && listBhaugolikVistaar['TotalVastiCount'] > 0) {
        tgLstBhaugolikVistaar.add(
          new BhaugolikVistaarBAL(
            'Vasti',
            listBhaugolikVistaar['TotalVastiCount'],
            listBhaugolikVistaar['ShaakhaaYuktaVastiCount'],
            listBhaugolikVistaar['SaaptaahikYuktaVastiCount'],
            listBhaugolikVistaar['MandaliYuktaVastiCount'],
            listBhaugolikVistaar['GatividhiYuktaVastiCount'],
          ),
        );
      }
    }

    // tgLstLastMonthBhaugolikVistaar = [];
    // if (listLastMonthBhaugolikVistaar != null && listLastMonthBhaugolikVistaar.length > 0) {
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCount'] != null && listLastMonthBhaugolikVistaar['TotalNagarCount'] > 0){
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Nagar',
    //       listLastMonthBhaugolikVistaar['TotalNagarCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'] != null && listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'] > 0){
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'NagarGraamin',
    //       listLastMonthBhaugolikVistaar['TotalNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCountGraamin'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCountGraamin']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalNagarCountShahari'] != null && listLastMonthBhaugolikVistaar['TotalNagarCountShahari'] > 0){
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'NagarShahari',
    //       listLastMonthBhaugolikVistaar['TotalNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaNagarCountShahari'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaNagarCountShahari']
    //     ));
    //   }
    //   // if (listLastMonthBhaugolikVistaar['TotalShaharCount'] != null && listLastMonthBhaugolikVistaar['TotalShaharCount'] > 0){
    //   //   tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //   //     'Shahar',
    //   //     listLastMonthBhaugolikVistaar['TotalShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['ShaakhaaYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['SaaptaahikYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['MandaliYuktaShaharCount'],
    //   //     listLastMonthBhaugolikVistaar['GatividhiYuktaShaharCount']
    //   //   ));
    //   // }
    //   if (listLastMonthBhaugolikVistaar['TotalMandalCount'] != null && listLastMonthBhaugolikVistaar['TotalMandalCount'] > 0) {
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Mandal',
    //       listLastMonthBhaugolikVistaar['TotalMandalCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaMandalCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaMandalCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalGraamCount'] != null && listLastMonthBhaugolikVistaar['TotalGraamCount'] > 0) {
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Graam',
    //       listLastMonthBhaugolikVistaar['TotalGraamCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaGraamCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaGraamCount']
    //     ));
    //   }
    //   if (listLastMonthBhaugolikVistaar['TotalVastiCount'] != null && listLastMonthBhaugolikVistaar['TotalVastiCount'] > 0) {
    //     tgLstLastMonthBhaugolikVistaar.add(new BhaugolikVistaarBAL(
    //       'Vasti',
    //       listLastMonthBhaugolikVistaar['TotalVastiCount'],
    //       listLastMonthBhaugolikVistaar['ShaakhaaYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['SaaptaahikYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['MandaliYuktaVastiCount'],
    //       listLastMonthBhaugolikVistaar['GatividhiYuktaVastiCount']
    //     ));
    //   }
    // }

    //await DatabaseHelper.reCreate('HomeScreenData', dataList);
  }
  //return "Successfull";
  return responseBody;
}

Future<dynamic> getJoinRSSData(String strInputBody) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(Uri.parse(urlGetJoinRSSGridForApp));
  print(strInputBody);
  var response = await http.post(Uri.parse(urlGetJoinRSSGridForApp), headers: jHeaders, body: strInputBody);
  // log(response.body);
  var responseBody = json.decode(response.body);

  log(jsonEncode(responseBody));

  return responseBody;
}

Future<List<dynamic>> getJoinRSSList(String strInputBody) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetJoinRSSGridForApp), headers: jHeaders, body: strInputBody);

  var responseBody = json.decode(response.body);

  return responseBody['ListJoinRSS'];
}

Future<int?> saveJoinRSSForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveJoinRSSForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  log(urlSaveJoinRSSForApp);
  log("Printing the data >>>>>>>>> ${jsonEncode(responseBody)}");

  return int.tryParse((responseBody['OutputJoinRSSID'] ?? "").toString());
}

Future<void> saveVijayaDashamiUtsavData(BuildContext context, Map<String, dynamic> inputJson, bool showLoader) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(saveupdatevijayadashamiutsav),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response: ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
  }
}

Future<String?> saveVijayaDashamiImageData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(savevijayadashamiutsavfiles);
  var response = await http.post(
    Uri.parse(savevijayadashamiutsavfiles),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response saveVijayaDashamiImageData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    return responseData["Message"].toString();
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> deleteVijayaDashamiImageData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(deletevijayadashamiutsavfiles),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response deleteVijayaDashamiImageData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success") {
      return true;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> saveVishishthaAtithiData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(savesajjanskhatianyapravbhavilok), headers: jHeaders, body: jsonEncode(inputJson));

  log("savesajjanskhatianyapravbhavilok: $savesajjanskhatianyapravbhavilok");
  log("Response: ${response.body}");
  log("response.statusCode: ${response.statusCode}");

  final _data = jsonDecode(response.body);

  Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200 && _data["Status"].toString() == "200" && _data["dublicatesajjannumber"]?.toString().isEmpty == true && _data["dublicateanyanumber"]?.toString().isEmpty == true) {
    Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    return true;
  } else {
    Statics.showMessageDialog(context, Statics.getLabel("alreadyExistMobile").replaceAll("{number}", "${_data["dublicatesajjannumber"]}, ${_data["dublicateanyanumber"]}"));
    return false;
  }
}

Future<GetVijayadashamiDataByGeoUnitModel?> getVijayaDashamiUtsavDataByGeounit(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return null;
    }
    var response = await http.post(Uri.parse(getvijayadashamiutsavbyid), headers: jHeaders, body: jsonEncode(inputJson));

    Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final responseData = json.decode(response.body);
      log("getvijayadashamiutsavbyid >>>>>>> $responseData");

      GetVijayadashamiDataByGeoUnitModel model = GetVijayadashamiDataByGeoUnitModel.fromJson(data);

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<GetVijayadashamiReportModel?> getVijayaDashamiUtsavReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    var response = await http.post(Uri.parse(getvijayadashamiutsavreport), headers: jHeaders, body: jsonEncode(inputJson));

    Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      GetVijayadashamiReportModel model = GetVijayadashamiReportModel.fromJson(data);
      log("vijayadashamiReport >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<VijayadashamiExcelRespModel?> getVijayaDashamiUtsavExcelReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(vijayadashamiReportApi);

  try {
    var response = await http.post(Uri.parse(vijayadashamiReportApi), headers: jHeaders, body: jsonEncode(inputJson));

    Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      VijayadashamiExcelRespModel? model;

      if (data["Status"] == "200" || data["Status"] == "Success") {
        model = VijayadashamiExcelRespModel.fromJson(data);
        log("vijayadashamiExcelReport >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      }

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<GruhAbhiyaanVruttaDataModel?> getDataforGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(getDataforGruhAbhiyaanApi);

  try {
    var response = await http.post(Uri.parse(getDataforGruhAbhiyaanApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        GruhAbhiyaanVruttaDataModel model = GruhAbhiyaanVruttaDataModel.fromJson(data);
        log("getDataforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

        return model; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<GruhAbhiyaanVruttaDataModel?> getPreviousDataforGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(urlGetAllAbhiyaanVruttaData);

  try {
    var response = await http.post(Uri.parse(urlGetAllAbhiyaanVruttaData), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        GruhAbhiyaanVruttaDataModel model = GruhAbhiyaanVruttaDataModel.fromJson(data);
        log("getPreviousDataforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

        return model; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<bool?> removeSwayamsevakFromToliFun(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(urlRemoveSwayamsevakFromToli);

  try {
    var response = await http.post(Uri.parse(urlRemoveSwayamsevakFromToli), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        return true; // ✅ return karna zaroori hai
      }
      return false; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<GruhAbhiyaanReportModel?> getReportforGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(getReportforGruhAbhiyaanApi);

  try {
    var response = await http.post(Uri.parse(getReportforGruhAbhiyaanApi), headers: jHeaders, body: jsonEncode(inputJson));

    // if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        GruhAbhiyaanReportModel model = GruhAbhiyaanReportModel.fromJson(data);
        log("getReportforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

        return model; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<GeoUnitMasterBAL>?> getAbhiyaanGeoUnitMasterData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(getAbhiyaanGeoUnitListApi);

  try {
    var response = await http.post(Uri.parse(getAbhiyaanGeoUnitListApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        List<Map<String, dynamic>> abhiyaanGeoUnitMaster = (data['GeoUnitListforAbhiyaan'] as List).map((item) => item as Map<String, dynamic>).toList();

        if (abhiyaanGeoUnitMaster.length > 0) {
          log("deleting from AbhiyaanGeoUnitMaster db >>>>>>>>>>>>>> ");
          await DatabaseHelper.executeQuery('DELETE FROM AbhiyaanGeoUnitMaster WHERE isAbhiyaan = 1');

          log("inserting in AbhiyaanGeoUnitMaster db >>>>>>>>>>>>>> ");

// 2. Bulk upsert into the table
          final result = await DatabaseHelper.bulkUpsert<Map<String, dynamic>>(
            tableName: 'AbhiyaanGeoUnitMaster',
            items: abhiyaanGeoUnitMaster,
            toMap: (item) => item,
            keyColumns: ['GeoUnitID'],
            hasUniqueConstraint: true, // pkid is your PRIMARY KEY
          );
        }

        // AbhiyaanGeoUnitListModel model = AbhiyaanGeoUnitListModel.fromJson(data);
        // log("getAbhiyaanGeoUnitMasterData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
        if (context != null) Navigator.of(context, rootNavigator: true).pop();

        return null; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("printing the Exception: $e");
    return null;
  }
}

Future<AbhiyanSwayamsevakdata?> saveDataforGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(saveDataforGruhAbhiyaanApi);

  try {
    var response = await http.post(Uri.parse(saveDataforGruhAbhiyaanApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("saveDataforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      if (data["Status"] == "200" || data["Status"] == "Success") {
        AbhiyanSwayamsevakResponse model = AbhiyanSwayamsevakResponse.fromJson(data);

        return model.abhiyanSwayamsevakData?.first; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      log("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    log("Exception: $e");
    return null;
  }
}

Future<dynamic> saveVisheshVyaktiDataforGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(addvisheshgruhApi);

  try {
    var response = await http.post(Uri.parse(addvisheshgruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("saveVisheshVyaktiDataforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      if (data["Status"] == "200" || data["Status"] == "Success") {
        return true; // ✅ return karna zaroori hai
      }
      return data["Names"]; // ✅ error case
    } else {
      log("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    log("Exception: $e");
    return null;
  }
}

Future<bool> saveDataforPramukhGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(saveDataforPramukhGruhAbhiyaanApi);

  try {
    var response = await http.post(Uri.parse(saveDataforPramukhGruhAbhiyaanApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("saveDataforPramukhGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      if (data["Status"] == "200" || data["Status"] == "Success") {
        return true; // ✅ return karna zaroori hai
      }
      return false; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return false; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return false;
  }
}

Future<GruhAbhiyaanVruttaDataModel?> addToToliListData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(addToToliListApi);

  try {
    var response = await http.post(Uri.parse(addToToliListApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "200" || data["Status"] == "Success") {
        GruhAbhiyaanVruttaDataModel model = GruhAbhiyaanVruttaDataModel.fromJson(data);
        log("getDataforGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

        return model; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<List<AbhiyanSwayamsevakList>?> getSwayamsevakForGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(getSwayamsevakForGruhApi);

  try {
    var response = await http.post(Uri.parse(getSwayamsevakForGruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "Success") {
        log("getSwayamsevakForGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
        SearchAbhiyaanKaryakartaRespModel model = SearchAbhiyaanKaryakartaRespModel.fromJson(data);

        return model.karyakartList; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<List<AbhiyanSwayamsevakList>?> searchPramukhGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(searchPramukhForGruhApi);

  try {
    var response = await http.post(Uri.parse(searchPramukhForGruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "Success" || data["Status"] == "200") {
        SearchAbhiyaanKaryakartaRespModel model = SearchAbhiyaanKaryakartaRespModel.fromJson(data);
        log("searchPramukhGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

        return model.swayamsevakList; // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<bool> saveSwayamsevakForGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(saveSwayamsevakForGruhApi);

  try {
    var response = await http.post(Uri.parse(saveSwayamsevakForGruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("saveSwayamsevakForGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      if (data["Status"] == "200") {
        return true; // ✅ return karna zaroori hai
      }
      return false; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return false; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return false;
  }
}

Future<bool> saveAsPramukhForGruhAbhiyaan(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(saveAsPramukhForGruhApi);

  try {
    var response = await http.post(Uri.parse(saveAsPramukhForGruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("saveSwayamsevakForGruhAbhiyaan >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      if (data["Status"] == "200") {
        return true; // ✅ return karna zaroori hai
      }
      return false; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return false; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return false;
  }
}

Future<bool> addSwayamsevakInListForGruhData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(addSwayamsevakInListForGruhApi);

  try {
    var response = await http.post(Uri.parse(addSwayamsevakInListForGruhApi), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      log("addSwayamsevakInListForGruhData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      if (data["Status"] == "200" || data["Status"] == "Success") {
        return true; // ✅ return karna zaroori hai
      }
      return false; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return false; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return false;
  }
}

Future<dynamic> getJoinRSSDataByID(String joinRSSID, String type) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var inptuData = json.encode({"AppUserID": userDetails["userID"], "JoinRSSID": int.parse(joinRSSID)});

  var response = await http.post(Uri.parse(urlGetJoinRSSDataForApp), headers: jHeaders, body: inptuData);

  var responseBody = json.decode(response.body);
  log("inptuData --> $inptuData");
  log("responseBody --> $responseBody");
  var data = responseBody['JoinRSSData'];

  return data;
}

Future<Map<String, dynamic>> getSwayamSevakMembersInSoochi(String swayamSevakID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return {};
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetSwayamsevakSoochisForApp), headers: jHeaders, body: json.encode({"SwayamsevakID": swayamSevakID}));

  var responseBody = json.decode(response.body);

  return responseBody['SwayamsevakSoochis'];
}

Future<List<dynamic>> getShaakhaaPatForApp(String shaakhaaID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetShaakhaaPatForApp), headers: jHeaders, body: json.encode({"ShaakhaaID": shaakhaaID, "AppUserID": userDetails["userID"]}));
  var responseBody = json.decode(response.body);
  log("{ ShaakhaaID: $shaakhaaID }");
  log("{ responseBody: $responseBody }");
  return responseBody['ShaakhaaPat'];
}

Future<List<dynamic>> getSanghaPreritSanstha(String praantID, String? sanghaPreritSansthaaID, String? sanghaPreritSansthaaName) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  final _body = {"AppUserID": userDetails["userID"], "PraantID": praantID, "SanghaPreritSansthaaID": sanghaPreritSansthaaID, "SanghaPreritSansthaaName": sanghaPreritSansthaaName};

  log(json.encode(_body));
  log(urlGetSanghaPreritSansthaaForApp);

  var response = await http.post(
    Uri.parse(urlGetSanghaPreritSansthaaForApp),
    headers: jHeaders,
    body: json.encode(_body),
  );

  var responseBody = json.decode(response.body);

  log(json.encode(responseBody));
  return responseBody['SanghaPreritSansthaaList'];
}

Future<EvenMasterRespModel> getEventList({int? eventID, String? searchPattern, String? fromDate, String? toDate, int isfuture = 1, int? isanya, int? geounitid, int? eventtype}) =>
    EventRepository.instance
        .getEventList(eventID: eventID, searchPattern: searchPattern, fromDate: fromDate, toDate: toDate, isfuture: isfuture, isanya: isanya, geounitid: geounitid, eventtype: eventtype);

Future<EvenAttendanceRespModel?> getEventStatusForAllSwayamsevakData(Map<String, dynamic> inputJson) => EventRepository.instance.getEventStatusForAllSwayamsevakData(inputJson);

Future<UpastitReportRespModel?> getUpastitReportData({int? eventID, int? geoUnitID}) => EventRepository.instance.getUpastitReportData(eventID: eventID, geoUnitID: geoUnitID);

Future<bool> changeEventStatusForSwayamsevakData(Map<String, dynamic> inputJson) => EventRepository.instance.changeEventStatusForSwayamsevakData(inputJson);

Future<String> saveEventDetails(String inputJson) => EventRepository.instance.saveEventDetails(inputJson);

Future<bool?> saveDuplicateEventDetails(String inputJson) => EventRepository.instance.saveDuplicateEventDetails(inputJson);

Future<List<dynamic>> getCalenderEventsList(String? swayamsevakCalendarID, String month, String year) => EventRepository.instance.getCalenderEventsList(swayamsevakCalendarID, month, year);

Future<List<dynamic>> getEventMembers(var eventID, var swayamSevakID, var apekshitOrSharing) => EventRepository.instance.getEventMembers(eventID, swayamSevakID, apekshitOrSharing);

Future<void> deleteUserToken() async {
  print("started");
  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return;
    }

    SharedPreferences pref = await SharedPreferences.getInstance();
    final _deviceToken = await pref.getString("deviceToken");

    Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

    print(deleteUserDeviceToken);

    final body = {"swayamsevakid": userDetails["userID"], "deviceToken": _deviceToken};
    print(body);

    var response = await http.post(Uri.parse(deleteUserDeviceToken), headers: jHeaders, body: json.encode(body));

    print(response.body);
  } catch (e) {
    print(e);
  }
}

Future<String> saveEventMembers(String inputJson) => EventRepository.instance.saveEventMembers(inputJson);

Future<String> deleteEventMembers(String inputJson) => EventRepository.instance.deleteEventMembers(inputJson);

Future<bool> deleteEventData(String inputJson) => EventRepository.instance.deleteEventData(inputJson);

Future<({bool success, String message})> sendEventNotiToSwayamsevak({
  required int modifiedBy,
  required String swayamsevakids,
  required String text,
  required int eventID,
}) =>
    EventRepository.instance.sendEventNotiToSwayamsevak(
      modifiedBy: modifiedBy,
      swayamsevakids: swayamsevakids,
      text: text,
      eventID: eventID,
    );

Future<String> changeEventOwnerForApp(String inputJson) => EventRepository.instance.changeEventOwnerForApp(inputJson);

Future<String> saveEventVruttaForApp(String inputJson) => EventRepository.instance.saveEventVruttaForApp(inputJson);

Future<EventVruttaNewRespModel?> getEventVruttaList(var eventID, [var eventVruttaID]) => EventRepository.instance.getEventVruttaList(eventID, eventVruttaID);

Future<String> deleteEventVrutta(String inputJson) => EventRepository.instance.deleteEventVrutta(inputJson);

Future<({bool success, String message})> deleteEventVruttaMedia({required int eventID, required int mediaID, int? modifiedBy}) =>
    EventRepository.instance.deleteEventVruttaMedia(eventID: eventID, mediaID: mediaID, modifiedBy: modifiedBy);

Future<({bool success, String message})> saveEventFiles({
  required int eventID,
  int? modifiedBy,
  String mahiti = '',
  required String base64,
  String filepath = '',
}) =>
    EventRepository.instance.saveEventFiles(
      eventID: eventID,
      modifiedBy: modifiedBy,
      mahiti: mahiti,
      base64: base64,
      filepath: filepath,
    );

Future<({bool success, String message})> deleteEventMedia({
  int? eventID,
  int? mediaPkId,
}) =>
    EventRepository.instance.deleteEventMedia(
      eventID: eventID,
      mediaPkId: mediaPkId,
    );

Future<int?> checkEventStatus({required int eventID, required int swayamsevakID}) => EventRepository.instance.checkEventStatus(eventID: eventID, swayamsevakID: swayamsevakID);

Future<dynamic> getAnnualBaithakEkatritVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(strInput);
  log(urlGetAnnualBaithakEkatritVruttaForApp);
  var response = await http.post(Uri.parse(urlGetAnnualBaithakEkatritVruttaForApp), headers: jHeaders, body: strInput);

  var responseBody = json.decode(response.body);
  log(responseBody.toString());
  return responseBody['EkatritVrutta'];
}

Future<SankalitBaithakVruttaDataNamesModel?> getSankalitBaithakVruttaDataNames(String strInput) async {
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return null;
    }
    print(strInput);
    print(Uri.parse(getSankalitBaithakVruttaDeatilsNames));
    var response = await http.post(Uri.parse(getSankalitBaithakVruttaDeatilsNames), headers: jHeaders, body: strInput);
    if (response.statusCode == 200) {
      var responseBody = json.decode(response.body);
      log(responseBody.toString());

      return SankalitBaithakVruttaDataNamesModel.fromJson(responseBody);
    } else {
      log("Error: ${response.statusCode}");
      return null;
    }
  } catch (e) {
    log("Exception: $e");
    return null;
  }
}

// Future<dynamic> getTulnatmakBaithakEkatritVruttaForApp(String strInput) async {
//   Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
//
//   print(strInput);
//   print(Uri.parse(tulnatmakEkatritVruttaForApp));
//   var response = await http.post(Uri.parse(tulnatmakEkatritVruttaForApp), headers: jHeaders, body: strInput);
//
//   var responseBody = json.decode(response.body);
//   log(responseBody.toString());
// }

Future<TulnatmakBaithakResponse?> getTulnatmakBaithakEkatritVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(strInput);
  log(tulnatmakEkatritVruttaForApp);

  var response = await http.post(Uri.parse(tulnatmakEkatritVruttaForApp), headers: jHeaders, body: strInput);

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log(responseBody.toString());

    // Parse the response body into the model
    TulnatmakBaithakResponse tulnatmakBaithakResponse = TulnatmakBaithakResponse.fromJson(responseBody);

    return tulnatmakBaithakResponse;
  } else {
    // Handle error
    log("Failed to load data: ${response.statusCode}");
    return null;
  }
}

Future<GetVastiDataByIdModel?> getVastidataByIDForApp(context, String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(strInput);
  print(Uri.parse(getvastiSarvekshan));

  var response = await http.post(Uri.parse(getvastiSarvekshan), headers: jHeaders, body: strInput);

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log(responseBody.toString());

    // Parse the response body into the model
    GetVastiDataByIdModel vastiDataByIdModel = GetVastiDataByIdModel.fromJson(responseBody);
    Navigator.of(context, rootNavigator: true).pop();

    return vastiDataByIdModel;
  } else {
    // Handle error
    log("Failed to load data: ${response.statusCode}");
    Navigator.of(context, rootNavigator: true).pop();

    return null;
  }
}

Future<dynamic> getAnnualBaithakNagarVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetAnnualBaithakNagarVruttaForApp), headers: jHeaders, body: strInput);
  // print(strInput);
  // print(Uri.parse(urlGetAnnualBaithakNagarVruttaForApp));
  var responseBody = json.decode(response.body);

  return responseBody['NagarVrutta'];
}

Future<NIrikshanBiathakVruttaModel?> getNirikshanAnnualBaithakNagarVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(getnirikshanbhaithakvruttaforapp), headers: jHeaders, body: strInput);
  print("getNirikshanAnnualBaithakNagarVruttaForApp => $strInput");
  print(Uri.parse(getnirikshanbhaithakvruttaforapp));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    print("responseBody --> $responseBody");
    return NIrikshanBiathakVruttaModel.fromJson(responseBody);
  } else {
    // Handle error
    print('Failed to load data: ${response.statusCode}');
    return null;
  }
}

Future<String> saveAnnualBaithakNagarVruttaForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveAnnualBaithakNagarVruttaForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['AnnualBaithakNagarVruttaID'].toString();
}

Future<List<dynamic>> getAnnualBaithakShaakhaaVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetAnnualBaithakShaakhaaVruttaForApp), headers: jHeaders, body: strInput);

  print(Uri.parse(urlGetAnnualBaithakShaakhaaVruttaForApp));
  print(strInput.toString());
  var responseBody = json.decode(response.body);

  return responseBody['ListShaakhaaVrutta'];
}

Future<List<dynamic>> getAnnualBaithakShaakhaaVruttaForAppById(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(GetAnnualBaithakShaakhaaVruttaForAppbyid), headers: jHeaders, body: strInput);

  print(Uri.parse(GetAnnualBaithakShaakhaaVruttaForAppbyid));
  print(strInput.toString());
  var responseBody = json.decode(response.body);
  log("responseBody getAnnualBaithakShaakhaaVruttaForAppById ${jsonEncode(responseBody)}");
  return responseBody['ListShaakhaaVrutta'];
}

Future<String> saveAnnualBaithakShaakhaaVruttaForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return '';
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveAnnualBaithakShaakhaaVruttaForApp), headers: jHeaders, body: inputJson);

  print(Uri.parse(urlSaveAnnualBaithakShaakhaaVruttaForApp));
  var responseBody = json.decode(response.body);

  return responseBody['AnnualBaithakShaakhaaVruttaID'].toString();
}

Future<List<dynamic>> getAnnualBaithakShaakhaaViheenForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetAnnualBaithakShaakhaaViheenForApp), headers: jHeaders, body: strInput);
  print(strInput);
  // print(Uri.parse(urlGetAnnualBaithakShaakhaaViheenForApp));
  var responseBody = json.decode(response.body);

  return responseBody['ListShaakhaaViheenVrutta'];
}

Future<String> saveAnnualBaithakShaakhaaViheenForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return '';
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveAnnualBaithakShaakhaaViheenForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['AnnualBaithakShaakhaaViheenVruttaID'].toString();
}

Future<List<dynamic>> getAnnualBaithakMukhyaMaargForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetAnnualBaithakMukhyaMaargForApp), headers: jHeaders, body: strInput);
  // print(strInput);
  // print(Uri.parse(urlGetAnnualBaithakMukhyaMaargForApp));
  var responseBody = json.decode(response.body);

  return responseBody['ListMukhyaMaargVrutta'];
}

Future<String> saveAnnualBaithakMukhyaMaargForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveAnnualBaithakMukhyaMaargForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['AnnualBaithakMukhyaMaargVruttaID'].toString();
}

Future<List<dynamic>> getAnnualBaithakGraamVikasForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetAnnualBaithakGraamVikasForApp), headers: jHeaders, body: strInput);
  // print(strInput);
  // print(Uri.parse(urlGetAnnualBaithakGraamVikasForApp));
  var responseBody = json.decode(response.body);

  return responseBody['ListGraamVikasVrutta'];
}

Future<String> saveAnnualBaithakGraamVikasForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveAnnualBaithakGraamVikasForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['AnnualBaithakGraamVikasVruttaID'].toString();
}

Future<List<ShaakhaaVruttaBAL>?> getShaakhaaVruttaListForApp(context, var shaakhaaID) async {
  // final geo = inputJson["GeoUnitID"];

  final _apiData = await OfflineDataApiRepo.getList<ShaakhaaVruttaBAL>(
    // context: context,
    url: urlGetShaakhaaVruttaListForApp,
    body: {"ShaakhaaID": shaakhaaID, "ShaakhaaVruttaID": null},
    parse: (json) => ShaakhaaVruttaBALRespModel.fromJson(json).shaakhaaVruttaList ?? [],
    fromLocal: () => DatabaseHelper.getAllOfflineData<ShaakhaaVruttaBAL>(
      tableName: 'ShaakhaVruttaMaster',
      fromMap: ShaakhaaVruttaBAL.fromMap,
      where: 'ShaakhaaID = ?',
      whereArgs: [shaakhaaID?.toString()],
    ),
  );

  final _draftData = await DatabaseHelper.getAllOfflineData<ShaakhaaVruttaBAL>(
    tableName: 'VruttaDraftMaster',
    fromMap: ShaakhaaVruttaBAL.fromMap,
    where: 'ShaakhaaID = ? AND tablename = ?',
    whereArgs: [shaakhaaID?.toString(), "ShaakhaVruttaMaster"],
  );

// Get all dates available in API data
  final apiDates = (_apiData ?? []).map((e) => e.vruttaDate?.split(' ').first).where((date) => date != null && date!.isNotEmpty).toSet();

// Remove draft records whose date already exists in API data
  final filteredDraftData = _draftData.where((draft) => !apiDates.contains(draft.vruttaDate)).toList();

  final List<ShaakhaaVruttaBAL> combinedData = [...filteredDraftData, ...(_apiData ?? [])];
  // final List<ShaakhaaVruttaBAL> combinedData = [..._draftData, ...(_apiData ?? [])];

  combinedData.sort((a, b) {
    final dateA = DateFormat('dd/MM/yyyy').parse(a.vruttaDate ?? '');
    final dateB = DateFormat('dd/MM/yyyy').parse(b.vruttaDate ?? '');

    return dateB.compareTo(dateA); // Latest first
  });

  return combinedData;
}

Future<ShaakhaaVruttaBAL?> getShaakhaaVruttaDetailsByDateForApp(var shaakhaaID, var vruttadate) async {
  final body = {
    "AppUserID": userDetails["userID"],
    "ShaakhaaID": shaakhaaID,
    "Vruttadate": vruttadate,
  };

  return await OfflineDataApiRepo.getById<ShaakhaaVruttaBAL>(
    url: urlGetShaakhaaVruttabydate,
    body: body,
    showInternetToast: false,
    parse: (json) => ShaakhaaVruttaBALRespModel.fromJson(json).shaakhaaVruttaList?.firstOrNull,
    fromLocal: () async {
      final _res = await DatabaseHelper.getAllOfflineData<ShaakhaaVruttaBAL>(
        tableName: 'ShaakhaVruttaMaster',
        fromMap: ShaakhaaVruttaBAL.fromMap,
        where: 'ShaakhaaID = ? AND VruttaDate LIKE ?',
        whereArgs: [shaakhaaID?.toString(), '${vruttadate}%'],
      );
      return _res.firstOrNull;
    },
  );
}

Future<Map<String, dynamic>?> saveShaakhaaVruttaForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("saveShaakhaaVruttaForApp inputJson -> $inputJson");

  var response = await http.post(Uri.parse(urlSaveShaakhaaVruttaForApp), headers: jHeaders, body: inputJson);
  log("saveShaakhaaVruttaForApp responseBody -> ${response.body}");

  var responseBody = json.decode(response.body);
  return responseBody; //['OutputShaakhaaVruttaID'].toString();
}

Future<GetgeounitNameModel?> getlevelUpdatedata(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetgeounitNamebyid), headers: jHeaders, body: inputJson);

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    GetgeounitNameModel geounitNameModel = GetgeounitNameModel.fromJson(responseBody); // Store response in model
    print("getlevelUpdatedata inputJson -> $inputJson");
    print("getlevelUpdatedata responseBody -> $responseBody");
    return geounitNameModel;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    return null;
  }
}

Future<VastiUpDataListModel?> getVastiUpdata(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(getupnagarmandaldataagainstnagar), headers: jHeaders, body: inputJson);

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    VastiUpDataListModel vastiUpDataListModel = VastiUpDataListModel.fromJson(responseBody); // Store response in model
    print("vastiUpDataListModel inputJson -> $inputJson");
    log("vastiUpDataListModel responseBody -> $responseBody");
    return vastiUpDataListModel;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    return null;
  }
}

Future<void> savelevelUpdatedata(context, String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return;
  }
  showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlUpdategeounitNamebyid), headers: jHeaders, body: inputJson);

  print("Response: ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (response.statusCode == 200) {
    Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    Navigator.of(context, rootNavigator: true).pop();
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<VastiUpDataListModel?> saveUpNagarUpkhandadata(context, String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(updatevastimasndalparent), headers: jHeaders, body: inputJson);

  print("Response: ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (response.statusCode == 200) {
    Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final data = await getVastiUpdata(inputJson);
    Navigator.of(context, rootNavigator: true).pop();
    return data;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Navigator.of(context, rootNavigator: true).pop();
    return null;
  }
}

Future<String> deleteShaakhaaVrutta(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log("deleteShaakhaaVrutta inputJson -> $inputJson");
  var response = await http.post(Uri.parse(urlDeleteShaakhaaVruttaForApp), headers: jHeaders, body: inputJson);
  log("deleteShaakhaaVrutta responseBody -> ${response.body}");
  var responseBody = json.decode(response.body);
  return responseBody['Message'].toString();
}

Future<String> _getDirectoryPathFun(String fileName) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return '';
  }
  Directory? dir;
  if (Platform.isAndroid) {
    dir = Directory('/storage/emulated/0/Download');

    if (!await dir.exists()) {
      dir = await getExternalStorageDirectory();
    }
  } else {
    dir = await getApplicationDocumentsDirectory();
  }
  final ts = DateTime.now().toIso8601String().replaceAll(':', '-').split(".").first;
  final path = '${dir!.path}/${fileName}_$ts.xlsx';
  log(path);
  return path;
}

Future<String> _resolveExcelExportPath(String fileName) async {
  Directory? dir;
  if (Platform.isAndroid) {
    dir = Directory('/storage/emulated/0/Download');

    if (!await dir.exists()) {
      dir = await getExternalStorageDirectory();
    }
  } else {
    dir = await getApplicationDocumentsDirectory();
  }
  final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
  final ts = DateTime.now().toIso8601String().replaceAll(':', '-').split(".").first;
  final path = '${dir!.path}/${safeName}_$ts.xlsx';
  log(path);
  return path;
}

Future<void> _saveAndOpenExcelBytes(List<int> bytes, String fileName, BuildContext context) async {
  final path = await _resolveExcelExportPath(fileName);
  final file = File(path);
  await file.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);

  final result = await OpenFilex.open(file.path);

  if (result.type != ResultType.done) {
    String message;
    switch (result.type) {
      case ResultType.noAppToOpen:
        message = Statics.getLabel("noExcelAppFoundError");
        break;
      case ResultType.error:
        message = Statics.getLabel("errorOccurred");
        break;
      case ResultType.permissionDenied:
        message = Statics.getLabel("noPermissionGiven");
        break;
      default:
        message = Statics.getLabel("unableToOpenFile");
    }

    Fluttertoast.showToast(msg: message, toastLength: Toast.LENGTH_LONG, gravity: ToastGravity.BOTTOM, backgroundColor: Colors.red);
  }
}

/// Sanitizes an Excel worksheet name (max 31 chars, none of [ ] : * ? / \).
String sanitizeExcelSheetName(String name, String fallback) {
  var s = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  if (s.isEmpty) s = fallback;
  return s.length > 31 ? s.substring(0, 31) : s;
}

/// `excel` package's rename()/delete() crash with the installed `archive` version,
/// so the default `Sheet1` entry is renamed directly in `xl/workbook.xml`.
List<int> _renameDefaultExcelSheet(List<int> xlsx, String newName) {
  try {
    final src = ZipDecoder().decodeBytes(xlsx);
    final out = Archive();
    final safe = newName.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

    for (final f in src.files) {
      if (!f.isFile) continue;
      List<int> data = List<int>.from(f.content as List<int>);
      if (f.name == 'xl/workbook.xml') {
        final xml = utf8.decode(data);
        final updated = xml.replaceFirstMapped(
          RegExp(r'(<sheet\b[^>]*?\bname=")Sheet1(")'),
          (m) => '${m[1]}$safe${m[2]}',
        );
        data = utf8.encode(updated);
      }
      out.addFile(ArchiveFile(f.name, data.length, data));
    }

    return ZipEncoder().encode(out) ?? xlsx;
  } catch (e) {
    log('Sheet rename failed: $e');
    return xlsx;
  }
}

/// Exports one or more named worksheets into a single `.xlsx` file and opens it.
Future<void> exportMultiSheetExcel({
  required Map<String, List<List<dynamic>>> sheets,
  required String fileName,
  required BuildContext context,
  bool boldFirstRow = true,
}) async {
  try {
    final excel = Excel.createExcel();
    String? firstSheetName;

    for (final entry in sheets.entries) {
      if (entry.value.isEmpty) continue;
      final cleanName = sanitizeExcelSheetName(entry.key, 'Sheet');
      final Sheet sheet;
      if (firstSheetName == null) {
        firstSheetName = cleanName;
        sheet = excel['Sheet1'];
      } else {
        sheet = excel[cleanName];
      }

      for (final row in entry.value) {
        sheet.appendRow(row);
      }

      if (boldFirstRow) {
        try {
          final colCount = entry.value.first.length;
          for (int c = 0; c < colCount; c++) {
            sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = CellStyle(bold: true);
          }
        } catch (_) {}
      }
    }

    var bytes = excel.encode();
    if (bytes == null) return;
    if (firstSheetName != null && firstSheetName != 'Sheet1') {
      bytes = _renameDefaultExcelSheet(bytes, firstSheetName);
    }

    await _saveAndOpenExcelBytes(bytes, fileName, context);
  } catch (e, st) {
    log("Exception at multi-sheet Excel >>>>>>>>> $e", error: e, stackTrace: st);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(getLabel('failedToExportFileMsg').replaceAll('{error}', getLabel("noExcelAppFoundError")))),
      );
    }
  }
}

Future<void> convertToCsv(List<List<dynamic>> rows, String fileName, BuildContext context) async {
  try {
    final _path = await _getDirectoryPathFun(fileName);
    if (_path.isEmpty) return;

    // Create Excel
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    for (final row in rows) {
      sheet.appendRow(row);
    }

    // Save file
    final bytes = excel.save();
    if (bytes == null) return;
    await _saveAndOpenExcelBytes(bytes, fileName, context);
  } catch (e, st) {
    log("Exception at Excel >>>>>>>>> $e", error: e, stackTrace: st);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(getLabel('failedToExportFileMsg').replaceAll('{error}', getLabel("noExcelAppFoundError")))),
    );
  }

  ///OLD CODE
  // if (Platform.isIOS) {
  //   if (await Permission.storage.request().isGranted) {
  //     try {
  //       Directory documents = await getApplicationDocumentsDirectory();
  //       String dir = documents.path;
  //       var file = "$dir";
  //       File f = new File(file + fileName + ".csv");
  //       print(f.path);
  //       String csv = const ListToCsvConverter().convert(rows);
  //       f.writeAsString(csv);
  //       print(f.path);
  //       await OpenFilex.open(f.path);
  //       return;
  //     } catch (e) {
  //       print(e);
  //       return;
  //     }
  //   } else {
  //     Statics.showToast("Storage permission is not granted");
  //     print("no permission");
  //   }
  // }
  // final deviceInfo = await DeviceInfoPlugin().androidInfo;
  //
  // if (deviceInfo.version.sdkInt > 32) {
  //   if (!await Permission.photos.isGranted) {
  //     await Permission.photos.request();
  //   }
  //   if (await Permission.photos.request().isGranted) {
  //     try {
  //       Directory documents = await getApplicationDocumentsDirectory();
  //       String dir = Platform.isAndroid
  //           ? '/storage/emulated/0/Download/'
  //           : Platform.isIOS
  //               ? documents.path
  //               : "";
  //       var file = "$dir";
  //       File f = new File(file + fileName + ".csv");
  //
  //       print(f.path);
  //       String csv = const ListToCsvConverter().convert(rows);
  //       f.writeAsString(csv);
  //       print(f.path);
  //       await OpenFilex.open(f.path);
  //     } catch (e) {
  //       print(e);
  //     }
  //   } else {
  //     Statics.showToast("Storage permission is not granted");
  //     print("no permission");
  //   }
  // } else {
  //   if (!await Permission.storage.isGranted) {
  //     await Permission.photos.request();
  //   }
  //   if (await Permission.storage.request().isGranted) {
  //     try {
  //       Directory documents = await getApplicationDocumentsDirectory();
  //       String dir = Platform.isAndroid
  //           ? '/storage/emulated/0/Download/'
  //           : Platform.isIOS
  //               ? documents.path
  //               : "";
  //       var file = "$dir";
  //       File f = new File(file + fileName + ".csv");
  //
  //       print(f.path);
  //       // convert rows to String and write as csv file
  //       String csv = const ListToCsvConverter().convert(rows);
  //       f.writeAsString(csv);
  //       print(f.path);
  //       await OpenFilex.open(f.path);
  //     } catch (e) {
  //       print(e);
  //     }
  //   } else {
  //     Statics.showToast("Storage permission is not granted");
  //     print("no permission");
  //   }
  // }
}

Future<String> saveShaakhaaCoordinatesForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveShaakhaaCoordinatesForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<List<dynamic>> getUniversity(var universityID, String? strInput, bool isForDistanceLearning) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlGetEducationUniversitysForApp),
    headers: jHeaders,
    body: json.encode({"PraantID": 1, "EducationUniversityID": universityID, "UniversityName": strInput, "IsForDistanceLearning": isForDistanceLearning}),
  );

  var responseBody = json.decode(response.body);

  return responseBody['EducationUniversityList'];
}

Future<List<dynamic>> getCollege(var educationInstitutionID, var universityID, String? strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlGetEducationInstitutionsForApp),
    headers: jHeaders,
    body: json.encode({"PraantID": 1, "EducationUniversityID": universityID, "EducationInstitutionID": educationInstitutionID, "InstitutionName": strInput}),
  );

  var responseBody = json.decode(response.body);

  return responseBody['EducationInstitutionList'];
}

Future<List<dynamic>> getGetEducationProgramsForApp(var educationProgramID, var universityID, String? strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  var response = await http.post(
    Uri.parse(urlGetEducationProgramsForApp),
    headers: jHeaders,
    body: json.encode({"PraantID": 1, "EducationUniversityID": universityID, "EducationProgramID": educationProgramID, "ProgramName": strInput}),
  );
  var responseBody = json.decode(response.body);
  return responseBody['EducationProgramList'];
}

Future<List<dynamic>> getEducationCoursesForApp(var educationCourseID, var universityID, String? strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlGetEducationCoursesForApp),
    headers: jHeaders,
    body: json.encode({"PraantID": 1, "EducationUniversityID": universityID, "EducationCourseID": educationCourseID, "CourseName": strInput}),
  );

  var responseBody = json.decode(response.body);
  return responseBody['EducationCourseList'];
}

Future<List<dynamic>> getDistrictForApp(String praantID, String? stateID, String? districtID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var request = json.encode({"PraantID": 1, "AppUserID": userDetails['userID'], "StateID": stateID == "" || stateID == "null" ? null : stateID, "DistrictID": districtID == "" ? null : districtID});
  try {
    print(Uri.parse(urlGetDistrictsForApp));
    print(request);
    var response = await http.post(Uri.parse(urlGetDistrictsForApp), headers: jHeaders, body: request);
    log(response.body);
    var responseBody = json.decode(response.body);
    return responseBody['DistrictList'];
  } catch (e) {
    print(">>>> " + e.toString());
    return [];
  }
}

Future<dynamic> getSwayamsevakOtherInfoForApp(String swayamsevakID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(Uri.parse(Statics.urlGetSwayamsevakOtherInfoForApp));
  print({"AppUserID": userDetails['userID'], "SwayamsevakID": swayamsevakID});
  var response = await http.post(Uri.parse(Statics.urlGetSwayamsevakOtherInfoForApp), headers: jHeaders, body: json.encode({"AppUserID": userDetails['userID'], "SwayamsevakID": swayamsevakID}));
  log(response.body);
  var responseBody = json.decode(response.body);
  var data = responseBody['SwayamsevakOtherInfo'];
  return data;
}

Future<List<GeoUnitMasterBAL>> getGeoUnitMasterForApp(
  String geoUnitID,
  String praantID,
  String geoUnitName,
  String levelID,
  String parentMahaanagarID,
  String parentVibhaagID,
  String parentBhaagID,
  String parentShaharID,
  String parentNagarID,
  String parentMandalID,
  String parentGraamID,
  String parentVastiID,
) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(urlGetGeoUnitMasterForApp);

  var response = await http.post(
    Uri.parse(urlGetGeoUnitMasterForApp),
    headers: jHeaders,
    body: json.encode({
      "AppUserID": userDetails['userID'],
      "GeoUnitID": geoUnitID == '' ? null : geoUnitID,
      "PraantID": praantID,
      "GeoUnitName": geoUnitName == '' ? null : geoUnitName,
      "LevelID": levelID == '' ? null : levelID,
      "ParentMahaanagarID": parentMahaanagarID == '' ? null : parentMahaanagarID,
      "ParentVibhaagID": parentVibhaagID == '' ? null : parentVibhaagID,
      "ParentBhaagID": parentBhaagID == '' ? null : parentBhaagID,
      "ParentShaharID": parentShaharID == '' ? null : parentShaharID,
      "ParentNagarID": parentNagarID == '' ? null : parentNagarID,
      "ParentMandalID": parentMandalID == '' ? null : parentMandalID,
      "ParentGraamID": parentGraamID == '' ? null : parentGraamID,
      "ParentVastiID": parentVastiID == '' ? null : parentVastiID,
    }),
  );

  var responseBody = json.decode(response.body);
  List<GeoUnitMasterBAL>? geoUnitList = [];

  responseBody["GeoUnitMasterList"].forEach((data) {
    var info = GeoUnitMasterBAL(
      data['GeoUnitID'],
      data['PraantID'],
      data['LevelID'],
      data['isnew'] ?? 0,
      data['anya'] ?? 0,
      data['GeoUnitName'],
      "",
      data['LevelName'],
      data['GeoUnitName'],
      data['DisplaySequence'],
      null,
      data['ParentKshetraID'],
      data['ParentPraantID'],
      data['ParentMahaanagarID'],
      data['ParentVibhaagID'],
      data['ParentBhaagID'],
      data['ParentNagarID'],
      data['ParentShaharID'],
      data['ParentMandalID'],
      data['ParentVastiID'],
      data['ParentGraamID'],
      data['ParentUpaNagarID'],
      data['issankalpit'],
      data['canEdit'],
      data['GeoUnitNameEnglish'],
      data['GeoUnitNameMarathi'],
      data['GeoUnitNameHindi'],
    );
    geoUnitList.add(info);
  });
  return geoUnitList;
  //return responseBody['GeoUnitMasterList'];
}

Future<List<dynamic>> getShaakhaaSewaVastiLinksForApp(var shaakhaaID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlGetShaakhaaSewaVastiLinksForApp), headers: jHeaders, body: json.encode({"ShaakhaaID": shaakhaaID}));

  var responseBody = json.decode(response.body);

  return responseBody['ShaakhaaSewaVastiLinkList'];
}

Future<String> saveShaakhaaSewaVastiLinkForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveShaakhaaSewaVastiLinkForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['OutputShaakhaaID'].toString();
}

//==============================================================================================================================================
void showLoaderDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // disables tap outside
    builder: (BuildContext context) {
      return PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [CircularProgressIndicator(), SizedBox(width: 20), Flexible(child: Text(Statics.getLabel("loadingDialog"), style: TextStyle(fontSize: 16)))],
            ),
          ),
        ),
      );
    },
  );
}

Future<String> vastiSarvekshanStep1FormSubmit(context, String inputJson, {bool hitGetApi = true}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    var response = await http.post(Uri.parse(vastiSarvekshanstep1Submit), headers: jHeaders, body: inputJson);
    var responseBody = json.decode(response.body);
    print("responseBody  --=> $responseBody");
    print("responseBody  Status --=> ${responseBody["Status"]}");
    if (responseBody["Status"] == "200") {
      log("response --> $response");
      if (hitGetApi) Fluttertoast.showToast(msg: getLabel('dataSavedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();
      return "success";
    } else {
      if (hitGetApi) Fluttertoast.showToast(msg: responseBody['msg'] ?? getLabel('errorOccurred'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();
      return "failed";
    }
  } catch (e) {
    if (hitGetApi) Fluttertoast.showToast(msg: getLabel('errorWithDetails').replaceAll('{error}', e.toString()), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();
    return "error";
  }
}

Future<String> vastiSarvekshanStep2FormSubmit(context, String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    var response = await http.post(Uri.parse(vastiSarvekshanstep2Submit), headers: jHeaders, body: inputJson);
    var responseBody = json.decode(response.body);
    print("responseBody  --=> $responseBody");
    print("responseBody  Status --=> ${responseBody["Status"]}");
    if (responseBody["Status"] == "200") {
      log("response --> $response");
      Fluttertoast.showToast(msg: getLabel('dataSavedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();

      return "success";
    } else {
      Fluttertoast.showToast(msg: responseBody['msg'] ?? getLabel('errorOccurred'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();
      return "failed";
    }
  } catch (e) {
    Fluttertoast.showToast(msg: getLabel('errorWithDetails').replaceAll('{error}', e.toString()), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();
    return "error";
  }
}

Future<String> vastiSarvekshanStep3FormSubmit(context, String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return '';
  }
  showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    var response = await http.post(Uri.parse(vastiSarvekshanstep3Submit), headers: jHeaders, body: inputJson);

    var responseBody = json.decode(response.body);
    print("responseBody  --=> $responseBody");
    print("responseBody  Status --=> ${responseBody["Status"]}");
    if (responseBody["Status"] == "200") {
      log("response --> $response");
      Fluttertoast.showToast(msg: getLabel('dataSavedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();

      return "success";
    } else {
      Fluttertoast.showToast(msg: responseBody['msg'] ?? getLabel('errorOccurred'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      Navigator.of(context, rootNavigator: true).pop();

      return "failed";
    }
  } catch (e) {
    Fluttertoast.showToast(msg: getLabel('errorWithDetails').replaceAll('{error}', e.toString()), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    Navigator.of(context, rootNavigator: true).pop();

    return "error";
  }
}

Future<String> mandalSarvekshanStep1FormSubmit(String inputJson) async {
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return "";
    }
    var response = await http.post(Uri.parse(mandalSarvekshanstep1Submit), headers: jHeaders, body: inputJson);

    var responseBody = json.decode(response.body);

    if (response.statusCode == 200) {
      Fluttertoast.showToast(msg: getLabel('formSubmittedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      return "success";
    } else {
      Fluttertoast.showToast(msg: responseBody['msg'] ?? getLabel('submissionFailedMsg'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      return "failed";
    }
  } catch (e) {
    Fluttertoast.showToast(msg: getLabel('errorWithDetails').replaceAll('{error}', e.toString()), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    return "error";
  }
}

Future<String> mandalSarvekshanStep3FormSubmit(String inputJson) async {
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return "";
    }
    var response = await http.post(Uri.parse(mandalSarvekshanstep3Submit), headers: jHeaders, body: inputJson);

    var responseBody = json.decode(response.body);

    if (response.statusCode == 200) {
      Fluttertoast.showToast(msg: getLabel('formSubmittedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      return "success";
    } else {
      Fluttertoast.showToast(msg: responseBody['msg'] ?? getLabel('submissionFailedMsg'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      return "failed";
    }
  } catch (e) {
    Fluttertoast.showToast(msg: getLabel('errorWithDetails').replaceAll('{error}', e.toString()), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
    return "error";
  }
}

Future<List<dynamic>> getJoinRSSGridByStatus(int geoUnitID, int statusID, String searchString, String fromDate, String toDate) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlGetJoinRSSGridForApp),
    headers: jHeaders,
    body: json.encode({"AppUserID": userDetails["userID"], "SearchCriteria": searchString, "GeoUnitID": geoUnitID, "StatusID": statusID, "JoiningDateFrom": fromDate, "JoiningDateTo": toDate}),
  );

  var responseBody = json.decode(response.body);

  return responseBody['ListJoinRSSByStatus'];
}

Future<List<dynamic>> getSewaVastiForApp(String strInputBody) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(urlGetSewaVastiForApp);
  var response = await http.post(Uri.parse(urlGetSewaVastiForApp), headers: jHeaders, body: strInputBody);

  var responseBody = json.decode(response.body);
  log("strInputBody :--  $strInputBody");
  log("responseBody :--  $responseBody");
  return responseBody['SewaVastiList'];
}

Future<List<Edata>> getSewawastiDownload({required int? cuserid, required int? geounitid}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return [];

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  final _body = {"cuserid": cuserid, "geounitid": geounitid};

  print(urlsevavastiexceldownload);
  log(jsonEncode(_body));

  var response = await http.post(
    Uri.parse(urlsevavastiexceldownload),
    headers: jHeaders,
    body: jsonEncode(_body),
  );

  if (response.statusCode != 200) {
    print("sevavastiexceldownload failed: ${response.statusCode} ${response.body}");
    return [];
  }

  final decoded = jsonDecode(response.body);
  log("sevavastiexceldownload resp: ${decoded}");

  List<dynamic> rawList = [];
  if (decoded is Map<String, dynamic>) {
    final listField = decoded['elist'];
    if (listField is List) rawList = listField;
  } else if (decoded is List) {
    rawList = decoded;
  }

  return rawList.map((e) => Edata.fromJson(e as Map<String, dynamic>)).toList();
}
//
// Future<List<DownloadSewawastiResponse>?> getSewawastiDownload({required int cuserid, required int geounitid}) async {
//   bool? connected = await isInternetConnected();
//   var excelList = [];
//   if (connected != true) {
//     return [];
//   }
//   Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
//   print(urlsevavastiexceldownload);
//   var response = await http.post(Uri.parse(urlsevavastiexceldownload), headers: jHeaders, body: jsonEncode({"cuserid": cuserid, "geounitid": geounitid}));
//   var responsebody = jsonDecode(response.body);
//   if (responsebody != null) {
//     excelList.addAll(responsebody);
//   }
//   return [];
// }

Future<String> saveSewaVastiForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlSaveSewaVastiForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);
  log("saveSewaVastiForApp inputJson  :- $inputJson");
  log("saveSewaVastiForApp responseBody  :- $responseBody");
  return responseBody['SewaVastiID'].toString();
}

Future<String> deleteSewaVastiForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSewaVastiForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

void openUserManual(String strSection) async {
  //await launch('https://drive.google.com/drive/folders/1K6xxqtv6bz64yfBA-Rxh1ifpKah8QRoA');
  if (userDetails['languagePreference'] == 'Marathi') {
    await canLaunch(urlUserManualMarathi + strSection) ? await launch(urlUserManualMarathi + strSection) : throw 'Could not launch $urlUserManualMarathi' + strSection;
  } else if (userDetails['languagePreference'] == 'Hindi') {
    await canLaunch(urlUserManualHindi + strSection) ? await launch(urlUserManualHindi + strSection) : throw 'Could not launch $urlUserManualHindi' + strSection;
  } else {
    await canLaunch(urlUserManualEnglish + strSection) ? await launch(urlUserManualEnglish + strSection) : throw 'Could not launch $urlUserManualEnglish' + strSection;
  }
}

Future<List<dynamic>> getSwayamsevakTransferList(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(urlGetSwayamsevakTransferForAppGrid);

  var response = await http.post(Uri.parse(urlGetSwayamsevakTransferForAppGrid), headers: jHeaders, body: strInput);

  var responseBody = json.decode(response.body);

  log(jsonEncode(responseBody));

  return responseBody['SwayamsevakTransferList'];
}

Future<dynamic> getSwayamsevakTransferByID(String swayamsevakTransferID, String swayamsevakID) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(Uri.parse(urlGetSwayamsevakTransferDetailsForApp));
  print({"AppUserID": userDetails['userID'], "SwayamsevakTransferID": swayamsevakTransferID, "SwayamsevakID": swayamsevakID});
  var response = await http.post(
    Uri.parse(urlGetSwayamsevakTransferDetailsForApp),
    headers: jHeaders,
    body: json.encode({"AppUserID": userDetails['userID'], "SwayamsevakTransferID": swayamsevakTransferID, "SwayamsevakID": swayamsevakID}),
  );

  log(response.body);
  var responseBody = json.decode(response.body);

  return SwayamsevakTransferBAL.fromMap(responseBody['SwayamsevakTransferItem']);
}

Future<String> saveSwayamsevakTransferDetails(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSaveSwayamsevakTransferForApp);
  log(inputJson);

  var response = await http.post(Uri.parse(urlSaveSwayamsevakTransferForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['OutputSwayamsevakTransferID'].toString();
}

Future<String> deleteSwayamsevakTransferForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSwayamsevakTransferForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<String> deleteVisheshVyaktiForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  var response = await http.post(Uri.parse(deleteabhiyangruhasampark), headers: jHeaders, body: inputJson);
  print("response ${response.body}");
  print("inputJson ${inputJson}");
  var responseBody = json.decode(response.body);
  return responseBody['Message'].toString();
}

Future<String> deleteSahbhagiKaryakarta(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(deleteabhiyanswayamsevak), headers: jHeaders, body: inputJson);

  print("response ${response.body}");
  print("inputJson ${inputJson}");
  var responseBody = json.decode(response.body);
  return responseBody['Message'].toString();
}

Future<String> deleteSwayamsevakDataForApp(String inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return "";
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(Uri.parse(urlDeleteSwayamsevakDataForApp), headers: jHeaders, body: inputJson);

  var responseBody = json.decode(response.body);

  return responseBody['Message'].toString();
}

Future<List<dynamic>> getNidhiSankalanVruttaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  var response = await http.post(Uri.parse(urlGetNidhiSankalanVruttaForApp), headers: jHeaders, body: strInput);
  log("getNidhiSankalanVruttaForApp :--- ${response.body}");
  var responseBody = json.decode(response.body);
  return responseBody['ListParticipantVisheshVyakti'] ?? [];
}

Future<List<dynamic>> getShaakhaaToliSadasyaForApp(String strInput) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return [];
  }
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  var response = await http.post(Uri.parse(urlGetShaakhaaToliSadasyaForApp), headers: jHeaders, body: strInput);
  var responseBody = json.decode(response.body);
  return responseBody['ListToliSadasya'];
}

Future<HinduSanmelanModel?> getHinduSanmelanFormData(context, {required String userID, required String? targetGeoUnitID}) async {
  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return null;
    }
    showLoaderDialog(context);

    print("${userID}  --- $targetGeoUnitID  ");
    Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

    log(urlGetHinduSanmelanData);
    print(json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0"}));

    var response = await http.post(
      Uri.parse(urlGetHinduSanmelanData),
      headers: jHeaders,
      body: json.encode({"AppUserID": userID, "GeoUnitID": targetGeoUnitID ?? "0"}),
    );
    // log("response ==>  $response");
    log("response ==>  ${jsonDecode(response.body)}");

    if (response.statusCode == 200) {
      var responseBody = json.decode(response.body);

      if (responseBody["Status"] == "200") {
        Fluttertoast.showToast(msg: getLabel('dataLoadedSuccessfully'), toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
        return HinduSanmelanModel.fromJson(responseBody);
      }
      Fluttertoast.showToast(msg: Statics.getLabel('errorOccurred'), backgroundColor: Colors.red.shade400, toastLength: Toast.LENGTH_SHORT, gravity: ToastGravity.BOTTOM);
      return null;
    } else {
      log("Error: ${response.statusCode}");

      return null;
    }
  } catch (e) {
    print("errorr >>>>>>>>>>>>>>>>>> $e");
    log("errorr >>>>>>>>>>>>>>>>>> $e");
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
  return null;
}

Future<void> saveHinduSanmelanFormData(BuildContext context, Map<String, dynamic> inputJson, bool showLoader) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print(urlSaveHinduSanmelanForm);
  print(jsonEncode(inputJson));

  var response = await http.post(
    Uri.parse(urlSaveHinduSanmelanForm),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response: ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "200" || responseData["Status"].toString() == "Success") {
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      return;
    }
    Statics.showToast(Statics.getLabel('errorOccurred'));
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
  }
}

Future<bool> saveSajjanAnyaFromSearch(BuildContext context, Map<String, dynamic> inputJson, {bool showLoader = true}) async {
  try {
    bool? connected = await isInternetConnected();
    if (connected != true) {
      return false;
    }
    if (showLoader) showLoaderDialog(context);
    Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

    print(urlSavevisheshfromannya);
    print(jsonEncode(inputJson));

    var response = await http.post(
      Uri.parse(urlSavevisheshfromannya),
      headers: jHeaders,
      body: jsonEncode(inputJson), // ✅ Encode here
    );

    print("Response: ${response.body}");
    print("response.statusCode: ${response.statusCode}");

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData["Status"].toString() == "200" || responseData["Status"].toString() == "Success") {
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        return true;
      }
      Statics.showToast(Statics.getLabel('errorOccurred'));
      return false;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      Statics.showToast(Statics.getLabel('errorOccurred'));
      return false;
    }
  } catch (e) {
    print("error occured >>>errorOccurred>>> $e");
    return false;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
    return false;
  }
}

Future<HinduSanmelanModel?> searchSajjanAnyaForVisheshMukhyaFun(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (context != null) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(urlSearchvisheshfromannya);

  try {
    var response = await http.post(Uri.parse(urlSearchvisheshfromannya), headers: jHeaders, body: jsonEncode(inputJson));

    if (context != null) Navigator.of(context, rootNavigator: true).pop();

    log("searchSajjanAnyaForVisheshMukhyaFun >>>>>>>>>>>>>>>>> ${(jsonEncode(jsonDecode(response.body)))}");
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["Status"] == "Success" || data["Status"] == "200") {
        return HinduSanmelanModel.fromJson(data); // ✅ return karna zaroori hai
      }
      return null; // ✅ error case
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<HinduSanmelanReportModel?> getHinduSanmelanReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(urlHinduSanmelanReport);
  try {
    var response = await http.post(Uri.parse(urlHinduSanmelanReport), headers: jHeaders, body: jsonEncode(inputJson));

    Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      HinduSanmelanReportModel model = HinduSanmelanReportModel.fromJson(data);
      log("getHinduSanmelanReportData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  }
}

Future<VastiSarvekshanRespModel?> getVastiSarvekshanDataDump(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  log(urlVastiSarvekshanDataDump);
  try {
    var response = await http.post(Uri.parse(urlVastiSarvekshanDataDump), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      VastiSarvekshanRespModel model = VastiSarvekshanRespModel.fromJson(data);
      log("getVastiSarvekshanDataDump >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<GeoUnitMasterBAL>?> getGeoUnitMasterDataForVistar(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  if (context != null) showLoaderDialog(context);
  log(urlGetGeoUnitForVistarApi);
  log(jsonEncode(inputJson));

  try {
    final response = await http.post(
      Uri.parse(urlGetGeoUnitForVistarApi),
      headers: {'Content-Type': 'application/json', 'Accept': '*/*'},
      body: jsonEncode(inputJson),
    );

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    if (data["Status"] != "200" && data["Status"] != "Success") return null;

    return (data['GeoUnitListforAbhiyaan'] as List? ?? []).map((e) => GeoUnitMasterBAL.fromJson(e)).toList();
  } catch (e) {
    log("getGeoUnitMasterDataForVistar exception: $e");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<String?> saveHinduSanmelanImageData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlSaveHinduSanmelanFiles),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response saveHinduSanmelanImageData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    return responseData["Message"].toString();
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> deleteHinduSanmelanImageData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(urlDeleteHinduSanmelanFiles),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response deleteHinduSanmelanImageData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success") {
      return true;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<List<SadbhavKendraMasterdata>?> GetSadbhavKendraListData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetAllSadbhavKendra);
  try {
    var response = await http.post(Uri.parse(urlGetAllSadbhavKendra), headers: jHeaders, body: jsonEncode(inputJson));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakListData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.masterdata; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> GetAllSadbhavBaithakListData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetAllSadbhavBaithak);
  try {
    var response = await http.post(Uri.parse(urlGetAllSadbhavBaithak), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakByIdData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> GetSadbhavBaithakListByKendraIdData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetSadbhavKendraById);
  try {
    var response = await http.post(Uri.parse(urlGetSadbhavKendraById), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakByIdData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> CheckKendraExistsData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCheckKendraExists);

  var response = await http.post(
    Uri.parse(urlCheckKendraExists),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(response.body);

    SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
    log("CheckBaithakExistsData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

    return model;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> CreateUpdateSadbhavKendraData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCreateUpdateSadbhavKendra);

  var response = await http.post(
    Uri.parse(urlCreateUpdateSadbhavKendra),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response CreateUpdateSadbhavBaithakData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "404") {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> CreateBaithakData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCreateBaithak);

  var response = await http.post(
    Uri.parse(urlCreateBaithak),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response CreateBaithakData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "404" || responseData["Status"] == null) {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> DeleteSadbhavBaithakData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlDeleteSadbhavBaithak);

  var response = await http.post(
    Uri.parse(urlDeleteSadbhavBaithak),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response DeleteSadbhavBaithakData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<List<ReportData>?> SadbhavBaithakReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSadbhavBaithakReport);
  try {
    var response = await http.post(Uri.parse(urlSadbhavBaithakReport), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavBaithakReportModel model = SadbhavBaithakReportModel.fromJson(data);
      log("SadbhavBaithakReportData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.data; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavBaithakVruttaRespModel?> GetSadbhavBaithakVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetSadbhavBaithakVrutta);

  var response = await http.post(
    Uri.parse(urlGetSadbhavBaithakVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  log("Response GetSadbhavBaithakVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);

    SadbhavBaithakVruttaRespModel model = SadbhavBaithakVruttaRespModel.fromJson(responseData);
    // log("GetSadbhavBaithakVruttaData >>>>>>>>>>>>>>>>> ${(jsonEncode(responseData))}");

    return model;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<List<Bhaitakdata>?> SaveSadbhavBaithakVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSaveSadbhavBaithakVrutta);

  var response = await http.post(
    Uri.parse(urlSaveSadbhavBaithakVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response SaveSadbhavBaithakVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return SadbhavKendraRespModel.fromJson(responseData).bhaitakdata;
    }
    if (responseData["Status"].toString() == "404") {
      Statics.showToast(Statics.getLabel('baithakDateValidation'));
    }
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<List<SadbhavKendraMasterdata>?> GetPramukhJanListData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetAllPramukhJan);
  try {
    var response = await http.post(Uri.parse(urlGetAllPramukhJan), headers: jHeaders, body: jsonEncode(inputJson));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakListData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.masterdata; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> GetAllPramukhJanKaryakramListData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetAllPramukhJanKaryakram);
  try {
    var response = await http.post(Uri.parse(urlGetAllPramukhJanKaryakram), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakByIdData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> GetPramukhJanListByIdData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetPramukhJanById);
  try {
    var response = await http.post(Uri.parse(urlGetPramukhJanById), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
      log("GetSadbhavBaithakByIdData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavKendraRespModel?> CheckPramukhJanExistsData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCheckPramukhJanExists);

  var response = await http.post(
    Uri.parse(urlCheckPramukhJanExists),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(response.body);

    SadbhavKendraRespModel model = SadbhavKendraRespModel.fromJson(data);
    log("CheckBaithakExistsData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

    return model;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> CreateUpdatePramukhJanData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCreateUpdatePramukhJan);

  var response = await http.post(
    Uri.parse(urlCreateUpdatePramukhJan),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response CreateUpdatePramukhJanData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "404") {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> CreatePramukhJanData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCreatePramukhJan);

  var response = await http.post(
    Uri.parse(urlCreatePramukhJan),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response CreatePramukhJanData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "404" || responseData["Status"] == null) {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> DeletePramukhJanData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlDeletePramukhJan);

  var response = await http.post(
    Uri.parse(urlDeletePramukhJan),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response DeletePramukhJanData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<List<ReportData>?> PramukhJanReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlPramukhJanReport);
  try {
    var response = await http.post(Uri.parse(urlPramukhJanReport), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      SadbhavBaithakReportModel model = SadbhavBaithakReportModel.fromJson(data);
      log("PramukhJanReportData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.data; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<SadbhavBaithakVruttaRespModel?> GetPramukhJanVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetPramukhJanVrutta);

  var response = await http.post(
    Uri.parse(urlGetPramukhJanVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  log("Response GetPramukhJanVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);

    SadbhavBaithakVruttaRespModel model = SadbhavBaithakVruttaRespModel.fromJson(responseData);
    // log("GetSadbhavBaithakVruttaData >>>>>>>>>>>>>>>>> ${(jsonEncode(responseData))}");

    return model;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<List<Bhaitakdata>?> SavePramukhJanVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSavePramukhJanVrutta);

  var response = await http.post(
    Uri.parse(urlSavePramukhJanVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response SavePramukhJanVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return SadbhavKendraRespModel.fromJson(responseData).bhaitakdata;
    }
    if (responseData["Status"].toString() == "404") {
      Statics.showToast(Statics.getLabel('baithakDateValidation'));
    }
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<List<YuvaSangamData>?> GetYuvaSangamListData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetAllYuvaSangam);
  try {
    var response = await http.post(Uri.parse(urlGetAllYuvaSangam), headers: jHeaders, body: jsonEncode(inputJson));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      YuvaSangamRespModel model = YuvaSangamRespModel.fromJson(data);
      log("GetSadbhavBaithakListData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.dataa; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    print("Exception: $e");
    return null;
  } finally {
    if (showLoader) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<YuvaVruttadata?> GetYuvaSangamVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetYuvaSangamVrutta);

  var response = await http.post(
    Uri.parse(urlGetYuvaSangamVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  log("Response GetYuvaSangamVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);

    YuvaSangamVruttaRespModel model = YuvaSangamVruttaRespModel.fromJson(responseData);
    // log("GetSadbhavBaithakVruttaData >>>>>>>>>>>>>>>>> ${(jsonEncode(responseData))}");

    return model.vruttadata;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> DeleteYuvaSangamData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlDeleteYuvaSangamJan);

  var response = await http.post(
    Uri.parse(urlDeleteYuvaSangamJan),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response DeleteSadbhavBaithakData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<List<Bhaitakdata>?> SaveYuvaSangamVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSaveYuvaSangamVrutta);

  var response = await http.post(
    Uri.parse(urlSaveYuvaSangamVrutta),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response SaveSadbhavBaithakVruttaData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      return SadbhavKendraRespModel.fromJson(responseData).bhaitakdata;
    }
    if (responseData["Status"].toString() == "404") {
      Statics.showToast(Statics.getLabel('baithakDateValidation'));
    }
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return null;
  }
}

Future<bool> CreateYuvaSangamData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlCreateUpdateYuvaSangam);

  var response = await http.post(
    Uri.parse(urlCreateUpdateYuvaSangam),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response CreateYuvaSangamData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "409") {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<bool> UpdateYuvaSangamDateData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return false;
  }
  if (showLoader) showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlEditYuvaSangamDate);

  var response = await http.post(
    Uri.parse(urlEditYuvaSangamDate),
    headers: jHeaders,
    body: jsonEncode(inputJson), // ✅ Encode here
  );

  print("Response UpdateYuvaSangamDateData >>>>>>>>>>>> ${response.body}");
  print("response.statusCode: ${response.statusCode}");

  if (showLoader) Navigator.of(context, rootNavigator: true).pop();

  if (response.statusCode == 200) {
    // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    final responseData = json.decode(response.body);
    if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
      return true;
    } else if (responseData["Status"].toString() == "409" || responseData["Status"] == null) {
      Statics.showToast(Statics.getLabel("dataAlreadyExists"));
      return false;
    }
    return false;
  } else {
    print("Error: ${response.statusCode} - ${response.body}");
    Statics.showToast(Statics.getLabel('errorOccurred'));
    return false;
  }
}

Future<List<Yuvrpt>?> YuvaSangamReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlYuvaSangamReport);
  try {
    var response = await http.post(Uri.parse(urlYuvaSangamReport), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      YuvaSangamReportRespModel model = YuvaSangamReportRespModel.fromJson(data);
      log("YuvaSangamReportData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.yuvrpt; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<GeoUnitMasterBAL>?> getGeoShaakhaaForReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGeoShaakhaaForReport);
  try {
    var response = await http.post(Uri.parse(urlGeoShaakhaaForReport), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      List<GeoUnitMasterBAL>? geoUnitList = [];

      log(jsonEncode(data));

      if (data["Status"] == "Success") {
        data["geodata"].forEach((data) {
          var info = GeoUnitMasterBAL(
            data['GeoUnitID'],
            data['PraantID'],
            data['LevelID'],
            data['isnew'] ?? 0,
            data['anya'] ?? 0,
            data['name'],
            data['fullName'],
            data['levelName'],
            data['geoUnitName'],
            data['DisplaySequence'],
            data['HasGraaminKshetra'] == 1,
            data['ParentKshetraID'],
            data['ParentPraantID'],
            data['ParentMahaanagarID'],
            data['ParentVibhaagID'],
            data['ParentBhaagID'],
            data['ParentNagarID'],
            data['ParentShaharID'],
            data['ParentMandalID'],
            data['ParentVastiID'],
            data['ParentGraamID'],
            data['ParentUpaNagarID'],
            data['issankalpit'],
            data['canEdit'],
            data['GeoUnitNameEnglish'],
            data['GeoUnitNameMarathi'],
            data['GeoUnitNameHindi'],
          );
          geoUnitList.add(info);
        });
        return geoUnitList;
      }
      Statics.showToast(Statics.getLabel('errorOccurred'));

      return null;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      Statics.showToast(Statics.getLabel('errorOccurred'));
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<ShaakhaaVistaarReport?> getShaakhaaSaptahReportData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlShaakhaaVistarReport);
  try {
    var response = await http.post(Uri.parse(urlShaakhaaVistarReport), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      ShaakhaaVistarReportRespModel model = ShaakhaaVistarReportRespModel.fromJson(data);
      log("ShaakhaaVistarReportRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.vruttadata; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

// Future<List<ShaakhaaList>?> getShaakhaaSaptahListData(BuildContext context, Map<String, dynamic> inputJson) async {
//   bool? connected = await isInternetConnected();
//   log(inputJson["GeoUnitID"].toString());
//   if (connected != true) {
//     // No internet — serve whatever we already have locally
//     //ParentMahanagarID = ? OR ParentVibhaagID = ? OR
//
//     if (Statics.levelId > 7 && Statics.levelId != 13) return null;
//
//     log("No internet — falling back to local ShaakhaListMaster data");
//     return await DatabaseHelper.getAllOfflineData<ShaakhaaList>(
//       tableName: 'VistarShaakhaListMaster',
//       fromMap: ShaakhaaList.fromJson,
//       where: inputJson["GeoUnitID"] == 0
//           ? null
//           : '''
//           ParentBhaagID = ? OR ParentNagarID = ? OR ParentUpaNagarID = ?
//           OR ParentMandalID = ? OR ParentGraamID = ? OR ParentVastiID = ? OR ? IS NULL
//       ''',
//       whereArgs: inputJson["GeoUnitID"] == 0 ? null : List.filled(7, inputJson["GeoUnitID"]),
//     );
//   }
//   showLoaderDialog(context);
//   Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
//
//   print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
//   log(urlGetShaakhaaVistarList);
//   try {
//     var response = await http.post(Uri.parse(urlGetShaakhaaVistarList), headers: jHeaders, body: jsonEncode(inputJson));
//
//     // Navigator.of(context, rootNavigator: true).pop();
//
//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = jsonDecode(response.body);
//
//       ShaakhaaVistarListRespModel model = ShaakhaaVistarListRespModel.fromJson(data);
//       log("ShaakhaaVistarListRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
//
//       return model.shaakhaaList ?? []; // ✅ return karna zaroori hai
//     } else {
//       print("Error: ${response.statusCode} - ${response.body}");
//
//       if (Statics.levelId > 7 && Statics.levelId != 13) return null;
//       // API call failed even though internet is available (server error, etc.)
//       // Fall back to local cache too, rather than showing nothing
//       log("API call failed with status ${response.statusCode} — falling back to local data");
//       return await DatabaseHelper.getAllOfflineData<ShaakhaaList>(
//         tableName: 'VistarShaakhaListMaster',
//         fromMap: ShaakhaaList.fromJson,
//         where: inputJson["GeoUnitID"] == 0
//             ? null
//             : '''
//           ParentBhaagID = ? OR ParentNagarID = ? OR ParentUpaNagarID = ?
//           OR ParentMandalID = ? OR ParentGraamID = ? OR ParentVastiID = ? OR ? IS NULL
//       ''',
//         whereArgs: inputJson["GeoUnitID"] == 0 ? null : List.filled(7, inputJson["GeoUnitID"]),
//       );
//     }
//   } catch (e) {
//     // Navigator.of(context, rootNavigator: true).pop();
//     print("Exception: $e");
//     return null;
//   } finally {
//     Navigator.of(context, rootNavigator: true).pop();
//   }
// }

Future<List<ShaakhaaList>?> getShaakhaaSaptahListData(BuildContext context, Map<String, dynamic> inputJson) async {
  final geo = inputJson["GeoUnitID"];

  final where = geo == 0
      ? null
      : '''
        ParentBhaagID = ? OR ParentNagarID = ? OR ParentUpaNagarID = ?
        OR ParentMandalID = ? OR ParentGraamID = ? OR ParentVastiID = ? OR ? IS NULL
      ''';
  final whereArgs = geo == 0 ? null : List.filled(7, geo);

  return await OfflineDataApiRepo.getList<ShaakhaaList>(
    url: urlGetShaakhaaVistarList,
    body: inputJson,
    context: context,
    // shows/pops loader
    parse: (json) => ShaakhaaVistarListRespModel.fromJson(json).shaakhaaList ?? [],
    fromLocal: () async {
      final results = await Future.wait([
        DatabaseHelper.getAllOfflineData<ShaakhaaList>(
          tableName: 'VistarShaakhaListMaster',
          fromMap: ShaakhaaList.fromJson,
          where: where,
          whereArgs: whereArgs,
        ),
        DatabaseHelper.getAllOfflineData<ShaakhaaList>(
          tableName: 'ShaakhaListMaster',
          fromMap: ShaakhaaList.fromJson,
          where: where,
          whereArgs: whereArgs,
        ),
      ]);
      return [...results[0], ...results[1]];
    },
  );
}

Future<VistaarVrutta?> getShaakhaaSaptahVruttaData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();

  if (connected != true) {
    log("No internet");
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlGetShaakhaaVistarVrutta);
  try {
    var response = await http.post(Uri.parse(urlGetShaakhaaVistarVrutta), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      ShaakhaaVistarVruttaRespModel model = ShaakhaaVistarVruttaRespModel.fromJson(data);
      log("ShaakhaaVistarVruttaRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.vrutta; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<Map<String, dynamic>?> saveShaakhaaSaptahVruttaData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSaveShaakhaaVistarVrutta);
  try {
    var response = await http.post(Uri.parse(urlSaveShaakhaaVistarVrutta), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      log("ShaakhaaVistarReportRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return data; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<ShakhaaVistarDetail?> getShaakhaaSaptahByIdData(BuildContext context, String? pkId, String? userid) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode({"ShaakhaaID": pkId, "AppUserID": userid})}");
  log(urlGetShaakhaaVistarById);
  try {
    var response = await http.post(Uri.parse(urlGetShaakhaaVistarById), headers: jHeaders, body: jsonEncode({"ShaakhaaID": pkId, "AppUserID": userid}));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      ShaakhaaVistarDetailRespModel model = ShaakhaaVistarDetailRespModel.fromJson(data);
      log("getShaakhaaSaptahByIdData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      return model.obj; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<String?> addNewShaakhaaVistarData(BuildContext context, Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    return null;
  }
  // showLoaderDialog(context);
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSaveShakhaaVistar);
  try {
    var response = await http.post(Uri.parse(urlSaveShakhaaVistar), headers: jHeaders, body: jsonEncode(inputJson));

    // Navigator.of(context, rootNavigator: true).pop();

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      log("ShaakhaaVistarReportRespModel >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");

      if (data["Status"] == "409") {
        Statics.showErrorDialog(context, Statics.getLabel('dataAlreadyExists'));
        return null;
      }

      return data["Status"]; // ✅ return karna zaroori hai
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null; // ✅ error case
    }
  } catch (e) {
    // Navigator.of(context, rootNavigator: true).pop();
    print("Exception: $e");
    return null;
  } finally {
    // Navigator.of(context, rootNavigator: true).pop();
  }
}

//Main Shakha/Milan Vrutta Report Apis
Future<ShakhaaDailyWeeklyResponse?> fetchShaakhaaDaily(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRShaakhaaDaily);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRShaakhaaDaily), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      ShakhaaDailyWeeklyResponse model = ShakhaaDailyWeeklyResponse.fromJson(data);
      log("fetchShaakhaaDaily >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<ShakhaaDailyWeeklyResponse?> fetchShaakhaaWeekly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRShaakhaaWeekly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRShaakhaaWeekly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      ShakhaaDailyWeeklyResponse model = ShakhaaDailyWeeklyResponse.fromJson(data);
      log("fetchShaakhaaWeekly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<ShaakhaaMonthlyResponse?> fetchShaakhaaMonthly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRShaakhaaMonthly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRShaakhaaMonthly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      ShaakhaaMonthlyResponse model = ShaakhaaMonthlyResponse.fromJson(data);
      log("fetchShaakhaaMonthly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<ShaakhaaMultiMonthlyResponse?> fetchShaakhaaMultiMonthly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRShaakhaaMultiMonthly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRShaakhaaMultiMonthly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      ShaakhaaMultiMonthlyResponse model = ShaakhaaMultiMonthlyResponse.fromJson(data);
      log("fetchShaakhaaMultiMonthly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<AllDailyResponse?> fetchAllDaily(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRAllDaily);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRAllDaily), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      AllDailyResponse model = AllDailyResponse.fromJson(data);
      log("fetchAllDaily >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<AllWeeklyResponse?> fetchAllWeekly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRAllWeekly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRAllWeekly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      AllWeeklyResponse model = AllWeeklyResponse.fromJson(data);
      log("fetchAllWeekly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<AllMonthlyResponse?> fetchAllMonthly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRAllMonthly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRAllMonthly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      AllMonthlyResponse model = AllMonthlyResponse.fromJson(data);
      log("fetchAllMonthly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<AllMultiMonthlyResponse?> fetchAllMultiMonthly(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRAllMultiMonthly);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRAllMultiMonthly), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      AllMultiMonthlyResponse model = AllMultiMonthlyResponse.fromJson(data);
      log("fetchShaakhaaMultiMonthly >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<KaryakramResponse?> fetchKaryakram(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRKaryakramRanking);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRKaryakramRanking), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      KaryakramResponse model = KaryakramResponse.fromJson(data);
      log("fetchKaryakram >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<MylvlResponse?> fetchMyShakhaaRanking(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  log(urlSVRMyShaakhaaRanking);
  try {
    var response = await http.post(Uri.parse(urlSVRMyShaakhaaRanking), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      MylvlResponse model = MylvlResponse.fromJson(data);
      log("fetchMyShakhaaRanking >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<TulnatmakResponse?> fetchTulnatmak(Map<String, dynamic> inputJson) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSVRTulnatmak);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSVRTulnatmak), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      TulnatmakResponse model = TulnatmakResponse.fromJson(data);
      log("fetchTulnatmak >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {}
}

Future<List<DataDetails>?> refreshHomeScreenNamesData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlHomeScreenNames);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlHomeScreenNames), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      HomeScreenNamesRespModel model = HomeScreenNamesRespModel.fromJson(data);
      log("fetchTulnatmak >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model.data;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<DataDetails>?> shaktiHomeScreenNamesData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlShaktiHomeScreenNames);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlShaktiHomeScreenNames), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      HomeScreenNamesRespModel model = HomeScreenNamesRespModel.fromJson(data);
      log("shaktiHomeScreenNamesData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model.data;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<DataDetails>?> homeShaakhaaReportNamesData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlHomeShaakhaaVruttaNames);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlHomeShaakhaaVruttaNames), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      HomeShaakhaaReportNamesRespModel model = HomeShaakhaaReportNamesRespModel.fromJson(data);
      log("homeShaakhaaReportNamesData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model.data;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<List<SwayamsevakNewData>?> searchSwayamsevakNewData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlSearchSwayamsevakNew);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlSearchSwayamsevakNew), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      SearchSwyamsevakNewModel model = SearchSwyamsevakNewModel.fromJson(data);
      log("searchSwayamsevakNewData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model.data;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<BulkExcelSajjanAnyaRespModel?> bulkExcelUploadSajjanAnyaData(Map<String, dynamic> inputJson, {BuildContext? context}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;
  if (context != null) showLoaderDialog(context);

  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  log(urlBulkExcelUploadSajjanAnya);
  print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
  try {
    var response = await http.post(Uri.parse(urlBulkExcelUploadSajjanAnya), headers: jHeaders, body: jsonEncode(inputJson));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      BulkExcelSajjanAnyaRespModel model = BulkExcelSajjanAnyaRespModel.fromJson(data);
      log("bulkExcelUploadSajjanAnyaData >>>>>>>>>>>>>>>>> ${(jsonEncode(data))}");
      return model;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return null;
    }
  } catch (e, stack) {
    print("Exception: $e \n$stack");
    return null;
  } finally {
    if (context != null) Navigator.of(context, rootNavigator: true).pop();
  }
}
/////////////////////////////////////////////////////////////////////////////

// Future<List<Bhaitakdata>?> SavePramukhJanVruttaData({required BuildContext context, required Map<String, dynamic> inputJson, bool showLoader = false}) async {
//   if (showLoader) showLoaderDialog(context);
//   Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
//
//   print("req >>>>>>>>>>>> ${jsonEncode(inputJson)}");
//   log(urlSavePramukhJanVrutta);
//
//   var response = await http.post(
//     Uri.parse(urlSavePramukhJanVrutta),
//     headers: jHeaders,
//     body: jsonEncode(inputJson), // ✅ Encode here
//   );
//
//   print("Response SavePramukhJanVruttaData >>>>>>>>>>>> ${response.body}");
//   print("response.statusCode: ${response.statusCode}");
//
//   if (showLoader) Navigator.of(context, rootNavigator: true).pop();
//
//   if (response.statusCode == 200) {
//     // Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
//     final responseData = json.decode(response.body);
//     if (responseData["Status"].toString() == "Success" || responseData["Status"].toString() == "200") {
//       return SadbhavKendraRespModel.fromJson(responseData).bhaitakdata;
//     }
//     if (responseData["Status"].toString() == "404") {
//       Statics.showToast(Statics.getLabel('baithakDateValidation'));
//     }
//     Statics.showToast(Statics.getLabel('errorOccurred'));
//     return null;
//   } else {
//     print("Error: ${response.statusCode} - ${response.body}");
//     Statics.showToast(Statics.getLabel('errorOccurred'));
//     return null;
//   }
// }

//
Widget createWidgetFromString(BuildContext context, String label, double width, double height, Alignment alignment, {bool isTotalRow = false}) {
  return Container(
    child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
    width: width,
    height: 90,
    padding: EdgeInsets.fromLTRB(5, 0, 0, 0),
    alignment: alignment,
    color: (isTotalRow ? Theme.of(context).colorScheme.secondary.withOpacity(0.1) : Colors.white),
  );
}

Widget createWidgetFromIcon(BuildContext context, IconData? iconData, double width, double height, Alignment alignment, {bool isTotalRow = false}) {
  return Container(
    child: Icon(iconData, color: Colors.purple),
    width: width,
    height: height,
    padding: EdgeInsets.fromLTRB(5, 0, 0, 0),
    alignment: alignment,
    color: (isTotalRow ? Theme.of(context).colorScheme.secondary.withOpacity(0.1) : Colors.white),
  );
}

class MenuItem {
  String menuVal;
  IconData iconVal;
  String menuKey;

  MenuItem(this.menuVal, this.iconVal, this.menuKey);
}

class ScreenArguments {
  int itemID;
  String viewType;

  ScreenArguments(this.itemID, this.viewType);
}

class ScreenArgumentsNew {
  final int itemID;
  final String viewType;
  final String? name;
  final String? email;
  final String? mobile;
  final int? tabNo;
  final dynamic val;

  ScreenArgumentsNew(this.itemID, this.viewType, {this.name, this.email, this.mobile, this.tabNo, this.val});
}

class ScreenArgumentsForSoochi {
  String itemID;
  String viewType;

  ScreenArgumentsForSoochi(this.itemID, this.viewType);
}

class ScreenArgumentsSwayamsevakTransfer {
  String swTransferID;
  String swID;
  String viewType;

  ScreenArgumentsSwayamsevakTransfer(this.swTransferID, this.swID, this.viewType);
}

class ScreenArguments2 {
  String? swayamsevakID;
  String? viewType;
  var onSaveDetails;
  String? daayitvaForID;
  String? daayitvaForCode;
  String? dataID;
  dynamic val;

  ScreenArguments2(this.swayamsevakID, this.viewType, this.onSaveDetails, this.daayitvaForID, this.daayitvaForCode, this.dataID, {this.val});
}

class ArgIdVal {
  int itemID;
  String itemVal;

  ArgIdVal(this.itemID, this.itemVal);
}

class cLatLong {
  int shaakhaID;
  String shaakhaaName;
  String description;
  LatLng latlng;

  cLatLong(this.shaakhaID, this.shaakhaaName, this.description, this.latlng);
}

class DownloadSewawastiResponse {
  final String status;
  final String message;
  final List<Edata> elist;

  DownloadSewawastiResponse(this.status, this.message, this.elist);
}

class Edata {
  final String mahanagar;
  final String vibhag;
  final String bhag;
  final String nagar;
  final String vasti;
  final String upnagar;
  final String mandal;
  final String gram;
  final String createdname;
  final String sewaVastiName;
  final String population;
  final String remark;
  final String garaj;

  Edata({
    required this.mahanagar,
    required this.vibhag,
    required this.bhag,
    required this.nagar,
    required this.vasti,
    required this.upnagar,
    required this.mandal,
    required this.gram,
    required this.createdname,
    required this.sewaVastiName,
    required this.population,
    required this.remark,
    required this.garaj,
  });

  factory Edata.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '-';
    return Edata(
      mahanagar: s(json['mahanagar'] ?? json['Mahanagar']),
      vibhag: s(json['vibhag'] ?? json['Vibhag']),
      bhag: s(json['bhag'] ?? json['Bhag']),
      nagar: s(json['nagar'] ?? json['Nagar']),
      vasti: s(json['vasti'] ?? json['Vasti']),
      upnagar: s(json['upnagar'] ?? json['Upnagar'] ?? json['upnagarUpkhanda']),
      mandal: s(json['mandal'] ?? json['Mandal']),
      gram: s(json['gram'] ?? json['Gram'] ?? json['graam'] ?? json['Graam']),
      createdname: s(json['createdname'] ?? json['CreatedName']),
      sewaVastiName: s(json['SewaVastiName'] ?? json['sewaVastiName']),
      population: s(json['Population'] ?? json['population']),
      remark: s(json['Remark'] ?? json['remark']),
      garaj: s(json['garaj'] ?? json['Garaj']),
    );
  }
}

List<int> defColors = [
  0xff641E16,
  0xffFF0000,
  0xff154360,
  0xff8670bf,
  0xfff74215,
  0xff0E6251,
  0xff7D6608,
  0xff2d8616,
  0xff6E2C00,
  0xff145A32,
  0xffeaf30b,
  0xff333344,
  0xfffbffa2,
  0xffb31fb9,
  0xff0aff00,
  0xff512E5F,
  0xff5f0000,
  0xff442222,
  0xfff31047,
  0xff109151,
  0xffffd600,
  0xffbf8670,
  0xff808080,
  0xffFF0000,
  0xff808000,
  0xff00FFFF,
  0xff008080,
  0xffFF00FF,
  0xff800080,
  0xff4682B4,
  0xff191970,
  0xffBC8F8F,
  0xffD2691E,
  0xffA0522D,
];

LatLng? parseCoordinates(String? lat, String? lng) {
  final latVal = double.tryParse((lat ?? '').trim());
  final lngVal = double.tryParse((lng ?? '').trim());
  if (latVal == null || lngVal == null || (latVal == 0 && lngVal == 0)) {
    return null;
  }
  return LatLng(latVal, lngVal);
}

Future<void> openGoogleMapsDirections({
  required String? lat,
  required String? lng,
}) async {
  final coords = parseCoordinates(lat, lng);
  if (coords == null) {
    showToast(getLabel('unableToCompleteProcess'));
    return;
  }
  final uri = Uri.parse(
    'https://www.google.com/maps?saddr=My+Location&daddr=${coords.latitude},${coords.longitude}',
  );
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  } catch (e) {
    log('Error launching Google Maps: $e');
    showToast(getLabel('unableToCompleteProcess'));
  }
}

Future<CheckMobileNoExistsRespModel?> checkMobileNoExists({
  required String mobileNo,
  int? geoId,
}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) {
    showToast(getLabel('internetNotConnected'));
    return null;
  }

  final Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  final Map<String, dynamic> body = {
    "AppUserID": int.tryParse(userDetails["userID"]?.toString() ?? "0") ?? 0,
    "mobilno": mobileNo.trim(),
    "geoid": geoId,
  };

  log("checkMobileNoExists req: ${jsonEncode(body)}");
  try {
    final response = await http.post(
      Uri.parse(urlCheckMobileNoExists),
      headers: jHeaders,
      body: jsonEncode(body),
    );
    log("checkMobileNoExists status=${response.statusCode} body=${response.body}");
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return CheckMobileNoExistsRespModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return CheckMobileNoExistsRespModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    }
    showToast(getLabel('unableToCompleteProcess'));
    return null;
  } catch (e, st) {
    log("checkMobileNoExists error: $e", error: e, stackTrace: st);
    showToast(getLabel('unableToCompleteProcess'));
    return null;
  }
}

Future<SwayamsevakNivasSthanCountModel?> getSwayamsevakNivasSthanCount({
  required int appUserID,
  int? targetGeoUnitID,
}) async {
  bool? connected = await isInternetConnected();
  if (connected != true) return null;

  final Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};
  final Map<String, dynamic> body = {
    "AppUserID": appUserID,
    "TargetGeoUnitID": targetGeoUnitID,
  };

  log("getSwayamsevakNivasSthanCount url=$urlSwayamsevakNivasSthanCount req=${jsonEncode(body)}");
  try {
    final response = await http.post(
      Uri.parse(urlSwayamsevakNivasSthanCount),
      headers: jHeaders,
      body: jsonEncode(body),
    );
    log("getSwayamsevakNivasSthanCount status=${response.statusCode} body=${response.body}");
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return SwayamsevakNivasSthanCountModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return SwayamsevakNivasSthanCountModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    }
    return null;
  } catch (e, st) {
    log("getSwayamsevakNivasSthanCount error: $e", error: e, stackTrace: st);
    return null;
  }
}
