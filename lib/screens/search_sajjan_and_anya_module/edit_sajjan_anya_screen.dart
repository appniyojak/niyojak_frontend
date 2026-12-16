import 'dart:convert';
import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../helpers/static_data.dart' as Statics;
import '../../../models/response_model/bulk_excel_sajjan_anya_resp_model.dart';
import '../../../models/response_model/dropdown_level_responsemodel.dart';
import '../../../models/response_model/get_vasti_data_by_id_model.dart';
import '../../../models/response_model/vasti_sarvekshan_dropdown_model.dart';
import '../../../models/response_model/vasti_up_data_model.dart';
import '../../../utils/globals.dart';
import '../../widgets/contact_picker_button.dart';

class EditSajjanAnyaScreen extends StatefulWidget {
  static const routeName = '/edit-sajjan-anya-data-screen';

  const EditSajjanAnyaScreen({super.key});

  @override
  State<EditSajjanAnyaScreen> createState() => _EditSajjanAnyaScreenState();
}

class _EditSajjanAnyaScreenState extends State<EditSajjanAnyaScreen> {
  List<Vastisarsajjanshakti> sajjanShaktiDataList = [];

  Vastisarsajjanshakti? _sajjan;
  VastisarAnyaprabhavilokam? _anya;

  bool _isLoading = true;

  bool _isViewOnly = false;

  bool _isFirstCall = true;
  Map<String, dynamic>? args;

  // All your variables here
  int? sajjanShaktiShreniId;
  String? sajjanShaktiShreniName;
  int? sajjanShaktiShreniEditId;
  Masterdata? sajjanShaktiShreniEditDataId;

  int? sajjanShaktiSamparkStithiId;
  String? sajjanShaktiSamparkStithiName;
  int? sajjanShaktiSamparkStithiEditId;
  Masterdata? sajjanShaktiSamparkStithiEditDataId;

  int? sajjanShaktiPrabhavKeshtraId;
  String? sajjanShaktiPrabhavKeshtraName;
  int? sajjanShaktiPrabhavKeshtraEditId;
  Masterdata? sajjanShaktiPrabhavKeshtraEditDataId;

  int? isFemale = 0;

  int? sajjanShaktiVisheshId;
  String? sajjanShaktiVisheshName;
  int? sajjanShaktiVisheshEditId;
  Masterdata? sajjanShaktiVisheshEditDataId;

  TextEditingController sajjanShaktiNameController = TextEditingController();
  TextEditingController sajjanShaktiAddressController = TextEditingController();
  TextEditingController sajjanShaktiPhoneController = TextEditingController();
  TextEditingController sajjanShaktiContactPersonNameController = TextEditingController();
  TextEditingController sajjanShaktiContactPersonDoorbhashController = TextEditingController();
  TextEditingController sajjanShaktiSansthecheNaavController = TextEditingController();
  TextEditingController sajjanShaktiSansthKuthalyaPadavarController = TextEditingController();
  TextEditingController sajjanShaktiAnyaShreniNameController = TextEditingController();
  TextEditingController sajjanShaktiAnyaVisheshNameController = TextEditingController();

  VastisarvekshanDropDownDataModel? vastisarvekshanDropDownDataModel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => initData());
  }

  Future<void> initData() async {
    DropDownModel dm = await MyAppGlobals.getLevelLDB();

    setState(() {
      userLevelId = dm.levelID;
      userGeoUnitId = dm.geoUnitID;
      ddm = dm;
    });

    await fetchVastiSurveyDropdownData();

    if (args != null && args!["sajjanAnyaModel"] != null)
      setFormData(args!["sajjanAnyaModel"], sajjanShaktiType ?? 1);
    else if (args != null && args!["id"] != null) _getSajjanAnyaData(args!["id"], sajjanShaktiType ?? 1);
  }

  _getSajjanAnyaData(int? id, int type) async {
    setState(() {
      _isLoading = true;
    });
    final _inputData = {
      "cuserid": Statics.userDetails["userID"],
      "sajjanAnyaId": id,
      "sajjanAnyaType": type,
    };
    final data = await Statics.getSajjanAnyaByID(_inputData);
    if (data != null && (data.sajjan != null || data.annya != null)) setFormData(type == 1 ? data.sajjan!.toJson() : data.annya!.toJson(), type);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall == true) {
      args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      sajjanShaktiType = int.tryParse((args?["sajjanAnyaType"] ?? 0).toString()) ?? 1;
      _isViewOnly = args?["viewType"] == "ViewMenu";

      if (args != null && args!["sajjanAnyaModel"] != null) setFormData(args!["sajjanAnyaModel"], sajjanShaktiType ?? 1);

      // _getVruttaList();
    }
    _isFirstCall = false;
  }

  setFormData(Map<String, dynamic> data, int type) async {
    setState(() {
      _isLoading = true;
    });
    log("PRINTING DATA >>>>>>>>>>> ${jsonEncode(data)}");
    if (type == 1) {
      _sajjan = Vastisarsajjanshakti.fromJson(data);
      sajjanShaktiNameController.text = _sajjan?.name ?? "";
      sajjanShaktiAddressController.text = _sajjan?.address ?? "";
      sajjanShaktiPhoneController.text = _sajjan?.doorabhaash ?? "";
      isFemale = _sajjan?.isfemale;
      sajjanShaktiShreniName = _sajjan?.selectedDropdownValueName;
      sajjanShaktiShreniId = _sajjan?.shreneeid;
      sajjanShaktiShreniEditId = _sajjan?.shreneeid;
      sajjanShaktiAnyaShreniNameController.text = _sajjan?.otherShreniName ?? "";
      sajjanShaktiSansthecheNaavController.text = _sajjan?.sanstheCheNaav ?? "";
      sajjanShaktiSansthKuthalyaPadavarController.text = _sajjan?.sansthechaKuthalaPadavar ?? "";
      sajjanShaktiSamparkStithiName = _sajjan?.selectedDropdownValueName1;
      sajjanShaktiSamparkStithiId = _sajjan?.samparksthitiid;
      sajjanShaktiSamparkStithiEditId = _sajjan?.samparksthitiid;
      sajjanShaktiVisheshName = _sajjan?.selectedDropdownValueName3;
      sajjanShaktiVisheshId = _sajjan?.visheshId;
      sajjanShaktiVisheshEditId = _sajjan?.visheshId;
      sajjanShaktiAnyaVisheshNameController.text = _sajjan?.otherVisheshName ?? "";
      sajjanShaktiPrabhavKeshtraName = _sajjan?.selectedDropdownValueName2;
      sajjanShaktiPrabhavKeshtraId = _sajjan?.prabhaavkshetrid;
      sajjanShaktiPrabhavKeshtraEditId = _sajjan?.prabhaavkshetrid;
      sajjanShaktiContactPersonNameController.text = _sajjan?.samparkasutranava ?? "";
      sajjanShaktiContactPersonDoorbhashController.text = _sajjan?.samparkasutraMobileNumber ?? "";
    } else {
      _anya = VastisarAnyaprabhavilokam.fromJson(data);
      anyaPrabhaviLokNaavController.text = _anya?.name ?? "";
      anyaPrabhaviLokAddressController.text = _anya?.address ?? "";
      anyaPrabhaviLokMobileNoController.text = _anya?.doorabhaash ?? "";
      isFemale = _anya?.isfemale;
      anyaPrabhaviLokShreniIdEdit = _anya?.shreneeid;
      anyaPrabhaviLokUpShreniIdEdit = _anya?.upshreneeid;
      anyaPrabhaviLokUpShreni1IdEdit = _anya?.upshreneeid2;
      anyaPrabhaviLokShreniId = _anya?.shreneeid;
      anyaPrabhaviLokShreniName = _anya?.selectedDropdownValueName ?? "";
      anyaPrabhaviLokUpShreniId = _anya?.upshreneeid;
      anyaPrabhaviLokUpShreniName = _anya?.selectedDropdownValueName1 ?? "";
      anyaPrabhaviLokUpShreni1Id = _anya?.upshreneeid2;
      anyaPrabhaviLokUpShreni1Name = _anya?.selectedDropdownValueName2 ?? "";
      anyaPrabhaviLokAnyaUppshreniController.text = _anya?.otherupshrenee ?? "";
      anyaPrabhaviLokAnyaUppshreni1Controller.text = _anya?.otherupshrenee2 ?? "";
      anyaPrabhaviLokVisheshId = _anya?.visheshid;
      anyaPrabhaviLokVisheshName = _anya?.selectedDropdownValueName3;
      selectedAnyaPrabhaviLokVisheshIDEdit = _anya?.visheshid;
      anyaPrabhaviLokPrabhavKshetraId = _anya?.prabhaavkshetrid;
      anyaPrabhaviLokPrabhavKshetraName = _anya?.selectedDropdownValueName4;
      selectedAnyaPrabhaviLokPrabhavKshetraIDEdit = _anya?.prabhaavkshetrid;
      anyaPrabhaviLokAnyaVisheshMahitiController.text = _anya?.anyavisesamahiti ?? _anya?.othervishesh ?? "";
      anyaPrabhaviLokSamparkStithiId = _anya?.samparksthitiid;
      anyaPrabhaviLokSamparkStithiName = _anya?.selectedDropdownValueName5;
      selectedAnyaPrabhaviLokSamparkStithiIDEdit = _anya?.samparksthitiid;
      anyaPrabhaviLokSamparkSutraNaavController.text = _anya?.samparkasutranav ?? "";
      anyaPrabhaviLokSamparkSutraDoorbhashController.text = _anya?.samparkaSutraDoorbhash ?? "";
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> fetchVastiSurveyDropdownData() async {
    // await ();
    try {
      vastisarvekshanDropDownDataModel = await Statics.getVastiSurveyDropDownList(Statics.userDetails["userID"]);
      setState(() {});
    } catch (e) {
      print('Error fetching notification data: $e');
    }
  }

  List<Upnagarmandallist> vastimandallist = [];
  Upnagarmandallist? vastimandalData;

  // ---------------- BULK UPLOAD STATE ----------------
// Default entry mode is single; user can switch to bulk.
  bool isBulkMode = false;

  bool isDownloadingTemplate = false;
  bool isAnalyzingExcel = false;
  bool isSubmittingBulk = false;

  PlatformFile? pickedExcelFile;

  BulkExcelSajjanAnyaRespModel? bulkResponse;
  List<SajjanAnyaData> bulkValidList = [];
  List<SajjanAnyaData> bulkInvalidList = [];
  List<SajjanAnyaData> bulkDuplicateList = [];

  //////////////////////////////////////////////////////////////////////////////////////

  int? sajjanShaktiType;
  bool? showTypeOfForm = false;
  List<VastisarAnyaprabhavilokam> anyaPrabhaviLokDataList = [];
  int? selectedanyaPrabhaviLokRowIndex;
  int? anyaPrabhaviLokSamparkStithiId;
  String? anyaPrabhaviLokSamparkStithiName;
  int? selectedAnyaPrabhaviLokSamparkStithiIDEdit;
  Masterdata? selectedAnyaPrabhaviLokSamparkStithi;
  int? isActiveAnyaPrabhavilok = 1;
  int? pkidAnyaPrabhaviLok = 0;
  int? anyaPrabhaviLokShreniId;
  int? anyaPrabhaviLokShreniIdEdit;
  String? anyaPrabhaviLokShreniName;
  int? anyaPrabhaviLokUpShreniId;
  int? anyaPrabhaviLokUpShreniIdEdit;
  String? anyaPrabhaviLokUpShreniName;
  int? anyaPrabhaviLokUpShreni1Id;
  int? anyaPrabhaviLokUpShreni1IdEdit;
  String? anyaPrabhaviLokUpShreni1Name;
  Masterdata? selectedShreni;
  Masterdata? selectedUpShreni;
  Masterdata? selectedUpShreni2;
  int? anyaPrabhaviLokVisheshId;
  String? anyaPrabhaviLokVisheshName;
  int? selectedAnyaPrabhaviLokVisheshIDEdit;
  Masterdata? selectedAnyaPrabhaviLokVishesh;
  int? anyaPrabhaviLokPrabhavKshetraId;
  String? anyaPrabhaviLokPrabhavKshetraName;
  int? selectedAnyaPrabhaviLokPrabhavKshetraIDEdit;
  Masterdata? selectedAnyaPrabhaviLokPrabhavKshetra;
  final TextEditingController anyaPrabhaviLokNaavController = TextEditingController();
  final TextEditingController anyaPrabhaviLokAddressController = TextEditingController();
  final TextEditingController anyaPrabhaviLokAnyaVisheshMahitiController = TextEditingController();
  final TextEditingController anyaPrabhaviLokSamparkSutraNaavController = TextEditingController();
  final TextEditingController anyaPrabhaviLokSamparkSutraDoorbhashController = TextEditingController();
  final TextEditingController anyaPrabhaviLokMobileNoController = TextEditingController();
  final TextEditingController anyaPrabhaviLokAnyaUppshreniController = TextEditingController();
  final TextEditingController anyaPrabhaviLokAnyaUppshreni1Controller = TextEditingController();

  resetSajjanShaktiAndAnyaPrabhaviLokData() async {
    // Sajjan Shakti list
    sajjanShaktiDataList.clear();

    // Sajjan Shakti IDs and names reset
    sajjanShaktiShreniId = null;
    sajjanShaktiShreniName = null;
    sajjanShaktiShreniEditId = null;
    sajjanShaktiShreniEditDataId = null;

    sajjanShaktiSamparkStithiId = null;
    sajjanShaktiSamparkStithiName = null;
    sajjanShaktiSamparkStithiEditId = null;
    sajjanShaktiSamparkStithiEditDataId = null;

    sajjanShaktiPrabhavKeshtraId = null;
    sajjanShaktiPrabhavKeshtraName = null;
    sajjanShaktiPrabhavKeshtraEditId = null;
    sajjanShaktiPrabhavKeshtraEditDataId = null;

    sajjanShaktiVisheshId = null;
    sajjanShaktiVisheshName = null;
    sajjanShaktiVisheshEditId = null;
    sajjanShaktiVisheshEditDataId = null;

    // Sajjan Shakti controllers reset
    sajjanShaktiNameController.clear();
    sajjanShaktiAddressController.clear();
    sajjanShaktiPhoneController.clear();
    sajjanShaktiContactPersonNameController.clear();
    sajjanShaktiContactPersonDoorbhashController.clear();
    sajjanShaktiSansthecheNaavController.clear();
    sajjanShaktiSansthKuthalyaPadavarController.clear();
    sajjanShaktiAnyaShreniNameController.clear();
    sajjanShaktiAnyaVisheshNameController.clear();

    // Sajjan Shakti type
    sajjanShaktiType = null;

    // Anya Prabhavi Lok
    anyaPrabhaviLokDataList.clear();
    selectedanyaPrabhaviLokRowIndex = null;
    anyaPrabhaviLokSamparkStithiId = null;
    anyaPrabhaviLokSamparkStithiName = null;
    selectedAnyaPrabhaviLokSamparkStithiIDEdit = null;
    selectedAnyaPrabhaviLokSamparkStithi = null;

    isActiveAnyaPrabhavilok = 1;
    pkidAnyaPrabhaviLok = 0;
    isFemale = 0;

    anyaPrabhaviLokShreniId = null;
    anyaPrabhaviLokShreniIdEdit = null;
    anyaPrabhaviLokShreniName = null;

    anyaPrabhaviLokUpShreniId = null;
    anyaPrabhaviLokUpShreniIdEdit = null;
    anyaPrabhaviLokUpShreniName = null;

    anyaPrabhaviLokUpShreni1Id = null;
    anyaPrabhaviLokUpShreni1IdEdit = null;
    anyaPrabhaviLokUpShreni1Name = null;

    selectedShreni = null;
    selectedUpShreni = null;
    selectedUpShreni2 = null;

    anyaPrabhaviLokVisheshId = null;
    anyaPrabhaviLokVisheshName = null;
    selectedAnyaPrabhaviLokVisheshIDEdit = null;
    selectedAnyaPrabhaviLokVishesh = null;

    anyaPrabhaviLokPrabhavKshetraId = null;
    anyaPrabhaviLokPrabhavKshetraName = null;
    selectedAnyaPrabhaviLokPrabhavKshetraIDEdit = null;
    selectedAnyaPrabhaviLokPrabhavKshetra = null;

    // Controllers reset
    anyaPrabhaviLokNaavController.clear();
    anyaPrabhaviLokAddressController.clear();
    anyaPrabhaviLokAnyaVisheshMahitiController.clear();
    anyaPrabhaviLokSamparkSutraNaavController.clear();
    anyaPrabhaviLokSamparkSutraDoorbhashController.clear();
    anyaPrabhaviLokMobileNoController.clear();
    anyaPrabhaviLokAnyaUppshreniController.clear();
    anyaPrabhaviLokAnyaUppshreni1Controller.clear();

    // Dropdown data reset
    vastisarvekshanDropDownDataModel = null;

    // add inside resetSajjanShaktiAndAnyaPrabhaviLokData(), near the other resets
    isBulkMode = false;
    pickedExcelFile = null;
    bulkResponse = null;
    bulkValidList.clear();
    bulkInvalidList.clear();
    bulkDuplicateList.clear();
    isDownloadingTemplate = false;
    isAnalyzingExcel = false;
    isSubmittingBulk = false;

    fetchVastiSurveyDropdownData();
  }

  Future<void> submitForm() async {
    Map<String, dynamic> formData = sajjanShaktiType == 1 ? sajjanShaktiDataList.first.toJson() : anyaPrabhaviLokDataList.first.toJson();

    String formattedJson = const JsonEncoder.withIndent('  ').convert(formData);
    log("Form Data (JSON):\n$formattedJson");
    final _result = await Statics.updateSajjanAnyaData(formData, sajjanShaktiType == 1);
    setState(() {});
    if (_result.success) {
      await resetSajjanShaktiAndAnyaPrabhaviLokData();
      Navigator.of(context).pop(true);
    } else if (_result.status == 400) {
      Statics.showMessageDialog(context,
          Statics.getLabel("alreadyExistMobile").replaceAll("{number}", sajjanShaktiType == 1 ? (sajjanShaktiDataList.first.doorabhaash ?? "") : (anyaPrabhaviLokDataList.first.doorabhaash ?? "")));
    }
  }

  //////////////////////////////////////////////////////////////////////////////////////

  @override
  void dispose() {
    resetSajjanShaktiAndAnyaPrabhaviLokData();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(Statics.getLabel('Edit'), style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.purple))
          : _sajjan == null && _anya == null
              ? Center(child: Text(Statics.getLabel("NoDataFound")))
              : AbsorbPointer(
                  absorbing: _isViewOnly,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          SizedBox(height: 15),
                          if (sajjanShaktiType == 1 && !isBulkMode)
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10)), border: Border.all(color: Colors.purpleAccent)),
                              child: Column(
                                children: [
                                  Text(
                                    "${Statics.getLabel('SajjanShakti')}",
                                    style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.w600, fontSize: 20),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    [
                                      _sajjan?.mahanagar,
                                      _sajjan?.vibhag,
                                      _sajjan?.bhaag,
                                      _sajjan?.nagar,
                                      _sajjan?.upnagar,
                                      _sajjan?.mandal,
                                      _sajjan?.vastigram,
                                    ].where((value) => value != null && value.toString().trim().isNotEmpty).join(' -> '),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Colors.purpleAccent,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                  Divider(
                                    color: Colors.grey,
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  textControllerField2(
                                    name: Statics.getLabel('Name'),
                                    controller: sajjanShaktiNameController,
                                    isRequired: true,
                                  ),
                                  textControllerField2(
                                    name: Statics.getLabel('Address'),
                                    controller: sajjanShaktiAddressController,
                                    maxLines: 4,
                                  ),
                                  Row(
                                    spacing: 8,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: textControllerField2(
                                          name: Statics.getLabel('doorBhash'),
                                          controller: sajjanShaktiPhoneController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [LengthLimitingTextInputFormatter(10), FilteringTextInputFormatter.digitsOnly],
                                          isRequired: true,
                                        ),
                                      ),
                                      ContactPickerButton(
                                        nameController: sajjanShaktiNameController,
                                        mobileController: sajjanShaktiPhoneController,
                                        selectNameOrNumber: true,
                                        allowBoth: true,
                                        margin: EdgeInsets.only(top: 6),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RadioListTile<int>(
                                          contentPadding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          title: Text("${Statics.getLabel('Male')}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                          value: 0,
                                          groupValue: isFemale,
                                          onChanged: (value) => setState(() {
                                            isFemale = value;
                                          }),
                                        ),
                                      ),
                                      Expanded(
                                        child: RadioListTile<int>(
                                          contentPadding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          title: Text("${Statics.getLabel('Female')}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                          value: 1,
                                          groupValue: isFemale,
                                          onChanged: (value) => setState(() {
                                            isFemale = value;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5),
                                  if (vastisarvekshanDropDownDataModel != null)
                                    vastisarvekshanDropdown2(
                                      question: Statics.getLabel('Category'),
                                      dataModel: vastisarvekshanDropDownDataModel!,
                                      filterTypeName: "सज्जन शक्ति श्रेणी",
                                      hintText: Statics.getLabel('Category'),
                                      onItemSelected: (id, value, isOther) {
                                        sajjanShaktiShreniName = value;
                                        sajjanShaktiShreniId = id;
                                        print("id = $id --- Name = $value");
                                      },
                                      selectedValue: sajjanShaktiShreniEditDataId,
                                      onSelectionChanged: (newValue) {
                                        setState(() {
                                          sajjanShaktiShreniEditDataId = newValue;
                                        });
                                        print("Selection changes called >>>>>>>>>>");
                                      },
                                      editId: sajjanShaktiShreniEditId,
                                    ),
                                  if (sajjanShaktiShreniEditDataId?.isOther == 1)
                                    textControllerField2(
                                      name: Statics.getLabel('OtherCategory'),
                                      controller: sajjanShaktiAnyaShreniNameController,
                                    ),
                                  textControllerField2(
                                    name: Statics.getLabel('OrganizationName'),
                                    controller: sajjanShaktiSansthecheNaavController,
                                  ),
                                  textControllerField2(
                                    name: Statics.getLabel('sansthetKuthalaPadavar'),
                                    controller: sajjanShaktiSansthKuthalyaPadavarController,
                                  ),
                                  if (vastisarvekshanDropDownDataModel != null)
                                    vastisarvekshanDropdown2(
                                      question: Statics.getLabel('samparkStithi'),
                                      dataModel: vastisarvekshanDropDownDataModel!,
                                      filterTypeName: "सज्जन शक्ति संपर्क स्थिति",
                                      hintText: Statics.getLabel('samparkStithi'),
                                      onItemSelected: (id, value, isOther) {
                                        sajjanShaktiSamparkStithiName = value;
                                        sajjanShaktiSamparkStithiId = id;
                                        print("id = $id --- Name = $value");
                                      },
                                      selectedValue: sajjanShaktiSamparkStithiEditDataId,
                                      onSelectionChanged: (newValue) {
                                        setState(() {
                                          sajjanShaktiSamparkStithiEditDataId = newValue;
                                        });
                                      },
                                      editId: sajjanShaktiSamparkStithiEditId,
                                    ),
                                  if (vastisarvekshanDropDownDataModel != null)
                                    vastisarvekshanDropdown2(
                                      question: Statics.getLabel('special'),
                                      dataModel: vastisarvekshanDropDownDataModel!,
                                      filterTypeName: "सज्जन शक्ति विशेष",
                                      hintText: Statics.getLabel('special'),
                                      onItemSelected: (id, value, isOther) {
                                        sajjanShaktiVisheshName = value;
                                        sajjanShaktiVisheshId = id;
                                        print("id = $id --- Name = $value");
                                      },
                                      selectedValue: sajjanShaktiVisheshEditDataId,
                                      onSelectionChanged: (newValue) {
                                        setState(() {
                                          sajjanShaktiVisheshEditDataId = newValue;
                                        });
                                      },
                                      editId: sajjanShaktiVisheshEditId,
                                    ),
                                  if (sajjanShaktiVisheshEditDataId?.isOther == 1)
                                    textControllerField2(
                                      name: Statics.getLabel('otherSpecial'),
                                      controller: sajjanShaktiAnyaVisheshNameController,
                                    ),
                                  if (vastisarvekshanDropDownDataModel != null)
                                    vastisarvekshanDropdown2(
                                      question: Statics.getLabel('prabhavKshetra'),
                                      dataModel: vastisarvekshanDropDownDataModel!,
                                      filterTypeName: "सज्जन शक्ति प्रभाव क्षेत्र",
                                      hintText: Statics.getLabel('prabhavKshetra'),
                                      onItemSelected: (id, value, isOther) {
                                        sajjanShaktiPrabhavKeshtraName = value;
                                        sajjanShaktiPrabhavKeshtraId = id;
                                        print("id = $id --- Name = $value");
                                      },
                                      selectedValue: sajjanShaktiPrabhavKeshtraEditDataId,
                                      onSelectionChanged: (newValue) {
                                        setState(() {
                                          sajjanShaktiPrabhavKeshtraEditDataId = newValue;
                                        });
                                      },
                                      editId: sajjanShaktiPrabhavKeshtraEditId,
                                    ),
                                  textControllerField2(
                                    name: Statics.getLabel('samparkSootraNaav'),
                                    controller: sajjanShaktiContactPersonNameController,
                                    isRequired: true,
                                  ),
                                  Row(
                                    spacing: 8,
                                    children: [
                                      Expanded(
                                        child: textControllerField2(
                                          name: Statics.getLabel('samparakSootraDoorbhash'),
                                          controller: sajjanShaktiContactPersonDoorbhashController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [LengthLimitingTextInputFormatter(10), FilteringTextInputFormatter.digitsOnly],
                                          isRequired: true,
                                        ),
                                      ),
                                      ContactPickerButton(
                                        nameController: sajjanShaktiContactPersonNameController,
                                        mobileController: sajjanShaktiContactPersonDoorbhashController,
                                        selectNameOrNumber: true,
                                        allowBoth: true,
                                        margin: EdgeInsets.only(top: 6),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          if (sajjanShaktiType == 0 && !isBulkMode)
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10)), border: Border.all(color: Colors.purpleAccent)),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "${Statics.getLabel('anyaPrabhaviLok')}",
                                    style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.w600, fontSize: 20),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    [
                                      _anya?.mahanagar,
                                      _anya?.vibhag,
                                      _anya?.bhaag,
                                      _anya?.nagar,
                                      _anya?.upnagar,
                                      _anya?.mandal,
                                      _anya?.vastigram,
                                    ].where((value) => value != null && value.toString().trim().isNotEmpty).join(' -> '),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Colors.purpleAccent,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                  Divider(
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 10),
                                  textControllerField2(
                                    name: "${Statics.getLabel('Name')}",
                                    controller: anyaPrabhaviLokNaavController,
                                    isRequired: true,
                                  ),
                                  textControllerField2(
                                    name: "${Statics.getLabel('Address')}",
                                    controller: anyaPrabhaviLokAddressController,
                                  ),
                                  Row(
                                    spacing: 8,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: textControllerField2(
                                          name: "${Statics.getLabel('doorBhash')}",
                                          controller: anyaPrabhaviLokMobileNoController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [LengthLimitingTextInputFormatter(10), FilteringTextInputFormatter.digitsOnly],
                                          isRequired: true,
                                        ),
                                      ),
                                      ContactPickerButton(
                                        nameController: anyaPrabhaviLokNaavController,
                                        mobileController: anyaPrabhaviLokMobileNoController,
                                        selectNameOrNumber: true,
                                        allowBoth: true,
                                        margin: EdgeInsets.only(top: 6),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RadioListTile<int>(
                                          contentPadding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          title: Text("${Statics.getLabel('Male')}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                          value: 0,
                                          groupValue: isFemale,
                                          onChanged: (value) => setState(() {
                                            isFemale = value;
                                          }),
                                        ),
                                      ),
                                      Expanded(
                                        child: RadioListTile<int>(
                                          contentPadding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          title: Text("${Statics.getLabel('Female')}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                          value: 1,
                                          groupValue: isFemale,
                                          onChanged: (value) => setState(() {
                                            isFemale = value;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      /// ---- Left side label ----
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            "${Statics.getLabel('Category')}/\n${Statics.getLabel('upshreni')}",
                                            maxLines: 2,
                                            softWrap: true,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Container(
                                            margin: EdgeInsets.only(right: 6),
                                            child: Text(
                                              "  *",
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      /// ---- Separator ----
                                      Text(
                                        ":",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        ),
                                      ),

                                      /// ---- Right side (Dropdown + conditions) ----
                                      Expanded(
                                        child: Container(
                                          padding: EdgeInsets.only(left: 10),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              /// Dropdown
                                              if (vastisarvekshanDropDownDataModel != null)
                                                vastisarvekshanDropdown3(
                                                  filterTypeName: "श्रेणी",
                                                  hintText: "${Statics.getLabel('selectShrenihint')}",
                                                  anyaPrabhaviLokShreniId: anyaPrabhaviLokShreniIdEdit,
                                                  anyaPrabhaviLokUpShreniId: anyaPrabhaviLokUpShreniIdEdit,
                                                  anyaPrabhaviLokUpShreni1Id: anyaPrabhaviLokUpShreni1IdEdit,
                                                  onValueSelected: (id, name, value) {
                                                    anyaPrabhaviLokShreniId = id;
                                                    anyaPrabhaviLokShreniName = name;
                                                    setState(() {
                                                      selectedShreni = value;
                                                      selectedUpShreni = null;
                                                      selectedUpShreni2 = null;
                                                    });
                                                    print("id = $id --- Name = $value");
                                                  },
                                                  onDependentValueSelected: (id, name, value) {
                                                    anyaPrabhaviLokUpShreniId = id;
                                                    anyaPrabhaviLokUpShreniName = name;
                                                    setState(() {
                                                      selectedUpShreni = value;
                                                      selectedUpShreni2 = null;
                                                    });
                                                    print("id = $id --- Name = $value");
                                                  },
                                                  onThirdLevelValueSelected: (id, name, value) {
                                                    anyaPrabhaviLokUpShreni1Id = id;
                                                    anyaPrabhaviLokUpShreni1Name = name;
                                                    setState(() {
                                                      selectedUpShreni2 = value;
                                                    });
                                                    print("id = $id --- Name = $value");
                                                  },
                                                  viewName: true,
                                                ),

                                              const SizedBox(height: 10),

                                              /// Other Upshreni (1st level)
                                              if (selectedUpShreni?.isOther == 1)
                                                textControllerField2(
                                                  name: "${Statics.getLabel('otherUpshreni')}",
                                                  controller: anyaPrabhaviLokAnyaUppshreniController,
                                                ),

                                              if (selectedUpShreni?.isOther == 1) const SizedBox(height: 10),

                                              /// Other Upshreni (2nd level)
                                              if (selectedUpShreni2?.isOther == 1)
                                                textControllerField2(
                                                  name: "${Statics.getLabel('otherUpshreni2')}",
                                                  controller: anyaPrabhaviLokAnyaUppshreni1Controller,
                                                ),

                                              if (selectedUpShreni2?.isOther == 1) const SizedBox(height: 10),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 5),

                                  vastisarvekshanDropDownDataModel != null
                                      ? vastisarvekshanDropdown2(
                                          hintText: "${Statics.getLabel('selectVishesh')}",
                                          filterTypeName: "अन्यप्रभावीलोकंविशेष",
                                          onItemSelected: (valueId, valueName, isOther) {
                                            anyaPrabhaviLokVisheshId = valueId;
                                            anyaPrabhaviLokVisheshName = valueName;
                                            print("id = $valueId --- Name = $valueName");
                                          },
                                          dataModel: vastisarvekshanDropDownDataModel!,
                                          question: "${Statics.getLabel('special')}",
                                          editId: selectedAnyaPrabhaviLokVisheshIDEdit,
                                          selectedValue: selectedAnyaPrabhaviLokVishesh,
                                          onSelectionChanged: (newValue) {
                                            setState(() {
                                              selectedAnyaPrabhaviLokVishesh = newValue;
                                            });
                                          },
                                        )
                                      : Container(),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  vastisarvekshanDropDownDataModel != null
                                      ? vastisarvekshanDropdown2(
                                          hintText: "${Statics.getLabel('prabhavKshetraSelect')}",
                                          filterTypeName: "अन्यप्रभावीलोकंप्रभावक्षेत्र",
                                          onItemSelected: (valueId, valueName, isOther) {
                                            anyaPrabhaviLokPrabhavKshetraId = valueId;
                                            anyaPrabhaviLokPrabhavKshetraName = valueName;
                                            print("id = $valueId --- Name = $valueName");
                                          },
                                          dataModel: vastisarvekshanDropDownDataModel!,
                                          question: "${Statics.getLabel('prabhavKshetra')}",
                                          editId: selectedAnyaPrabhaviLokPrabhavKshetraIDEdit,
                                          selectedValue: selectedAnyaPrabhaviLokPrabhavKshetra,
                                          onSelectionChanged: (newValue) {
                                            setState(() {
                                              selectedAnyaPrabhaviLokPrabhavKshetra = newValue;
                                            });
                                          },
                                        )
                                      : Container(),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  textControllerField2(
                                    name: "${Statics.getLabel('anyaVisheshMahiti')}",
                                    controller: anyaPrabhaviLokAnyaVisheshMahitiController,
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  vastisarvekshanDropDownDataModel != null
                                      ? vastisarvekshanDropdown2(
                                          hintText: "${Statics.getLabel('samparkSthitiSelect')}",
                                          filterTypeName: "अन्यप्रभावीलोकंसंपर्कस्थिति",
                                          onItemSelected: (valueId, valueName, isOther) {
                                            anyaPrabhaviLokSamparkStithiId = valueId;
                                            anyaPrabhaviLokSamparkStithiName = valueName;
                                            print("id = $valueId --- Name = $valueName");
                                          },
                                          dataModel: vastisarvekshanDropDownDataModel!,
                                          question: "${Statics.getLabel('samparkStithi')}",
                                          editId: selectedAnyaPrabhaviLokSamparkStithiIDEdit,
                                          selectedValue: selectedAnyaPrabhaviLokSamparkStithi,
                                          onSelectionChanged: (newValue) {
                                            setState(() {
                                              selectedAnyaPrabhaviLokSamparkStithi = newValue;
                                            });
                                          },
                                        )
                                      : Container(),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  // textControllerField(${Statics.getLabel('anyaVisheshMahiti')}, anyaPrabhaviLokAnyaVisheshMahitiController, context, height: 80),
                                  textControllerField2(
                                    name: "${Statics.getLabel('samparkSootraNaav')}",
                                    controller: anyaPrabhaviLokSamparkSutraNaavController,
                                    isRequired: true,
                                  ),
                                  Row(
                                    spacing: 8,
                                    children: [
                                      Expanded(
                                        child: textControllerField2(
                                          name: "${Statics.getLabel('samparakSootraDoorbhash')}",
                                          controller: anyaPrabhaviLokSamparkSutraDoorbhashController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [LengthLimitingTextInputFormatter(10), FilteringTextInputFormatter.digitsOnly],
                                          isRequired: true,
                                        ),
                                      ),
                                      ContactPickerButton(
                                        nameController: anyaPrabhaviLokSamparkSutraNaavController,
                                        mobileController: anyaPrabhaviLokSamparkSutraDoorbhashController,
                                        selectNameOrNumber: true,
                                        allowBoth: true,
                                        margin: EdgeInsets.only(top: 6),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          if (_isViewOnly)
                            SizedBox(height: 90, child: Center(child: Text(Statics.getLabel("canNotMakeChanges"))))
                          else if ((sajjanShaktiType == 0 || sajjanShaktiType == 1) && !isBulkMode)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20.0),
                              child: SizedBox(
                                width: double.infinity,
                                height: 45, // fixed button height
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purpleAccent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    bool isValid = true;

                                    // Helper function
                                    bool isEmpty(String? text) => text == null || text.trim().isEmpty;

                                    if (sajjanShaktiType == 1) {
                                      // 🔹 Required field checks
                                      if (isEmpty(sajjanShaktiNameController.text)) {
                                        log("Error in Sajjan >>> NAME");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                        // } else if (isEmpty(sajjanShaktiAddressController.text)) {
                                        //   Statics.showToast("${Statics.getLabel('allInfoRequired')}");
                                        //   isValid = false;
                                      } else if (sajjanShaktiPhoneController.text.length != 10) {
                                        log("Error in Sajjan >>> MOBILE");
                                        Statics.showToast("${Statics.getLabel('mobileNumberLimit')}");
                                        isValid = false;
                                        // } else if (isEmpty(sajjanShaktiSansthecheNaavController.text)) {
                                        //   Statics.showToast("${Statics.getLabel('allInfoRequired')}");
                                        //   isValid = false;
                                        // } else if (isEmpty(sajjanShaktiSansthKuthalyaPadavarController.text)) {
                                        //   Statics.showToast("${Statics.getLabel('allInfoRequired')}");
                                        //   isValid = false;
                                      } else if (isEmpty(sajjanShaktiContactPersonNameController.text)) {
                                        log("Error in Sajjan >>> CONTACT NAME");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                      } else if (sajjanShaktiContactPersonDoorbhashController.text.length != 10) {
                                        log("Error in Sajjan >>> CONTACT MOBILE");
                                        Statics.showToast("${Statics.getLabel('mobileNumberLimit')}");
                                        isValid = false;
                                      } else if (sajjanShaktiPrabhavKeshtraId == null || sajjanShaktiVisheshId == null || sajjanShaktiSamparkStithiId == null || sajjanShaktiShreniId == null) {
                                        log("Error in Sajjan >>> PRABHAV KSHETRA");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                      }

                                      if (isValid) {
                                        sajjanShaktiDataList = [];
                                        log("logging sajjanShaktiPhoneController >>>>>> ${sajjanShaktiPhoneController.text}");
                                        Vastisarsajjanshakti newData = Vastisarsajjanshakti(
                                          name: sajjanShaktiNameController.text.trim(),
                                          address: sajjanShaktiAddressController.text.trim(),
                                          doorabhaash: sajjanShaktiPhoneController.text.trim(),
                                          shreneeid: sajjanShaktiShreniId,
                                          selectedDropdownValueName: sajjanShaktiShreniName,
                                          otherShreniName: sajjanShaktiAnyaShreniNameController.text.trim(),
                                          sanstheCheNaav: sajjanShaktiSansthecheNaavController.text.trim(),
                                          sansthechaKuthalaPadavar: sajjanShaktiSansthKuthalyaPadavarController.text.trim(),
                                          samparksthitiid: sajjanShaktiSamparkStithiId,
                                          selectedDropdownValueName1: sajjanShaktiSamparkStithiName,
                                          visheshId: sajjanShaktiVisheshId,
                                          selectedDropdownValueName2: sajjanShaktiVisheshName,
                                          otherVisheshName: sajjanShaktiAnyaVisheshNameController.text.trim(),
                                          prabhaavkshetrid: sajjanShaktiPrabhavKeshtraId,
                                          selectedDropdownValueName3: sajjanShaktiPrabhavKeshtraName,
                                          samparkasutranava: sajjanShaktiContactPersonNameController.text.trim(),
                                          samparkasutraMobileNumber: sajjanShaktiContactPersonDoorbhashController.text.trim(),
                                          isactive: 1,
                                          vastiid: int.tryParse((args?["sajjanAnyaModel"]["vastiid"] ?? 0).toString()) ?? 0,
                                          pkid: args?["sajjanAnyaModel"]["pkid"],
                                          isfemale: isFemale,
                                        );

                                        sajjanShaktiDataList.add(newData);
                                      }
                                    }

                                    if (sajjanShaktiType == 0) {
                                      // 🔹 Required field checks
                                      if (isEmpty(anyaPrabhaviLokNaavController.text)) {
                                        log("Error in Anya >>> NAME");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                        // } else if (isEmpty(anyaPrabhaviLokAddressController.text)) {
                                        //   Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        //   isValid = false;
                                      } else if (anyaPrabhaviLokMobileNoController.text.length != 10) {
                                        log("Error in Anya >>> MOBILE");
                                        Statics.showToast("${Statics.getLabel('mobileNumberLimit')}");
                                        isValid = false;
                                      } else if (anyaPrabhaviLokSamparkStithiId == null ||
                                          anyaPrabhaviLokPrabhavKshetraId == null ||
                                          anyaPrabhaviLokVisheshId == null ||
                                          // anyaPrabhaviLokUpShreni1Id == null ||
                                          anyaPrabhaviLokUpShreniId == null ||
                                          anyaPrabhaviLokShreniId == null) {
                                        log("Error in Anya >>> SHREENI");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                      } else if (isEmpty(anyaPrabhaviLokSamparkSutraNaavController.text)) {
                                        log("Error in Anya >>> CONTACT NAME");
                                        Statics.showToast("${Statics.getLabel('impInfoRequired')}");
                                        isValid = false;
                                      } else if (anyaPrabhaviLokSamparkSutraDoorbhashController.text.length != 10) {
                                        log("Error in Anya >>> CONTACT MOBILE");
                                        Statics.showToast("${Statics.getLabel('mobileNumberLimit')}");
                                        isValid = false;
                                      }

                                      if (isValid) {
                                        anyaPrabhaviLokDataList = [];
                                        VastisarAnyaprabhavilokam newData = VastisarAnyaprabhavilokam(
                                          name: anyaPrabhaviLokNaavController.text,
                                          address: anyaPrabhaviLokAddressController.text,
                                          doorabhaash: anyaPrabhaviLokMobileNoController.text,
                                          shreneeid: anyaPrabhaviLokShreniId,
                                          selectedDropdownValueName: anyaPrabhaviLokShreniName,
                                          upshreneeid: anyaPrabhaviLokUpShreniId,
                                          selectedDropdownValueName1: anyaPrabhaviLokUpShreniName,
                                          upshreneeid2: anyaPrabhaviLokUpShreni1Id,
                                          selectedDropdownValueName2: anyaPrabhaviLokUpShreni1Name,
                                          visheshid: anyaPrabhaviLokVisheshId,
                                          selectedDropdownValueName3: anyaPrabhaviLokVisheshName,
                                          prabhaavkshetrid: anyaPrabhaviLokPrabhavKshetraId,
                                          selectedDropdownValueName4: anyaPrabhaviLokPrabhavKshetraName,
                                          othervishesh: anyaPrabhaviLokAnyaVisheshMahitiController.text,
                                          samparksthitiid: anyaPrabhaviLokSamparkStithiId,
                                          selectedDropdownValueName5: anyaPrabhaviLokSamparkStithiName,
                                          samparkasutranav: anyaPrabhaviLokSamparkSutraNaavController.text,
                                          samparkaSutraDoorbhash: anyaPrabhaviLokSamparkSutraDoorbhashController.text,
                                          anyavisesamahiti: anyaPrabhaviLokAnyaVisheshMahitiController.text,
                                          otherupshrenee: anyaPrabhaviLokAnyaUppshreniController.text,
                                          otherupshrenee2: anyaPrabhaviLokAnyaUppshreni1Controller.text,
                                          isactive: 1,
                                          isfemale: isFemale,
                                          vastiid: int.tryParse((args?["sajjanAnyaModel"]["vastiid"] ?? 0).toString()) ?? 0,
                                          pkid: args?["sajjanAnyaModel"]["pkid"],
                                        );
                                        anyaPrabhaviLokDataList.add(newData);
                                      }
                                    }

                                    // ✅ Final form submit
                                    if (isValid) {
                                      submitForm();
                                    }
                                  },
                                  child: Text(
                                    Statics.getLabel('Submit'),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  /// ----------- COMMON FIELD WIDGETS ----------------
  Widget textControllerField2({
    required String name,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int minLines = 1,
    int maxLines = 1,
    int textFlex = 1,
    int valueFlex = 3,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: (name == Statics.getLabel('samparkSootraNaav') || name == Statics.getLabel('samparakSootraDoorbhash') || name == Statics.getLabel('sansthetKuthalaPadavar')) ? 2 : 1,
            // width: 120, // Label width fixed
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    "$name",
                    maxLines: 3,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (isRequired)
                  Container(
                    margin: EdgeInsets.only(right: 4),
                    child: Text(
                      "  *",
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            ":",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: (name == Statics.getLabel('samparkSootraNaav') || name == Statics.getLabel('samparakSootraDoorbhash') || name == Statics.getLabel('sansthetKuthalaPadavar')) ? 5 : 3,
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              minLines: minLines,
              maxLines: maxLines,
              inputFormatters: inputFormatters,
              decoration: InputDecoration(
                counterText: "",
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: (48 - 20) / 2,
                  // 👆 fieldHeight ke hisaab se adjust hoga
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.purpleAccent, width: 1.5),
                ),
              ),
              // validator: (value) {
              //   if(isRequired){
              //     if(value == null || value.trim().isEmpty){
              //       return ;
              //     }
              //   }
              //   return null;
              // },
            ),
          ),
        ],
      ),
    );
  }

  Widget vastisarvekshanDropdown2({
    required VastisarvekshanDropDownDataModel dataModel,
    required String filterTypeName,
    required String hintText,
    required Function(int?, String?, int?) onItemSelected,
    String? question,
    int? editId,
    Masterdata? selectedValue,
    Function(Masterdata?)? onSelectionChanged,
    bool isRequired = true,
    bool isDisable = false,
  }) {
    List<Masterdata> filteredList = dataModel.masterdata!.where((item) => item.typename == filterTypeName).toList();

    Masterdata? selectedItem = selectedValue;
    if (selectedItem == null && editId != null) {
      try {
        selectedItem = filteredList.firstWhere((item) => item.id == editId);
        onItemSelected(selectedItem.id, selectedItem.value, selectedItem.isOther);
        onSelectionChanged?.call(selectedItem);
      } catch (_) {}
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (question != null)
            Expanded(
              flex: 1,
              // width: 120, // 👈 label ka fixed width (adjustable)
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      "$question",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  if (isRequired)
                    Flexible(
                      child: Text(
                        "*",
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (question != null)
            Text(
              ":",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          if (question != null) const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: IgnorePointer(
              ignoring: isDisable,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Masterdata>(
                    hint: Text(
                      hintText,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    value: selectedItem,
                    isExpanded: true,
                    items: filteredList.map((Masterdata item) {
                      return DropdownMenuItem<Masterdata>(
                        value: item,
                        child: Text(
                          item.value ?? "",
                          style: const TextStyle(color: Colors.black),
                        ),
                      );
                    }).toList(),
                    onChanged: (Masterdata? newValue) {
                      if (newValue != null) {
                        onItemSelected(newValue.id, newValue.value, newValue.isOther);
                        onSelectionChanged?.call(newValue);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void resetDropdowns() {
    setState(() {
      selectedShreni = null;
      selectedUpShreni = null;
      selectedUpShreni2 = null;
      anyaPrabhaviLokShreniId = null;
      anyaPrabhaviLokUpShreniId = null;
      anyaPrabhaviLokUpShreni1Id = null;
    });
  }

  Widget vastisarvekshanDropdown3({
    required String filterTypeName,
    required String hintText,
    required Function(int, String, Masterdata) onValueSelected,
    Function(int, String, Masterdata)? onDependentValueSelected,
    Function(int, String, Masterdata)? onThirdLevelValueSelected,
    int? anyaPrabhaviLokShreniId,
    int? anyaPrabhaviLokUpShreniId,
    int? anyaPrabhaviLokUpShreni1Id,
    BoxDecoration? decoration,
    Color? textColor,
    Color? borderColor,
    Color? iconColor,
    bool? viewName,
    bool isRequired = true,
    bool ignoreFirst = false,
    bool ignoreSecond = false,
    bool ignoreThird = false,
  }) {
    Masterdata? selectedValue = selectedShreni;
    Masterdata? selectedDependentValue = selectedUpShreni;
    Masterdata? selectedThirdLevelValue = selectedUpShreni2;

    List<Masterdata> masterDataList = vastisarvekshanDropDownDataModel?.masterdata ?? [];
    List<Masterdata> filteredItems = masterDataList.where((e) => e.typename == filterTypeName).toList();

    if (anyaPrabhaviLokShreniId != null && selectedValue == null) {
      selectedValue = filteredItems.firstWhere(
        (e) => e.id == anyaPrabhaviLokShreniId,
        orElse: () => filteredItems.isNotEmpty ? filteredItems.first : Masterdata(),
      );
      selectedShreni = selectedValue;
    }

    List<Masterdata> dependentItems = selectedValue != null ? masterDataList.where((e) => e.parentid == selectedValue!.id).toList() : [];

    if (anyaPrabhaviLokUpShreniId != null && selectedDependentValue == null) {
      selectedDependentValue = dependentItems.firstWhere(
        (e) => e.id == anyaPrabhaviLokUpShreniId,
        orElse: () => dependentItems.isNotEmpty ? dependentItems.first : Masterdata(),
      );

      selectedUpShreni = selectedDependentValue;
    }

    List<Masterdata> thirdLevelItems = selectedDependentValue != null ? masterDataList.where((e) => e.parentid == selectedDependentValue!.id).toList() : [];

    if (anyaPrabhaviLokUpShreni1Id != null && selectedThirdLevelValue == null) {
      selectedThirdLevelValue = thirdLevelItems.firstWhere(
        (e) => e.id == anyaPrabhaviLokUpShreni1Id,
        orElse: () => thirdLevelItems.isNotEmpty ? thirdLevelItems.first : Masterdata(),
      );

      selectedUpShreni2 = selectedThirdLevelValue;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (filteredItems.isNotEmpty)
          IgnorePointer(
            ignoring: ignoreFirst,
            child: _buildDropdown2(
              hintText: hintText,
              value: selectedValue,
              items: filteredItems,
              onChanged: (newValue) {
                if (newValue != null) {
                  anyaPrabhaviLokShreniId = newValue.id;
                  anyaPrabhaviLokShreniName = newValue.value;

                  setState(() {
                    selectedShreni = newValue;
                    selectedUpShreni = null;
                    selectedUpShreni2 = null;
                  });

                  onValueSelected(newValue.id!, newValue.value!, newValue);
                }
              },
              decoration: decoration,
              borderColor: borderColor,
              iconColor: iconColor,
              textColor: textColor,
              viewName: viewName,
            ),
          ),
        if (dependentItems.isNotEmpty) SizedBox(height: 10),
        if (dependentItems.isNotEmpty)
          IgnorePointer(
            ignoring: ignoreSecond,
            child: _buildDropdown2(
              hintText: "${Statics.getLabel('selectUpshreni')}",
              value: selectedDependentValue,
              items: dependentItems,
              onChanged: (newValue) {
                if (newValue != null) {
                  anyaPrabhaviLokUpShreniId = newValue.id;
                  anyaPrabhaviLokUpShreniName = newValue.value;

                  setState(() {
                    selectedUpShreni = newValue;
                    selectedUpShreni2 = null;
                  });

                  if (onDependentValueSelected != null) {
                    onDependentValueSelected(newValue.id!, newValue.value!, newValue);
                  }
                }
              },
              decoration: decoration,
              borderColor: borderColor,
              iconColor: iconColor,
              textColor: textColor,
              viewName: viewName,
            ),
          ),
        if (thirdLevelItems.isNotEmpty) SizedBox(height: 10),
        if (thirdLevelItems.isNotEmpty)
          IgnorePointer(
            ignoring: ignoreThird,
            child: _buildDropdown2(
              hintText: "${Statics.getLabel('selectUpshreni2')}",
              value: selectedThirdLevelValue,
              items: thirdLevelItems,
              onChanged: (newValue) {
                if (newValue != null) {
                  anyaPrabhaviLokUpShreni1Id = newValue.id;
                  anyaPrabhaviLokUpShreni1Name = newValue.value;

                  setState(() {
                    selectedUpShreni2 = newValue;
                  });

                  if (onThirdLevelValueSelected != null) {
                    onThirdLevelValueSelected(newValue.id!, newValue.value!, newValue);
                  }
                }
              },
              decoration: decoration,
              borderColor: borderColor,
              iconColor: iconColor,
              textColor: textColor,
              viewName: viewName,
            ),
          ),
      ],
    );
  }

  Widget _buildDropdown2<T extends Masterdata>({
    required String hintText,
    required T? value,
    required List<T> items,
    required Function(T?) onChanged,
    BoxDecoration? decoration,
    Color? textColor,
    Color? borderColor,
    Color? iconColor,
    bool? viewName,
  }) {
    return Container(
      height: 50,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: decoration ??
          BoxDecoration(
            color: Colors.white,
            border: Border.all(color: borderColor ?? Colors.black54),
            borderRadius: BorderRadius.circular(8),
          ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          iconEnabledColor: iconColor ?? Colors.black,
          hint: Text(
            value != null && viewName == true ? value.value ?? "" : hintText,
            style: TextStyle(color: textColor ?? Colors.grey.shade600),
          ),
          value: items.any((e) => e.id == value?.id) ? value : null,
          isExpanded: true,
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      item.value ?? "",
                      style: TextStyle(color: textColor ?? Colors.black),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
