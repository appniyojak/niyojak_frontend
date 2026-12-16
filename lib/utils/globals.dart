import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niyojak_prod/models/response_model/dropdown_level_responsemodel.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../helpers/database_helper.dart';
import '../helpers/static_data.dart' as Statics;
import '../providers/bals.dart';

//----------------From db----------------//
DropDownModel? ddm;
int? userLevelId;
int? userGeoUnitId;
int? userparentMahanagar;
int? userparentVibhag;
int? userparentBhaag;
int? userparentNagarid;
int? userparentUpanagarid;
int? userparentMandalid;
int? userParentGramid;
int? userParentVastiid;
int? isuservasti;
int? isusermandal;

GeoSelection prepareSelection(DropDownModel dm) {
  return GeoSelection(
    mahaanagar: (dm.parentMahaanagarID ?? '').toString(),
    vibhaag: (dm.parentVibhaagID ?? '').toString(),
    bhaag: (dm.parentBhaagID ?? '').toString(),
    nagar: (dm.parentNagarID ?? '').toString(),
    upnagar: (dm.parentUpaNagarID ?? '').toString(),
    mandal: (dm.parentMandalID ?? '').toString(),
    graam: (dm.parentGraamID ?? '').toString(),
    vasti: (dm.parentVastiID ?? '').toString(),
  );
}

List<Map<String, dynamic>> karyakramLevelsListForSadbhav = [
  {"${Statics.getLabel("Bhaag")}": 1},
  {"${Statics.getLabel("railwayStation")}": 2},
  {"${Statics.getLabel("Shahar")}": 3},
  {"${Statics.getLabel("other")}": 4},
  {"${Statics.getLabel("Nagar")}": 5},
  {"${Statics.getLabel("upnagarUpkhanda")}": 6},
  {"${Statics.getLabel("Mandal")}": 7},
];

List<Map<String, dynamic>> karyakramLevelsList = [
  {"${Statics.getLabel("Bhaag")}": 1},
  // {"${Statics.getLabel("railwayStation")}": 2},
  // {"${Statics.getLabel("Shahar")}": 3},
  {"${Statics.getLabel("other")}": 4},
  {"${Statics.getLabel("Nagar")}": 5},
  {"${Statics.getLabel("upnagarUpkhanda")}": 6},
  {"${Statics.getLabel("Mandal")}": 7},
];

List<Map<String, dynamic>> getFilteredKaryakramLevels(int levelId, {bool isSadbhav = false}) {
  Map<int, String> levelMap = {
    1: "Bhaag",
    if (isSadbhav) 2: "railwayStation",
    if (isSadbhav) 3: "Shahar",
    4: "other",
    5: "Nagar",
    6: "upnagarUpkhanda",
    7: "Mandal",
  };

  List<int> allowedIds;

  switch (levelId) {
    case 7:
      allowedIds = [1, if (isSadbhav) 2, if (isSadbhav) 3, 4, 5, 6, 7];

      // if only Vasti is enabled -> exclude 4
      if (isusermandal == 0) {
        allowedIds.remove(7);
      }
      break;

    case 6:
      allowedIds = [5, 6, 7];

      // if only Vasti is enabled -> exclude 4
      if (isusermandal == 0) {
        allowedIds.remove(7);
      }
      break;

    case 13:
      allowedIds = [6, 7];

      // if only Vasti is enabled -> exclude 4
      if (isusermandal == 0) {
        allowedIds.remove(7);
      }
      break;

    case 4:
      allowedIds = [7];
      break;

    default:
      // Default logic
      allowedIds = [1, if (isSadbhav) 2, if (isSadbhav) 3, 4, 5, 6, 7];

      // if only Vasti is enabled -> exclude 4
      if (isusermandal == 0) {
        allowedIds.remove(7);
      }

      // if both are 1 -> include both
      // no changes needed
      break;
  }

  return allowedIds.map((id) {
    final key = Statics.getLabel(levelMap[id]!);
    return {key: id};
  }).toList();
}

Future<bool?> isInternetAvailable() async {
  try {
    // if (kIsWeb) {
    //   var connectivityResult = await Connectivity().checkConnectivity();
    //   return connectivityResult.first != ConnectivityResult.none;
    // }
    final result = await InternetAddress.lookup('google.com');
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  }
}

String monthNameMarathi(int month) {
  var months = [
    Statics.getLabel('January'),
    Statics.getLabel('February'),
    Statics.getLabel('March'),
    Statics.getLabel('April'),
    Statics.getLabel('May'),
    Statics.getLabel('June'),
    Statics.getLabel('July'),
    Statics.getLabel('August'),
    Statics.getLabel('September'),
    Statics.getLabel('October'),
    Statics.getLabel('November'),
    Statics.getLabel('December'),
  ];
  return months[month - 1];
}

int? intParser(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString().trim());
}

class MyAppGlobals {
  static String checkTextNullEmpty(String? txt) {
    if (txt == null || txt.isEmpty) return "N/A";
    return txt;
  }

  static String beautifyHeader(String key) {
    // Optional: turn ekunPat → "Ekun Pat", etc.
    final regex = RegExp(r'(?<=[a-z])(?=[A-Z])');
    return key.split(regex).map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  static Future<void> downloadFile(String url, String fileName) async {
    try {
      log('downloadFile >>>>>>>>>>>> ');
      // LoadingDialog.show(Get.context!);
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        log('Permission denied');
        return;
      }

      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');

        if (!await downloadsDir.exists()) {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      String filePath = '${downloadsDir!.path}/$fileName';

      if (await File(filePath).exists()) {
        // LoadingDialog.dismiss(Get.context!);
        await OpenFilex.open(filePath);
        return;
        // return showWarning("Alert!", "Receipt is already downloaded at $filePath");
      }
      Dio dio = Dio();
      await dio.download(url, filePath);
      // LoadingDialog.dismiss(Get.context!);
      log('Downloaded to: $filePath');
      // showSuccess("Success!", "Receipt downloaded to $filePath");
      await OpenFilex.open(filePath);
    } catch (e) {
      // LoadingDialog.dismiss(Get.context!);
      log('Download failed: $e');
      // showError("Error!", "Failed to downloaded Receipt");
    }
  }

  static bool hasValueBetweenDollar(String input) {
    final regExp = RegExp(r'\$(.*?)\$');
    final match = regExp.firstMatch(input);

    return match != null && match.group(1)!.isNotEmpty;
  }

  static Future<DropDownModel> getLevelLDB() async {
    var result = await DatabaseHelper.getData("Select * from DropdownLevelMaster;");
    var ddmodel;
    if (result.isNotEmpty) {
      ddmodel = DropDownModel.fromJson(result.first);
    } else {
      print("result is empty");
    }
    //List<DropDownModel> dropdownlist = result.map((e) => DropDownModel.fromJson(e)).toList();
    return ddmodel;
  }

  static Future<UserDataBAL> getUserDataDB() async {
    var result = await DatabaseHelper.getData("Select * from UserDataMaster;");
    var ddmodel;
    if (result.isNotEmpty) {
      ddmodel = UserDataBAL.fromMap(result.first);
    } else {
      print("result is empty");
    }
    //List<DropDownModel> dropdownlist = result.map((e) => DropDownModel.fromJson(e)).toList();
    return ddmodel;
  }

  static Map<String, int> levelOrder = {'Mahaanagar': 9, 'Vibhaag': 8, 'Bhaag': 7, 'Nagar': 6, 'upnagarUpkhanda': 5, 'Mandal': 4, 'Graam': 3, 'Vasti': 2};

  static bool isDropdownDisabled(String levelName) {
    int dropdownLevel = levelOrder[levelName] ?? 0;
    if (levelName == 'upnagarUpkhanda') {
      var usLevelid = Statics.levelId == 13 ? 5 : Statics.levelId;
      return dropdownLevel >= usLevelid;
    }

    return dropdownLevel >= (Statics.levelId);
  }
}

Widget buildDropdownField({
  required String label,
  required String? value,
  required List<DropdownMenuItem<String>> items,
  required ValueChanged<String?>? onChanged,
  String? Function(dynamic)? validator,
  void Function(dynamic)? onSaved,
  InputDecoration? decoration,
  bool isDisabled = false,
  bool isRequired = false,
}) {
  return IgnorePointer(
    ignoring: isDisabled,
    child: DropdownButtonFormField<String>(
      decoration: decoration ?? textFieldDecor(label, isRequired: isRequired),
      isExpanded: true,
      value: (value == null || value.isEmpty || !items.any((item) => item.value == value)) ? null : value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      onSaved: onSaved,
    ),
  );
}

InputDecoration textFieldDecor(String label, {bool isRequired = true, String? helperText, double fontSize = 16}) {
  return InputDecoration(
    label: RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: fontSize,
              color: Colors.grey[700],
            ),
          ),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                fontSize: fontSize,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    ),
    helperText: helperText,
  );
}

/// Returns a styled [InputDecoration] matching the HTML .select-wrap style.
InputDecoration styledDropdownDecoration(String label, {bool showLabel = true}) {
  return InputDecoration(
    labelText: showLabel ? label : null,
    hintText: showLabel ? null : label,
    hintStyle: TextStyle(fontSize: 11, color: Colors.black),
    labelStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.black,
      // letterSpacing: 0.3,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade600, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.27),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.purple, width: 2),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade600, width: 1.5),
    ),
  );
}

/// Dynamic year [TextInputFormatter] supporting static bounds ([minYear],
/// [maxYear]) as well as dynamic bounds via [minYearProvider]/[maxYearProvider]
/// or [minYearController]/[maxYearController].
///
/// While the user is typing a partial prefix (fewer than [maxLength] digits),
/// any digit prefix whose possible [maxLength]-digit completions overlap
/// `[effectiveMinYear, effectiveMaxYear]` is permitted so multi-digit entry
/// works naturally without blocking intermediate keystrokes.
class YearInputFormatter extends TextInputFormatter {
  final int? minYear;
  final int? maxYear;
  final int? Function()? minYearProvider;
  final int? Function()? maxYearProvider;
  final TextEditingController? minYearController;
  final TextEditingController? maxYearController;
  final bool allowFutureYears;
  final int maxLength;

  YearInputFormatter({
    this.minYear,
    this.maxYear,
    this.minYearProvider,
    this.maxYearProvider,
    this.minYearController,
    this.maxYearController,
    this.allowFutureYears = false,
    this.maxLength = 4,
  });

  int? _resolveCompleteYear(
    int? staticBound,
    int? Function()? provider,
    TextEditingController? controller,
  ) {
    final minThreshold = _pow10(maxLength - 1);
    final fromProvider = provider?.call();
    if (fromProvider != null && fromProvider >= minThreshold) return fromProvider;

    final fromController = int.tryParse(controller?.text.trim() ?? '');
    if (fromController != null && fromController >= minThreshold) return fromController;

    if (staticBound != null && staticBound >= minThreshold) return staticBound;
    return null;
  }

  static int _pow10(int exp) {
    var result = 1;
    for (var i = 0; i < exp; i++) {
      result *= 10;
    }
    return result;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) {
      return newValue;
    }

    if (text.length > maxLength || !RegExp(r'^\d+$').hasMatch(text)) {
      return oldValue;
    }

    final parsed = int.tryParse(text);
    if (parsed == null) {
      return oldValue;
    }

    final resolvedMin = _resolveCompleteYear(minYear, minYearProvider, minYearController);
    final resolvedMax = _resolveCompleteYear(maxYear, maxYearProvider, maxYearController) ??
        (allowFutureYears ? null : DateTime.now().year);

    // If dynamic min exceeds max (e.g. caller misconfiguration), avoid locking input.
    final effectiveMin = (resolvedMin != null && (resolvedMax == null || resolvedMin <= resolvedMax)) ? resolvedMin : null;
    final effectiveMax = resolvedMax;

    final minPossible = int.parse(text.padRight(maxLength, '0'));
    final maxPossible = int.parse(text.padRight(maxLength, '9'));

    if (effectiveMin != null && maxPossible < effectiveMin) {
      return oldValue;
    }
    if (effectiveMax != null && minPossible > effectiveMax) {
      return oldValue;
    }
    if (text.length == maxLength) {
      if (effectiveMin != null && parsed < effectiveMin) {
        return oldValue;
      }
      if (effectiveMax != null && parsed > effectiveMax) {
        return oldValue;
      }
    }

    return newValue;
  }
}
