import 'dart:convert';
import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../../helpers/static_data.dart' as Statics;
import '../../providers/bals.dart';
import '../../providers/swayamsevak_provider.dart';
import '../../utils/globals.dart';
import '../../utils/stable_geounit_class.dart';
import '../../widgets/legend.dart';

class SwayamSevakDaayitvaEdit extends StatefulWidget {
  static const routeName = '/daayitva-detail-screen';
  var swId;
  var viewType;
  var onSaveSwDetails;
  var daayitvaForID;
  var daayitvaForCode;
  var dataID;
  var val;

  SwayamSevakDaayitvaEdit({Key? key, this.swId, this.onSaveSwDetails, this.viewType, this.daayitvaForID, this.daayitvaForCode, this.dataID, this.val}) : super(key: key);

  /// Returns organizational hierarchy rank (1 = lowest, 12 = highest).
  /// Level 13 (UpaNagar/Upkhanda) has rank 5, placed strictly between Mandal (4) and Nagar (6).
  static int getLevelRank(int? levelId) {
    switch (levelId) {
      case 1:
        return 1; // Shaakhaa
      case 2:
        return 2; // Vasti
      case 3:
        return 3; // Graam
      case 4:
        return 4; // Mandal
      case 13:
        return 5; // UpaNagar / Upkhanda (between Mandal 4 and Nagar 6)
      case 6:
        return 6; // Nagar / Taluka
      case 7:
        return 7; // Bhaag / Jilha
      case 8:
        return 8; // Vibhaag
      case 9:
        return 9; // Mahaanagar
      case 10:
        return 10; // Praant
      case 11:
        return 11; // Kshetra
      case 12:
        return 12; // Akhil Bharatiya
      default:
        return levelId ?? 99;
    }
  }

  /// Filters and sorts levels based on the user's level.
  /// For Nagar user (level 6), loads only levels from 1 to 6 (including 13 between 4 and 6).
  static List<LevelMasterBAL> filterLevelsList({
    required List<LevelMasterBAL> levels,
    required int userLevelId,
    int? isuservasti,
    int? isusermandal,
  }) {
    final userRank = getLevelRank(userLevelId);
    List<LevelMasterBAL> filteredList = [];

    // User at Nagar (6), UpaNagar (13), or higher levels (7+)
    if (userLevelId >= 6 || userLevelId == 13) {
      filteredList = levels.where((e) => getLevelRank(e.levelID) <= userRank).toList();
    }
    // Level 4 -> only 4, 3, 1
    else if (userLevelId == 4) {
      filteredList = levels.where((e) => e.levelID == 4 || e.levelID == 3 || e.levelID == 1).toList();
    }
    // Level 3 -> only 3, 1
    else if (userLevelId == 3) {
      filteredList = levels.where((e) => e.levelID == 3 || e.levelID == 1).toList();
    }
    // Level 2 -> only 2, 1
    else if (userLevelId == 2) {
      filteredList = levels.where((e) => e.levelID == 2 || e.levelID == 1).toList();
    }
    // Level 1 -> only 1
    else if (userLevelId == 1) {
      filteredList = levels.where((e) => e.levelID == 1).toList();
    } else {
      filteredList = levels.where((e) => getLevelRank(e.levelID) <= userRank).toList();
    }

    // If Vasti enabled and Mandal disabled -> remove LevelID 3 and 4
    if (isuservasti == 1 && isusermandal == 0) {
      filteredList.removeWhere((e) => e.levelID == 3 || e.levelID == 4);
    }
    // If Mandal enabled and Vasti disabled -> remove LevelID 2
    else if (isusermandal == 1 && isuservasti == 0) {
      filteredList.removeWhere((e) => e.levelID == 2);
    }

    // Sort in hierarchy rank order (1, 2, 3, 4, 13, 6, 7, 8, ...)
    filteredList.sort((a, b) => getLevelRank(a.levelID).compareTo(getLevelRank(b.levelID)));

    return filteredList;
  }

  /// Checks whether an entry's level is restricted for the current user.
  /// If entryLevelId is not in the allowed levels (e.g. entry is Vibhaag 8, but user is Nagar 6),
  /// the user is restricted from editing it.
  static bool isLevelRestricted({
    required int? entryLevelId,
    required List<LevelMasterBAL>? allowedLevels,
  }) {
    if (entryLevelId == null) return false;
    if (allowedLevels == null || allowedLevels.isEmpty) return false;
    return !allowedLevels.any((e) => e.levelID == entryLevelId);
  }

  @override
  _SwayamSevakDaayitvaEditState createState() => _SwayamSevakDaayitvaEditState();
}

class _SwayamSevakDaayitvaEditState extends State<SwayamSevakDaayitvaEdit> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  var _isLoading = false;
  bool _isFetchingData = false;
  bool _isCurrent = true;

  final _controller = createGeoController();

  List<StaticMasterBAL>? _daayitvaFor;
  List<StaticMasterBAL>? _daayitvashreeni;
  List<StaticMasterBAL>? _daayitvaVayogat;
  StaticMasterBAL? _selectedDaayitvashreeni;
  StaticMasterBAL? _selectedDaayitvaVayogat;
  List<LevelMasterBAL>? _level;
  List<LevelMasterBAL>? _allLevels;
  List<AayaamMasterBAL>? _aayam;
  List<GatividhiMasterBAL>? _gatividhi;
  String? _daayitvaValue = "";
  String _selectedDaayitvaID = "";
  String? _lblValue = "";

  bool get _isLevelRestricted {
    if (_levelValue == null) return false;
    if (_level != null && _level!.isNotEmpty) {
      return SwayamSevakDaayitvaEdit.isLevelRestricted(
        entryLevelId: _levelValue,
        allowedLevels: _level,
      );
    }
    final userLvl = _controller.ctrlUserLevelId ?? int.tryParse(Statics.userDetails["LevelID"]?.toString() ?? "") ?? (Statics.levelId > 0 ? Statics.levelId : null) ?? 12;
    return SwayamSevakDaayitvaEdit.getLevelRank(_levelValue) > SwayamSevakDaayitvaEdit.getLevelRank(userLvl);
  }

  String _getRestrictedLevelDisplayName(int? levelId) {
    if (levelId == null) return "";
    final match = _allLevels?.firstWhere(
      (e) => e.levelID == levelId,
      orElse: () => LevelMasterBAL(levelId, null, "", null),
    );
    final name = match?.levelName ?? "";
    if (levelId == 13) return Statics.getLabel("upnagarUpkhanda", returnKey: true);
    if (levelId == 6) return Statics.getLabel("Nagar/Taluka", returnKey: true);
    if (name == "Akhil Bhaaratiya") return Statics.getLabel("AkhilBhaaratiya", returnKey: true);
    if (name.isNotEmpty) return Statics.getLabel(name, returnKey: true);
    return "Level $levelId";
  }

  List<GeoUnitMasterBAL>? _geoUnits;
  TextEditingController _typeAheadController = TextEditingController();
  final SuggestionsController<DaayitvaMasterBAL> _daayitvaSuggestionsController = SuggestionsController<DaayitvaMasterBAL>();

  SwayamsevakDaayitvaBAL? swDaayitva;

  StaticMasterBAL? _daayitvaForValue;
  int? _levelValue;
  String? _aayaamValue = "";
  String? _gatividhiValue = "";
  String? _geoUnitsValue = "";

  var _startYearCtrl = TextEditingController();
  var _endYearCtrl = TextEditingController();
  TextEditingController _daayitvaController = TextEditingController();

  var _anyamahitiCtrl = TextEditingController();

  List<dynamic>? _sanghaPreritSanstha;
  String? _preritSansthaValue = "";
  var _preritDesgCtrl = TextEditingController();
  var _preritRemarkCtrl = TextEditingController();
  var _othOrgNameCtrl = TextEditingController();
  var _othDesgCtrl = TextEditingController();
  var _othRemarksCtrl = TextEditingController();

  List<AreaOfOperationsBAL> _areaOfOperations = [];

  GeoHierarchyTrail? trail;

  String? _selctedLevel = 'praant';
  String? _selctedLevelName = '';
  String _selctedLevelNames = '';
  List<String?> _selctedLevelNameList = [];
  String? _selectedGeoUnitId;
  int? _selectedLevelId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => _firstData());
  }

  _firstData() async {
    await initData();
    _isCurrent = widget.val == "new";
    int dataID = int.parse(widget.dataID);
    print("dataID :::---- $dataID");
    if (dataID > 0) {
      getSwDetails(widget.swId, widget.daayitvaForID, widget.daayitvaForCode, widget.dataID);
    } else {
      if (!mounted) return;
      setState(() {
        swDaayitva = new SwayamsevakDaayitvaBAL(int.parse(widget.swId), 1, null, null, null, null, "", null, null, null, null, null, null, null, "", "", "", "", "", false, "", "");
      });
      populateAreaDetails();
    }
  }

  Future<void> initData() async {
    final dm = await MyAppGlobals.getLevelLDB();
    isuservasti = dm.isvasti;
    isusermandal = dm.ismandal;

    await _controller.initialize(dm);

    _selectedGeoUnitId = _controller.deepestSelectedGeoUnitId;
    _selectedLevelId = _controller.deepestSelectedLevelId;

    await populateDropdown(userLevelId: dm.levelID);

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    _daayitvaSuggestionsController.dispose();
    _typeAheadController.dispose();
    _startYearCtrl.dispose();
    _endYearCtrl.dispose();
  }

  //////////////////////////////////////////////////////////////////////////////////////

  populateDropdown({int? userLevelId}) async {
    var data = await Statics.getStaticLDB("DaayitvaFor");
    var datanew1 = await Statics.getStaticLDB("Daayitvashreeni");
    var datanew2 = await Statics.getStaticLDB("DaayitvaVayogat");
    var data2 = await Statics.getLevelLDB();
    var data3 = await Statics.getAayamLDB();
    var data4 = await Statics.getGatividhiLDB();
    var data5 = await Statics.getSanghaPreritSanstha("1", null, null);
    //populateDaayitva(_daayitvaValue);

    if (!mounted) return;

    data2.removeWhere((e) => e.levelID == 5);
    // data4.forEach((e) => log(jsonEncode(e.toJson())));
    _allLevels = List.from(data2);

    final _data2 = getFilteredLevels(data2, userLevelId: userLevelId);

    setState(() {
      _daayitvaFor = data;
      _level = _data2;
      _aayam = data3;
      _gatividhi = data4;
      _sanghaPreritSanstha = data5;
      _daayitvashreeni = datanew1;
      _daayitvaVayogat = datanew2;
    });
  }

  List<LevelMasterBAL> getFilteredLevels(List<LevelMasterBAL> list2, {int? userLevelId}) {
    final _userLevelId = userLevelId ?? _controller.ctrlUserLevelId ?? int.tryParse(Statics.userDetails["LevelID"]?.toString() ?? "") ?? (Statics.levelId > 0 ? Statics.levelId : null) ?? 12;

    return SwayamSevakDaayitvaEdit.filterLevelsList(
      levels: list2,
      userLevelId: _userLevelId,
      isuservasti: isuservasti,
      isusermandal: isusermandal,
    );
  }

  //////////////////////////////////////////////////////////////////////////////////////

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    log("_levelValue >>>>>>>> $_levelValue");
    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
    // return;
    if (_isLevelRestricted) {
      Statics.showToast(Statics.getLabel("daayitvaRestrictedMessage"));
      return;
    }
    if (!_formKey.currentState!.validate()) {
      // Invalid!
      if (!_isCurrent && _endYearCtrl.text.trim().isEmpty) {
        Statics.showToast(Statics.getLabel("swayamsevakDaayitvaValidation"), toastLength: Toast.LENGTH_LONG);
        return;
      }
      return;
    }
    if (_daayitvaForValue!.code != "SanghaPreritSansthaa" && _daayitvaForValue!.code != "OtherSocialOrganization" && (_selectedGeoUnitId == null || _selectedGeoUnitId.toString().trim().isEmpty)) {
      Statics.showToast(Statics.getLabel("selectGeoUnit"));
      return;
    }
    if (_daayitvaForValue!.code != "SanghaPreritSansthaa" && _daayitvaForValue!.code != "OtherSocialOrganization" && _selectedLevelId != _levelValue) {
      Statics.showToast(Statics.getLabel("selectGeoUnitAsPerLevel"));
      return;
    }
    if (!_isCurrent && _endYearCtrl.text.trim().isEmpty) {
      Statics.showToast(Statics.getLabel("swayamsevakDaayitvaValidation"), toastLength: Toast.LENGTH_LONG);
      return;
    }
    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
    });
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        await saveSwDetails();
        // await getSwDetails(widget.swId);
      }
    } on Exception catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    } catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    }

    setState(() {
      _isLoading = false;
    });
  }

  void getSwDetails(var swayamsevakID, var daayitvaForID, var daayitvaForCode, var dataID) async {
    setState(() {
      _isFetchingData = true;
    });
    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
    } else {
      log("$swayamsevakID :--- swayamsevakID, $daayitvaForID :- daayitvaForID , $daayitvaForCode :-- daayitvaForCode, $dataID :-- dataID");
      var data = await SwayamsevakProvider().getSwayamSevakDaayitva(swayamsevakID, daayitvaForID, daayitvaForCode, dataID);
      var data1 = await Statics.getStaticLDB("DaayitvaFor");
      // await populateDropdown();

      log(jsonEncode(data.toJson()));

      if (data != null) {
        var data2 = await Statics.getDaayitvaLDB("", "", data.daayitvaID.toString());

        trail = await _controller.getTrailFromGeoUnitId((data.daayitvaGeoUnitID).toString());
        setState(() {});
        if (trail != null) {
          await _controller.setHierarchyFromTrail(trail: trail!);
        }

        if (!mounted) return;
        swDaayitva = data;
        // _daayitvaFor = data1;
        // if (_daayitvaFor != null) {
        _daayitvaForValue = widget.daayitvaForID != null
            ? _daayitvaFor!.indexWhere((p) => p.staticID.toString() == widget.daayitvaForID) > -1
                ? _daayitvaFor![_daayitvaFor!.indexWhere((p) => p.staticID.toString() == widget.daayitvaForID)]
                : null
            : null;
        //}

        _daayitvaValue = swDaayitva!.daayitvaID == null ? null : swDaayitva!.daayitvaID.toString();
        _levelValue = swDaayitva!.levelID == null ? null : swDaayitva!.levelID;
        if (_levelValue != null) populateGeoUnits(_levelValue!);
        _geoUnitsValue = swDaayitva!.daayitvaGeoUnitID == null ? null : swDaayitva!.daayitvaGeoUnitID.toString();
        _daayitvaController.text = data2.isNotEmpty ? data2[0].localizedDaayitvaName : (swDaayitva!.daayitvaName ?? "");
        _startYearCtrl.text = swDaayitva!.startYear == null ? "" : swDaayitva!.startYear.toString();

        _endYearCtrl.text = (swDaayitva!.endYear == null || swDaayitva!.endYear == 0) ? "" : swDaayitva!.endYear.toString();

        _preritSansthaValue = swDaayitva?.sanghaPreritSansthaaID?.toString();

        _gatividhiValue = swDaayitva!.gatividhiID == null ? null : swDaayitva!.gatividhiID.toString();
        _aayaamValue = swDaayitva!.aayaamID == null ? null : swDaayitva!.aayaamID.toString();

        _preritDesgCtrl.text = swDaayitva!.sanghaPreritSansthaaDesignation ?? "";

        _preritRemarkCtrl.text = swDaayitva!.sanghaPreritSansthaaRemark == null ? "" : swDaayitva!.sanghaPreritSansthaaRemark.toString();

        _othOrgNameCtrl.text = swDaayitva!.otherSocialOrganizationName == null ? "" : swDaayitva!.otherSocialOrganizationName.toString();

        _othDesgCtrl.text = swDaayitva!.otherSocialOrganizationDesignation == null ? "" : swDaayitva!.otherSocialOrganizationDesignation.toString();

        _othRemarksCtrl.text = swDaayitva!.otherSocialOrganizationRemark == null ? "" : swDaayitva!.otherSocialOrganizationRemark.toString();

        _isCurrent = swDaayitva!.isCurrent == true ? true : false;

        _anyamahitiCtrl.text = swDaayitva!.anyamahiti ?? "";

        _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID?.toString();
        _selectedLevelId = swDaayitva?.levelID;

        _selectedDaayitvashreeni = _daayitvashreeni != null && _daayitvashreeni!.isNotEmpty ? _daayitvashreeni?.firstWhereOrNull((e) => e.staticID == swDaayitva?.daayitvashreeni) : null;
        _selectedDaayitvaVayogat = _daayitvaVayogat != null && _daayitvaVayogat!.isNotEmpty ? _daayitvaVayogat?.firstWhereOrNull((e) => e.staticID == swDaayitva?.daayitvaVayogat) : null;
        setState(() {});
        await populateAreaDetails();
        if (_isLevelRestricted) {
          Statics.showToast(Statics.getLabel('daayitvaRestrictedMessage'), toastLength: Toast.LENGTH_LONG);
        }
      }
      setState(() {
        _isFetchingData = false;
      });
    }
  }

  populateAreaDetails() async {
    var aoo = await Statics.getStaticLDB("SocialOrganizationAreaOfOperation");
    _areaOfOperations = [];
    var aooArr = swDaayitva == null ? [] : swDaayitva!.areaOfOperationIDs!.split(',');
    for (var data in aoo) {
      _areaOfOperations.add(new AreaOfOperationsBAL(data.staticID, data.code, data.codeForDisplay, (aooArr.contains(data.staticID.toString()) ? true : false)));
    }
  }

  saveSwDetails() async {
    var areaOfOperationIDs = '';

    for (var data in _areaOfOperations) {
      if (data.isSelected!) areaOfOperationIDs = areaOfOperationIDs + data.staticID.toString() + ",";
    }

    if (areaOfOperationIDs.trim() != '') areaOfOperationIDs = areaOfOperationIDs.substring(0, areaOfOperationIDs.length - 1);

    var inputData = json.encode({
      "SwayamsevakID": int.parse(widget.swId),
      "DaayitvaForID": swDaayitva!.daayitvaFor,
      "LevelID": swDaayitva!.levelID,
      "GeoUnitID": _selectedGeoUnitId ?? swDaayitva!.daayitvaGeoUnitID,
      "DaayitvaID":
          //       _daayitvaForValue != null && _daayitvaForValue!.code != "SanghaPreritSansthaa" && _daayitvaForValue!.code != "OtherSocialOrganization"
          //           ?
          _selectedDaayitvaID == "" ? swDaayitva!.daayitvaID : _selectedDaayitvaID,
      "StartYear": swDaayitva!.startYear,
      "EndYear": swDaayitva?.endYear ?? 0,
      "GatividhiID": _daayitvaForValue!.code == "Gatividhi" ? swDaayitva!.gatividhiID : null,
      "AayaamID": _daayitvaForValue!.code == "Aayaam" ? swDaayitva!.aayaamID : null,
      "SanghaPreritSansthaaID": _daayitvaForValue!.code == "SanghaPreritSansthaa" ? swDaayitva!.sanghaPreritSansthaaID : null,
      "SocialOrganizationName": _daayitvaForValue!.code == "OtherSocialOrganization" ? swDaayitva!.otherSocialOrganizationName : null,
      "OtherDesignation": _daayitvaForValue!.code == "SanghaPreritSansthaa"
          ? swDaayitva!.sanghaPreritSansthaaDesignation
          : _daayitvaForValue!.code == "OtherSocialOrganization"
              ? swDaayitva!.otherSocialOrganizationDesignation
              : null,
      "OtherRemark": _daayitvaForValue!.code == "SanghaPreritSansthaa"
          ? swDaayitva!.sanghaPreritSansthaaRemark
          : _daayitvaForValue!.code == "OtherSocialOrganization"
              ? swDaayitva!.otherSocialOrganizationRemark
              : null,
      "IsCurrent": (widget.val == "old" || widget.val == false) ? false : _isCurrent,
      "AreaOfOperationIDs": areaOfOperationIDs,
      "ModifiedBy": Statics.userDetails["userID"].toString(),
      "Daayitvashreeni": _selectedDaayitvashreeni?.staticID,
      "DaayitvaVayogat": _selectedDaayitvaVayogat?.staticID,
      "anyamahiti": _anyamahitiCtrl.text,
    });
    print(inputData);
// print("swDaayitva?.levelID :--- ${swDaayitva?.levelID}");
// print("swDaayitva?.aayaamID :--- ${swDaayitva?.aayaamID}");
// print("swDaayitva?.areaOfOperationIDs :--- ${swDaayitva?.areaOfOperationIDs}");
// print("swDaayitva?.daayitvaFor :--- ${swDaayitva?.daayitvaFor}");
// print("swDaayitva?.daayitvaGeoUnitID :--- ${swDaayitva?.daayitvaGeoUnitID}");
// print("swDaayitva?.daayitvaID :--- ${swDaayitva?.daayitvaID}");
// print("swDaayitva?.daayitvaName :--- ${swDaayitva?.daayitvaName}");
// print("swDaayitva?.gatividhiID :--- ${swDaayitva?.gatividhiID}");
// print("swDaayitva?.isCurrent :--- ${swDaayitva?.isCurrent}");
// print("swDaayitva?.otherSocialOrganizationDesignation :--- ${swDaayitva?.otherSocialOrganizationDesignation}");
// print("swDaayitva?.otherSocialOrganizationRemark :--- ${swDaayitva?.otherSocialOrganizationRemark}");
// print("swDaayitva?.praantID :--- ${swDaayitva?.praantID}");
// print("swDaayitva?.sanghaPreritSansthaaDesignation :--- ${swDaayitva?.sanghaPreritSansthaaDesignation}");
// print("swDaayitva?.sanghaPreritSansthaaRemark :--- ${swDaayitva?.sanghaPreritSansthaaRemark}");
// print("swDaayitva?.sanghaPreritSansthaaID :--- ${swDaayitva?.sanghaPreritSansthaaID}");
// print("swDaayitva?.endYear :--- ${swDaayitva?.endYear}");
// print("swDaayitva?.startYear :--- ${swDaayitva?.startYear}");
// print("swDaayitva?.swayamsevakID :--- ${swDaayitva?.swayamsevakID}");
    var data = await SwayamsevakProvider().saveSwayamsevakDaayitvaForApp(inputData);
    if (!mounted) return;
    if (data != "" && data != "null" && data != "-1") {
      setState(() {
        widget.swId = data;
        widget.onSaveSwDetails(widget.swId);
      });
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      Navigator.pop(context, true);
      return;
    }
    Statics.showToast(Statics.getLabel('unableToSaveData'));
  }

  Future<void> populateGeoUnits(int levelID) async {
    var data4;
    if (levelID == "") {
      data4 = await Statics.getGeoUnitsByLevel(Statics.levels['MahaanagarLevelID']);
    } else
      data4 = await Statics.getGeoUnitsByLevel(levelID.toString());
    if (!mounted) return;
    setState(() {
      _geoUnits = data4;
    });
  }

  Future<List<DaayitvaMasterBAL>> populateDaayitva(String daayitvaId, String pattern) async {
    // log("daayitvaId >>>>>>>> $daayitvaId");
    // log("pattern >>>>>>>> $pattern");
    var data3 = await Statics.getDaayitvaLDB(daayitvaId, pattern, "");
    // data3.forEach((e) => log("pattern >>>>>>>> ${e.toJson()}"));
    return data3;
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
        child: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(20),
            width: Statics.getDeviceSize(context).width,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (_isLevelRestricted)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.shade700, width: 1.5),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.lock_outline, color: Colors.amber.shade900, size: 26),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Statics.getLabel('daayitvaRestrictedTitle'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade900,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  Statics.getLabel('daayitvaRestrictedMessage'),
                                  style: TextStyle(
                                    color: Colors.brown.shade900,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  AbsorbPointer(
                    absorbing: widget.viewType == "ViewMenu" || _isLevelRestricted ? true : false,
                    child: Container(
                      margin: EdgeInsets.all(20),
                      child: Column(
                        spacing: 12,
                        children: [
                          Column(
                            spacing: 12,
                            children: [
                              if (_daayitvaFor != null)
                                DropdownButtonFormField<StaticMasterBAL>(
                                  decoration: textFieldDecor(Statics.getLabel('SelectDaayitvaFor')),
                                  isExpanded: true,
                                  value: _daayitvaForValue == null ? null : _daayitvaForValue,
                                  items: _daayitvaFor!.map((bg) => DropdownMenuItem(value: bg, child: Text(bg.localizedCodeForDisplay))).toList(),
                                  onChanged: (value) async {
                                    log("Selected _daayitvaFor value >>>>> ${value?.toJson()}");
                                    setState(() {
                                      _daayitvaForValue = value;

                                      // Clear previous selection
                                      _daayitvaController.clear();
                                      _daayitvaValue = "";
                                      _selectedDaayitvaID = "";
                                      _selectedDaayitvashreeni = null;
                                      _selectedDaayitvaVayogat = null;
                                    });
                                    await populateDaayitva(
                                      value == null || value!.code == "SanghaPreritSansthaa" || value!.code == "OtherSocialOrganization" ? "" : value!.staticID.toString(),
                                      "",
                                    );
                                    setState(() {});

                                    // NEW — force TypeAheadField to re-run suggestionsCallback with the
                                    // (now empty) current text, against the freshly selected daayitvaFor.
                                    _daayitvaSuggestionsController.refresh();

                                    print(_daayitvaForValue!.ViewOnly);
                                  },
                                  validator: (value) {
                                    if (value == null) return (Statics.getLabel('DaayitvaForValidationMessage'));
                                    return null;
                                  },
                                  onSaved: (value) {
                                    swDaayitva!.daayitvaFor = value!.staticID;
                                    print("field SelectDaayitvaFor :--${value.staticID}");
                                  },
                                ),
                              if (_daayitvaForValue != null)
                                if (_daayitvaForValue!.code == "Aayaam")
                                  DropdownButtonFormField(
                                    decoration: textFieldDecor(Statics.getLabel('SelectAayaam')),
                                    isExpanded: true,
                                    value: _aayaamValue == "" ? null : _aayaamValue,
                                    items: _aayam!.map((bg) => DropdownMenuItem(value: bg.aayaamID.toString(), child: Text(bg.localizedAayaamName))).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _aayaamValue = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) return (Statics.getLabel('AayaamVaidationMessage'));
                                      return null;
                                    },
                                    onSaved: (value) {
                                      if (value != null && value.isNotEmpty) {
                                        swDaayitva!.aayaamID = int.parse(value);
                                        print("field SelectAayaam :--${value}");
                                      } else {
                                        swDaayitva!.aayaamID = null;
                                      }
                                    },
                                  )
                                else if (_daayitvaForValue!.code == "Gatividhi")
                                  DropdownButtonFormField(
                                    decoration: textFieldDecor(Statics.getLabel('SelectGatividhi')),
                                    isExpanded: true,
                                    value: _gatividhiValue == "" ? null : _gatividhiValue,
                                    items: _gatividhi!.map((bg) => DropdownMenuItem(value: bg.gatividhiID.toString(), child: Text(bg.localizedGatividhiName))).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _gatividhiValue = value;
                                        _selectedDaayitvashreeni = null;
                                        _selectedDaayitvaVayogat = null;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) return (Statics.getLabel('GaitividhiVaidationMessage'));
                                      return null;
                                    },
                                    onSaved: (value) {
                                      if (value != null && value.isNotEmpty) {
                                        swDaayitva!.gatividhiID = int.parse(value);
                                        print("field SelectGatividhi :--${value}");
                                      } else {
                                        swDaayitva!.gatividhiID = null;
                                      }
                                    },
                                  ),

                              if (_daayitvaForValue != null)
                                if (_daayitvaForValue!.code != "SanghaPreritSansthaa" && _daayitvaForValue!.code != "OtherSocialOrganization")
                                  Column(
                                    spacing: 10,
                                    children: [
                                      SizedBox(height: 10),
                                      if (_isLevelRestricted)
                                        InputDecorator(
                                          decoration: InputDecoration(
                                            labelText: Statics.getLabel('SelectLevel'),
                                            prefixIcon: Icon(Icons.lock, color: Colors.amber.shade800),
                                            suffixIcon: Tooltip(
                                              message: Statics.getLabel('daayitvaRestrictedMessage'),
                                              child: Icon(Icons.info_outline, color: Colors.amber.shade800),
                                            ),
                                            filled: true,
                                            fillColor: Colors.amber.shade50.withValues(alpha: 0.3),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(4),
                                              borderSide: BorderSide(color: Colors.amber.shade400),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(4),
                                              borderSide: BorderSide(color: Colors.amber.shade400),
                                            ),
                                          ),
                                          child: Text(
                                            _getRestrictedLevelDisplayName(_levelValue),
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16,
                                            ),
                                          ),
                                        )
                                      else
                                        DropdownButtonFormField(
                                          decoration: textFieldDecor(Statics.getLabel('SelectLevel')),
                                          isExpanded: true,
                                          value: (_level != null && _level!.any((bg) => bg.levelID == _levelValue)) ? _levelValue : null,
                                          items: (_level ?? [])
                                              .map(
                                                (bg) => DropdownMenuItem(
                                                  value: bg.levelID,
                                                  child: Text(
                                                    bg.levelID == 13
                                                        ? Statics.getLabel("upnagarUpkhanda", returnKey: true)
                                                        : bg.levelID == 6
                                                            ? Statics.getLabel("Nagar/Taluka", returnKey: true)
                                                            : bg.levelName == "Akhil Bhaaratiya"
                                                                ? Statics.getLabel("AkhilBhaaratiya", returnKey: true)
                                                                : (bg.localizedLevelName.isNotEmpty ? bg.localizedLevelName : bg.levelName!),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) async {
                                            _selectedGeoUnitId = null;
                                            _levelValue = value;
                                            if (value != null && value > 8 && value < 12)
                                              await populateGeoUnits(value);
                                            else
                                              await _controller.loadHierarchyForUser(
                                                  fetchMode: value == 2
                                                      ? GeoHierarchyFetchMode.vastiOnly
                                                      : (value == 3 || value == 4)
                                                          ? GeoHierarchyFetchMode.mandalOnly
                                                          : value == 13
                                                              ? GeoHierarchyFetchMode.upnagarOnly
                                                              : GeoHierarchyFetchMode.all);
                                            _lblValue = value == "1" ? "Shaakhaa/Saaptaahik/Maasik/Mandali" : "SelectLevelName";
                                            setState(() {});

                                            _selectedGeoUnitId = _controller.deepestSelectedGeoUnitId;
                                            _selectedLevelId = _controller.deepestSelectedLevelId;
                                            setState(() {});
                                            log("_levelValue >>>>>>>> $_levelValue");
                                            log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                                          },
                                          validator: (value) {
                                            if (value == null) return (Statics.getLabel('LevelValidationMessage'));
                                            return null;
                                          },
                                          onSaved: (value) {
                                            if (value != null) {
                                              swDaayitva!.levelID = value as int?;
                                              print("field SelectLevel :--${value}");
                                            } else {
                                              swDaayitva!.levelID = null;
                                            }
                                          },
                                        ),

                                      ///
                                      _buildExpansionPanel(),

                                      ///

                                      // DropdownButtonFormField(
                                      //   decoration: InputDecoration(labelText: Statics.getLabel(_lblValue == "" ? 'SelectLevelName' : _lblValue!)),
                                      //   isExpanded: true,
                                      //   value: _geoUnitsValue == ""
                                      //       ? null
                                      //       : _geoUnits != null
                                      //           ? _geoUnits!.indexWhere((p) => p.geoUnitID.toString() == _geoUnitsValue) > -1
                                      //               ? _geoUnitsValue
                                      //               : null
                                      //           : null,
                                      //   items: _geoUnits!.map((bg) => DropdownMenuItem(value: bg.geoUnitID.toString(), child: Text(bg.name!))).toList(),
                                      //   onChanged: (value) {
                                      //     setState(() {
                                      //       _geoUnitsValue = value;
                                      //     });
                                      //   },
                                      //   validator: (value) {
                                      //     if (value == null || value.isEmpty) return (Statics.getLabel('GeoUnitValidationMessage'));
                                      //     return null;
                                      //   },
                                      //   onSaved: (value) {
                                      //     if (value != null && value.isNotEmpty) {
                                      //       swDaayitva!.daayitvaGeoUnitID = int.parse(value);
                                      //       print("field SelectLevelName :--${value}");
                                      //     } else
                                      //       swDaayitva!.daayitvaGeoUnitID = null;
                                      //   },
                                      // ),
                                      Row(
                                        children: [
                                          Container(
                                            width: Statics.getDeviceSize(context).width * 0.63,
                                            child: TypeAheadField<DaayitvaMasterBAL>(
                                              controller: _daayitvaController,
                                              suggestionsController: _daayitvaSuggestionsController,
                                              builder: (ctx, controller, focusNode) {
                                                return TextFormField(
                                                  controller: _daayitvaController,
                                                  focusNode: focusNode,
                                                  decoration: textFieldDecor(Statics.getLabel('SelectDaayitva')),
                                                  /*decoration: InputDecoration(
                                                    isDense: true,
                                                    border: UnderlineInputBorder(),
                                                    labelText: Statics.getLabel('SelectDaayitva'),
                                                  ),*/
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) return Statics.getLabel("SelectDaayitvaLable");
                                                    return null;
                                                  },
                                                );
                                              },
                                              suggestionsCallback: (pattern) {
                                                _daayitvaValue = "";
                                                return populateDaayitva(
                                                  _daayitvaForValue == null || _daayitvaForValue!.code == "SanghaPreritSansthaa" || _daayitvaForValue!.code == "OtherSocialOrganization"
                                                      ? ""
                                                      : _daayitvaForValue!.staticID.toString(),
                                                  pattern,
                                                );
                                              },
                                              itemBuilder: (context, suggestion) {
                                                return ListTile(
                                                  title: Text(suggestion.localizedDaayitvaName),
                                                );
                                              },
                                              onSelected: (suggestion) {
                                                setState(() {
                                                  _daayitvaController.text = suggestion.localizedDaayitvaName;
                                                  _daayitvaValue = suggestion.daayitvaID.toString();
                                                  _selectedDaayitvaID = suggestion.daayitvaID.toString();
                                                  print("field SelectDaayitva name :--${suggestion.daayitvaName}");
                                                  print("field SelectDaayitva ID :--${_daayitvaValue}");
                                                });
                                              },
                                            ),
                                          ),
                                          IconButton(
                                            color: Colors.purple,
                                            onPressed: () {
                                              setState(() {
                                                _daayitvaController.text = "";
                                                _daayitvaValue = "";
                                                _selectedDaayitvaID = ""; // Reset the class level variable
                                              });
                                            },
                                            icon: Icon(Icons.cancel),
                                          ),
                                        ],
                                      ),
                                      if (_daayitvaForValue!.code == "Sangha" && (_levelValue ?? 0) > 3) ...[
                                        SizedBox(height: 12),
                                        DropdownButtonFormField<StaticMasterBAL>(
                                          decoration: textFieldDecor(Statics.getLabel('Daayitvashreeni')),
                                          isExpanded: true,
                                          value: _selectedDaayitvashreeni,
                                          items: _daayitvashreeni!.map((bg) => DropdownMenuItem(value: bg, child: Text(bg.codeForDisplay!))).toList(),
                                          onChanged: (value) async {
                                            setState(() {
                                              _selectedDaayitvashreeni = value;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null) return (Statics.getLabel('DaayitvashreeniValidationMessage'));
                                            return null;
                                          },
                                          onSaved: (value) {
                                            swDaayitva!.daayitvashreeni = value!.staticID;
                                            print("field SelectDaayitvashreeni :--${value.staticID}");
                                          },
                                        ),
                                        DropdownButtonFormField<StaticMasterBAL>(
                                          decoration: textFieldDecor(Statics.getLabel('DaayitvaVayogat')),
                                          isExpanded: true,
                                          value: _selectedDaayitvaVayogat,
                                          items: _daayitvaVayogat!.map((bg) => DropdownMenuItem(value: bg, child: Text(bg.codeForDisplay!))).toList(),
                                          onChanged: (value) async {
                                            setState(() {
                                              _selectedDaayitvaVayogat = value;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null) return (Statics.getLabel('DaayitvaVayogatValidationMessage'));
                                            return null;
                                          },
                                          onSaved: (value) {
                                            swDaayitva!.daayitvaVayogat = value!.staticID;
                                            print("field SelectDaayitvaVayogat :--${value.staticID}");
                                          },
                                        ),
                                      ]
                                    ],
                                  ),
                              // if (_daayitvaForValue != null)
                              //   if (_daayitvaForValue!.code != "SanghaPreritSansthaa" && _daayitvaForValue!.code != "OtherSocialOrganization")
                              //     // Row(
                              //     //   children: [
                              //     //     Container(
                              //     //       width: Statics.getDeviceSize(context).width * 0.63,
                              //     //       child: TypeAheadField<DaayitvaMasterBAL>(
                              //     //         controller: _daayitvaController,
                              //     //         builder: (context, controller, focusNode) {
                              //     //           return TextField(
                              //     //               controller: _daayitvaController,
                              //     //               focusNode: focusNode,
                              //     //               decoration: InputDecoration(
                              //     //                 isDense: true,
                              //     //                 border: UnderlineInputBorder(),
                              //     //                 labelText: Statics.getLabel('SelectDaayitva'),
                              //     //               )
                              //     //           );
                              //     //         },
                              //     //         // textFieldConfiguration:
                              //     //         //     TextFieldConfiguration(
                              //     //         //         controller:
                              //     //         //             this._daayitvaController,
                              //     //         //         decoration: InputDecoration(
                              //     //         //             labelText: Statics.getLabel(
                              //     //         //                 'SelectDaayitva'))),
                              //     //         suggestionsCallback: (pattern) {
                              //     //           this._daayitvaValue = "";
                              //     //           return populateDaayitva(
                              //     //               _daayitvaForValue == null ||
                              //     //                       _daayitvaForValue!.code == "SanghaPreritSansthaa" ||
                              //     //                       _daayitvaForValue!.code == "OtherSocialOrganization"
                              //     //                   ? ""
                              //     //                   : _daayitvaForValue!.staticID.toString(),
                              //     //               pattern);
                              //     //         },
                              //     //         itemBuilder: (context, suggestion) {
                              //     //           return ListTile(
                              //     //             title: Text(suggestion.localizedDaayitvaName),
                              //     //           );
                              //     //         },
                              //     //         // validator: (value) {
                              //     //         //   if ((value.isEmpty ||
                              //     //         //       _daayitvaValue == null ||
                              //     //         //       _daayitvaValue.isEmpty)) {
                              //     //         //     return Statics.getLabel(
                              //     //         //         'DaayitvaValidationMessage');
                              //     //         //   }
                              //     //         //   return null;
                              //     //         // },
                              //     //         // transitionBuilder: (context,
                              //     //         //     suggestionsBox, controller) {
                              //     //         //   return suggestionsBox;
                              //     //         // },
                              //     //         onSelected: (suggestion) {
                              //     //           this._daayitvaController.text = suggestion.localizedDaayitvaName;
                              //     //           _daayitvaValue = suggestion.daayitvaID.toString();
                              //     //           print("field SelectDaayitva name :--${suggestion.daayitvaName}");
                              //     //           print("field SelectDaayitva ID :--${_daayitvaValue}");
                              //     //
                              //     //         },
                              //     //         // onSaved: (value) {
                              //     //         //   if (_daayitvaValue != null &&
                              //     //         //       _daayitvaValue.isNotEmpty)
                              //     //         //     swDaayitva!.daayitvaID =
                              //     //         //         int.parse(_daayitvaValue);
                              //     //         //   else
                              //     //         //     swDaayitva!.daayitvaID = null;
                              //     //         // },
                              //     //       ),
                              //     //     ),
                              //     //     IconButton(
                              //     //         color: Colors.purple,
                              //     //         onPressed: () {
                              //     //           setState(() {
                              //     //             this._daayitvaController.text = "";
                              //     //             _daayitvaValue = "";
                              //     //           });
                              //     //         },
                              //     //         icon: Icon(Icons.cancel)),
                              //     //   ],
                              //     // ),
                              //     // Row(
                              //     //   children: [
                              //     //     Container(
                              //     //       width: Statics.getDeviceSize(context).width * 0.63,
                              //     //       child: TypeAheadField<DaayitvaMasterBAL>(
                              //     //         controller: _daayitvaController,
                              //     //         builder: (context, controller, focusNode) {
                              //     //           return TextField(
                              //     //             controller: _daayitvaController,
                              //     //             focusNode: focusNode,
                              //     //             decoration: InputDecoration(
                              //     //               isDense: true,
                              //     //               border: UnderlineInputBorder(),
                              //     //               labelText: Statics.getLabel('SelectDaayitva'),
                              //     //             ),
                              //     //           );
                              //     //         },
                              //     //         suggestionsCallback: (pattern) {
                              //     //           _daayitvaValue = "";
                              //     //           return populateDaayitva(
                              //     //               _daayitvaForValue == null ||
                              //     //                   _daayitvaForValue!.code == "SanghaPreritSansthaa" ||
                              //     //                   _daayitvaForValue!.code == "OtherSocialOrganization"
                              //     //                   ? ""
                              //     //                   : _daayitvaForValue!.staticID.toString(),
                              //     //               pattern
                              //     //           );
                              //     //         },
                              //     //         itemBuilder: (context, suggestion) {
                              //     //           return ListTile(
                              //     //             title: Text(suggestion.localizedDaayitvaName),
                              //     //           );
                              //     //         },
                              //     //         onSelected: (suggestion) {
                              //     //           setState(() {
                              //     //             _daayitvaController.text = suggestion.localizedDaayitvaName;
                              //     //             _daayitvaValue = suggestion.daayitvaID.toString();
                              //     //             print("field SelectDaayitva name :--${suggestion.daayitvaName}");
                              //     //             print("field SelectDaayitva ID :--${_daayitvaValue}");
                              //     //           });
                              //     //         },
                              //     //       ),
                              //     //     ),
                              //     //     IconButton(
                              //     //         color: Colors.purple,
                              //     //         onPressed: () {
                              //     //           setState(() {
                              //     //             _daayitvaController.text = "";
                              //     //             _daayitvaValue = "";
                              //     //           });
                              //     //         },
                              //     //         icon: Icon(Icons.cancel)
                              //     //     ),
                              //     //   ],
                              //     // ),
                              //     Row(
                              //       children: [
                              //         Container(
                              //           width: Statics.getDeviceSize(context).width * 0.63,
                              //           child: TypeAheadField<DaayitvaMasterBAL>(
                              //             controller: _daayitvaController,
                              //             builder: (context, controller, focusNode) {
                              //               return TextField(
                              //                 controller: _daayitvaController,
                              //                 focusNode: focusNode,
                              //                 decoration: InputDecoration(
                              //                   isDense: true,
                              //                   border: UnderlineInputBorder(),
                              //                   labelText: Statics.getLabel('SelectDaayitva'),
                              //                 ),
                              //               );
                              //             },
                              //             suggestionsCallback: (pattern) {
                              //               _daayitvaValue = "";
                              //               return populateDaayitva(
                              //                 _daayitvaForValue == null || _daayitvaForValue!.code == "SanghaPreritSansthaa" || _daayitvaForValue!.code == "OtherSocialOrganization"
                              //                     ? ""
                              //                     : _daayitvaForValue!.staticID.toString(),
                              //                 pattern,
                              //               );
                              //             },
                              //             itemBuilder: (context, suggestion) {
                              //               return ListTile(
                              //                 title: Text(suggestion.localizedDaayitvaName),
                              //               );
                              //             },
                              //             onSelected: (suggestion) {
                              //               setState(() {
                              //                 _daayitvaController.text = suggestion.localizedDaayitvaName;
                              //                 _daayitvaValue = suggestion.daayitvaID.toString();
                              //                 _selectedDaayitvaID = suggestion.daayitvaID.toString();
                              //                 print("field SelectDaayitva name :--${suggestion.daayitvaName}");
                              //                 print("field SelectDaayitva ID :--${_daayitvaValue}");
                              //               });
                              //             },
                              //           ),
                              //         ),
                              //         IconButton(
                              //           color: Colors.purple,
                              //           onPressed: () {
                              //             setState(() {
                              //               _daayitvaController.text = "";
                              //               _daayitvaValue = "";
                              //               _selectedDaayitvaID = ""; // Reset the class level variable
                              //             });
                              //           },
                              //           icon: Icon(Icons.cancel),
                              //         ),
                              //       ],
                              //     ),
                              if (_daayitvaForValue != null)
                                if (_daayitvaForValue!.code == "SanghaPreritSansthaa")
                                  Column(
                                    spacing: 10,
                                    children: [
                                      // Legend(
                                      //     legendString: 'Sangha-PreritSansthaa',
                                      //     fontsize: 18),
                                      DropdownButtonFormField<dynamic>(
                                        decoration: textFieldDecor(Statics.getLabel('SansthaaName')),
                                        isExpanded: true,
                                        value: _preritSansthaValue == "" ? null : _preritSansthaValue,
                                        items: _sanghaPreritSanstha!.map((bg) => DropdownMenuItem(value: bg["SanghaPreritSansthaaID"].toString(), child: Text(bg["SansthaaName"]))).toList(),
                                        onChanged: (value) {
                                          setState(() {
                                            _preritSansthaValue = value;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) return (Statics.getLabel('SansthaaValidationMessage'));
                                          return null;
                                        },
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty) {
                                            swDaayitva!.sanghaPreritSansthaaID = int.parse(value);
                                            print("field SansthaaName sanghaPreritSansthaaID :--${swDaayitva!.sanghaPreritSansthaaID}");
                                          } else
                                            swDaayitva!.sanghaPreritSansthaaID = null;
                                        },
                                      ),
                                      TextFormField(
                                        textInputAction: TextInputAction.next,
                                        controller: _preritDesgCtrl,
                                        decoration: textFieldDecor(Statics.getLabel('Designation')),
                                        keyboardType: TextInputType.text,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) return (Statics.getLabel('DesignationValidationMessage'));
                                          return null;
                                        },
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty) {
                                            swDaayitva!.sanghaPreritSansthaaDesignation = value;
                                            print("field SansthaaName sanghaPreritSansthaaDesignation :--${swDaayitva!.sanghaPreritSansthaaID}");
                                          } else
                                            swDaayitva!.sanghaPreritSansthaaDesignation = null;
                                        },
                                      ),
                                      TextFormField(
                                        textInputAction: TextInputAction.next,
                                        controller: _preritRemarkCtrl,
                                        decoration: InputDecoration(labelText: Statics.getLabel('Remarks')),
                                        keyboardType: TextInputType.text,
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty)
                                            swDaayitva!.sanghaPreritSansthaaRemark = value;
                                          else
                                            swDaayitva!.sanghaPreritSansthaaRemark = null;
                                        },
                                      ),
                                    ],
                                  ),
                              if (_daayitvaForValue != null)
                                if (_daayitvaForValue!.code == "OtherSocialOrganization")
                                  Column(
                                    spacing: 10,
                                    children: [
                                      // Legend(
                                      //     legendString:
                                      //         'OtherSocialOrganization',
                                      //     fontsize: 18),
                                      TextFormField(
                                        textInputAction: TextInputAction.next,
                                        controller: _othOrgNameCtrl,
                                        decoration: textFieldDecor(Statics.getLabel('SansthaaName')),
                                        keyboardType: TextInputType.text,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) return (Statics.getLabel('DesignationValidationMessage'));
                                          return null;
                                        },
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty) {
                                            swDaayitva!.otherSocialOrganizationName = value;
                                            print("field SansthaaName otherSocialOrganizationName :--${swDaayitva!.sanghaPreritSansthaaID}");
                                          } else
                                            swDaayitva!.otherSocialOrganizationName = null;
                                        },
                                      ),
                                      TextFormField(
                                        textInputAction: TextInputAction.next,
                                        controller: _othDesgCtrl,
                                        decoration: textFieldDecor(Statics.getLabel('Designation')),
                                        keyboardType: TextInputType.text,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) return (Statics.getLabel('OrganizationNameValidationMessage'));
                                          return null;
                                        },
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty)
                                            swDaayitva!.otherSocialOrganizationDesignation = value;
                                          else
                                            swDaayitva!.otherSocialOrganizationDesignation = null;
                                        },
                                      ),
                                      TextFormField(
                                        textInputAction: TextInputAction.next,
                                        controller: _othRemarksCtrl,
                                        decoration: InputDecoration(labelText: Statics.getLabel('Remarks')),
                                        keyboardType: TextInputType.text,
                                        onSaved: (value) {
                                          if (value != null && value.isNotEmpty)
                                            swDaayitva!.otherSocialOrganizationRemark = value;
                                          else
                                            swDaayitva!.otherSocialOrganizationRemark = null;
                                        },
                                      ),
                                      SizedBox(height: 10),
                                      Legend(legendString: 'AreaOfOperations', fontsize: 16),
                                      Container(
                                        width: Statics.getDeviceSize(context).width * 0.8,
                                        height: Statics.getDeviceSize(context).height * 0.3,
                                        child: ListView(
                                          children: _areaOfOperations.map((area) {
                                            return new CheckboxListTile(
                                              controlAffinity: ListTileControlAffinity.leading,
                                              title: new Text(area.codeForDisplay!),
                                              value: area.isSelected,
                                              activeColor: Colors.purple,
                                              checkColor: Colors.white,
                                              onChanged: (bool? value) {
                                                setState(() {
                                                  area.isSelected = value;
                                                });
                                              },
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                              SizedBox(height: 12),
                              TextFormField(
                                textInputAction: TextInputAction.next,
                                controller: _startYearCtrl,
                                decoration: textFieldDecor(Statics.getLabel('StartYear'), helperText: "${Statics.getLabel("example")}. 2022"),
                                keyboardType: TextInputType.number,
                                inputFormatters: [YearInputFormatter(maxYearController: (_endYearCtrl.text.isNotEmpty && _endYearCtrl.text != "0") ? _endYearCtrl : null)],
                                maxLength: 4,
                                validator: (value) {
                                  if (value == null || value.isEmpty || value.length < 4) {
                                    return (Statics.getLabel('ValidStartYearValidationMessage'));
                                  }
                                  final startYear = int.tryParse(value);
                                  if (startYear == null || startYear > DateTime.now().year) {
                                    return (Statics.getLabel('ValidStartYearValidationMessage'));
                                  }
                                  final endYear = int.tryParse(_endYearCtrl.text.trim());
                                  if (endYear != null && endYear < startYear) {
                                    return (Statics.getLabel('EndYearLessThanStartYearValidationMessage'));
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty)
                                    swDaayitva!.startYear = int.parse(value);
                                  else
                                    swDaayitva!.startYear = null;
                                },
                              ),
                              if (((widget.val == "old" || widget.val == false) || (widget.val == true && !_isCurrent)) && (widget.viewType == "EditMenu" || widget.viewType == "ViewMenu"))
                                TextFormField(
                                  textInputAction: TextInputAction.next,
                                  controller: _endYearCtrl,
                                  decoration: textFieldDecor(Statics.getLabel('EndYear'), helperText: "${Statics.getLabel("example")}. 2023"),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [YearInputFormatter(minYearController: (_startYearCtrl.text.isNotEmpty && _startYearCtrl.text != "0") ? _startYearCtrl : null)],
                                  maxLength: 4,
                                  validator: _isCurrent
                                      ? null
                                      : (value) {
                                          if (value == null || value.isEmpty || value.length < 4) {
                                            return (Statics.getLabel('ValidEndYearValidationMessage'));
                                          }
                                          final endYear = int.tryParse(value);
                                          if (endYear == null || endYear > DateTime.now().year) {
                                            return (Statics.getLabel('ValidEndYearValidationMessage'));
                                          }
                                          final startYear = int.tryParse(_startYearCtrl.text.trim());
                                          if (startYear != null && endYear < startYear) {
                                            return (Statics.getLabel('EndYearLessThanStartYearValidationMessage'));
                                          }
                                          return null;
                                        },
                                  onSaved: (value) {
                                    if (value != null && value.isNotEmpty)
                                      swDaayitva!.endYear = int.parse(value);
                                    else
                                      swDaayitva!.endYear = 0;
                                  },
                                ),
                              TextFormField(
                                textInputAction: TextInputAction.next,
                                controller: _anyamahitiCtrl,
                                decoration: InputDecoration(labelText: Statics.getLabel('OtherInfo')),
                                keyboardType: TextInputType.text,
                                maxLines: null,
                                minLines: 1,
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty)
                                    swDaayitva!.anyamahiti = value;
                                  else
                                    swDaayitva!.anyamahiti = '';
                                },
                              ),
                              SizedBox(),
                              if ((widget.val == "new" || widget.val == true) && (widget.viewType == "EditMenu" || widget.viewType == "ViewMenu"))
                                SizedBox(
                                  width: Statics.getDeviceSize(context).width * 0.8,
                                  child: CheckboxListTile(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 0),
                                    controlAffinity: ListTileControlAffinity.leading,
                                    title: Text(Statics.getLabel('IsCurrent'), style: TextStyle(fontSize: 15)),
                                    checkColor: Colors.white,
                                    activeColor: Colors.purple,
                                    value: _isCurrent,
                                    onChanged: // null,
                                        (value) {
                                      setState(() {
                                        _isCurrent = value!;
                                      });
                                    },
                                  ),
                                ),
                            ],
                          ),
                          if (_isLoading)
                            CircularProgressIndicator()
                          else if (int.parse(widget.swId) == 0)
                            Text(Statics.getLabel('saveBasicInfo'))
                          else if (widget.viewType == "ViewMenu")
                            Text(Statics.getLabel('canNotMakeChanges'))
                          else if (_isLevelRestricted)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.amber.shade400),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.lock_outline, color: Colors.amber.shade900, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    Statics.getLabel('canNotMakeChanges'),
                                    style: TextStyle(
                                      color: Colors.amber.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            MaterialButton(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              padding: EdgeInsets.symmetric(
                                horizontal: 58,
                                vertical: 8,
                              ),
                              color: Theme.of(context).primaryColor,
                              textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                              onPressed: _submit,
                              child: Text(
                                Statics.getLabel('Submit'),
                                style: TextStyle(fontSize: 23),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        inAsyncCall: _isFetchingData);
  }

  Widget _buildExpansionPanel() {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<GeoHierarchyController>(builder: (_, ctrl, __) {
        return Container(
          margin: EdgeInsets.all(10),
          child: Column(
            children: [
              if ((_levelValue ?? 0) > 8 && (_levelValue ?? 0) < 13 && _geoUnits != null)
                DropdownButtonFormField(
                  decoration: textFieldDecor(Statics.getLabel(_lblValue == "" ? 'SelectLevelName' : _lblValue!)),
                  isExpanded: true,
                  value: _geoUnitsValue == ""
                      ? null
                      : _geoUnits != null
                          ? _geoUnits!.indexWhere((p) => p.geoUnitID.toString() == _geoUnitsValue) > -1
                              ? _geoUnitsValue
                              : null
                          : null,
                  items: _geoUnits!.map((bg) => DropdownMenuItem(value: bg.geoUnitID.toString(), child: Text(bg.localizedGeoUnitName))).toList(),
                  onChanged: (value) {
                    final selectedItem = _geoUnits!.firstWhere((bg) => bg.geoUnitID.toString() == value);
                    setState(() {
                      _geoUnitsValue = value;
                      _selectedGeoUnitId = value;

                      _selectedLevelId = selectedItem.levelID;

                      // _linkedVibhaagValue = value;
                      _selctedLevel = _lblValue;
                      _selctedLevelName = selectedItem.localizedGeoUnitName;
                    });
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) return (Statics.getLabel('GeoUnitValidationMessage'));
                    return null;
                  },
                  onSaved: (value) {
                    if (value != null && value.isNotEmpty) {
                      swDaayitva!.daayitvaGeoUnitID = int.parse(value);
                      print("field SelectLevelName :--${value}");
                    } else
                      swDaayitva!.daayitvaGeoUnitID = null;
                  },
                ),
              if (_levelValue != null && ((_levelValue ?? 0) < 9 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Vibhaag))
                GeoDropdownWidget(
                  level: GeoLevel.Vibhaag,
                  title: 'Vibhaag',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 8;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && ((_levelValue ?? 0) < 8 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Bhaag))
                GeoDropdownWidget(
                  level: GeoLevel.Bhaag,
                  title: 'Bhaag',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 7;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && ((_levelValue ?? 0) < 7 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Nagar))
                GeoDropdownWidget(
                  level: GeoLevel.Nagar,
                  title: 'Nagar',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 6;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              /// CONDITIONAL
              if (_levelValue != null && ((_levelValue ?? 0) < 6 || _levelValue == 13) && ctrl.hasItems(GeoLevel.upnagarUpkhanda))
                GeoDropdownWidget(
                  level: GeoLevel.upnagarUpkhanda,
                  title: 'upnagarUpkhanda',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 13;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && (_levelValue ?? 0) < 5 && ctrl.hasItems(GeoLevel.Mandal))
                GeoDropdownWidget(
                  level: GeoLevel.Mandal,
                  title: 'Mandal',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 4;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && (_levelValue ?? 0) < 4 && ctrl.hasItems(GeoLevel.Graam))
                GeoDropdownWidget(
                  level: GeoLevel.Graam,
                  title: 'Graam',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 3;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && (_levelValue ?? 0) < 3 && ctrl.hasItems(GeoLevel.Vasti))
                GeoDropdownWidget(
                  level: GeoLevel.Vasti,
                  title: 'Vasti',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 2;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),

              if (_levelValue != null && (_levelValue ?? 0) < 2 && ctrl.hasItems(GeoLevel.Shaakhaa))
                GeoDropdownWidget(
                  level: GeoLevel.Shaakhaa,
                  title: 'Shaakhaa',
                  isRequired: true,
                  controller: ctrl,
                  onChanged: (v) => setState(() {
                    swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString());
                    _selectedGeoUnitId = swDaayitva?.daayitvaGeoUnitID.toString() ?? '';
                    _selectedLevelId = 1;
                    log("_selectedLevelId >>>>>>>> $_selectedLevelId");
                  }),
                ),
            ],
          ),
        );
      }),
    );
  }
}

/*

            if (_levelValue != null && ((_levelValue ?? 0) < 9 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Vibhaag))
              GeoDropdownWidget(
                level: GeoLevel.Vibhaag,
                title: 'Vibhaag',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString())),
              ),

            if (_levelValue != null && ((_levelValue ?? 0) < 8 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Bhaag))
              GeoDropdownWidget(
                level: GeoLevel.Bhaag,
                title: 'Bhaag',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = int.tryParse(v.toString())),
              ),

            if (_levelValue != null && ((_levelValue ?? 0) < 7 || (_levelValue ?? 0) > 12) && ctrl.hasItems(GeoLevel.Nagar))
              GeoDropdownWidget(
                level: GeoLevel.Nagar,
                title: 'Nagar',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),

            /// CONDITIONAL
            if (_levelValue != null && ((_levelValue ?? 0) < 6 || _levelValue == 13) && ctrl.hasItems(GeoLevel.upnagarUpkhanda))
              GeoDropdownWidget(
                level: GeoLevel.upnagarUpkhanda,
                title: 'upnagarUpkhanda',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),

            if (_levelValue != null && (_levelValue ?? 0) < 5 && ctrl.hasItems(GeoLevel.Mandal))
              GeoDropdownWidget(
                level: GeoLevel.Mandal,
                title: 'Mandal',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),

            if (_levelValue != null && (_levelValue ?? 0) < 4 && ctrl.hasItems(GeoLevel.Graam))
              GeoDropdownWidget(
                level: GeoLevel.Graam,
                title: 'Graam',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),

            if (_levelValue != null && (_levelValue ?? 0) < 3 && ctrl.hasItems(GeoLevel.Vasti))
              GeoDropdownWidget(
                level: GeoLevel.Vasti,
                title: 'Vasti',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),

            if (_levelValue != null && (_levelValue ?? 0) < 2 && ctrl.hasItems(GeoLevel.Shaakhaa))
              GeoDropdownWidget(
                level: GeoLevel.Shaakhaa,
                title: 'Shaakhaa',
                controller: ctrl,
                onChanged: (v) => setState(() => swDaayitva?.daayitvaGeoUnitID = v),
              ),
*/
