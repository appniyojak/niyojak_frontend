import 'dart:convert';
import 'dart:ui' as ui show TextDirection;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../providers/bals.dart';
import '../utils/globals.dart';
import '../utils/stable_geounit_class.dart';
import '../widgets/app_drawer.dart';
import '../widgets/legend.dart';
import './edit_annual_baithak_graam_vikas_vrutta.dart';
import './edit_annual_baithak_mukhya_maarg_vrutta.dart';
import './edit_annual_baithak_shaakhaa_vrutta.dart';
import 'nirikshan_baithak_vrutta.dart';

class SearchAnnualBaithakVrutta extends StatefulWidget {
  static const routeName = '/search-annual-baithak-vrutta';

  @override
  _SearchAnnualBaithakVruttaState createState() => _SearchAnnualBaithakVruttaState();
}

class _SearchAnnualBaithakVruttaState extends State<SearchAnnualBaithakVrutta> {
  bool _isSearching = false;
  bool _isExpanded = false;

  List<StaticMasterBAL>? _baithakTypes;

  String? _baithakTypeValue = '';
  String? _baithakTypeYear = '';
  int? _baithakType;
  String _selectedNagarAndBaithak = '';

  List<AnnualBaithakShaakhaaVruttaBAL>? _parsedShaakhaaVrutta;
  List<AnnualBaithakMukhyaMaargBAL>? _parsedMukhyaMaarg;
  List<AnnualBaithakGraamVikasBAL>? _parsedGraamVikas;

  // List<String> exportList = [];
  List<List<String>> donloadexportList = [];
  int? selectedViewOnly = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => initData());
    //populateDropdown();
  }

  Future<void> initData() async {
    final dm = await MyAppGlobals.getLevelLDB();

    final controller = context.read<GeoHierarchyController>();

    await controller.initialize(dm);

    setState(() {});
    await populateDropdown();
  }

  Future<void> populateDropdown({bool fromClear = false}) async {
    var data = await Statics.getStaticLDB('AnnualBaithakType');
    if (!mounted) return;
    _baithakTypes = data;
    _baithakTypes = _baithakTypes!.where((element) => element.showAnnualBaithakkey!.contains('1')).toList();
    print("_baithakTypes :-- ${_baithakTypes}");
    setState(() {
      _isSearching = false;
    });
  }

  Future<dynamic> _getShaakhaaVrutta(String? geoUnitID, String? type, int? baithakTypeID) async {
    bool isConnected = await Statics.isInternetConnected();

    if (isConnected) {
      String strInput = json.encode({
        "AppUserID": Statics.userDetails['userID'],
        "ShaharID": null,
        "NagarID": geoUnitID,
        "AnnualBaithakTypeID": baithakTypeID,
        "GeoUnitID": geoUnitID,
        "LocId": geoUnitID,
        "type": type,
      });
      dynamic retVal = await Statics.getAnnualBaithakShaakhaaVruttaForApp(strInput);
      return retVal;
    } else {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return null;
    }
  }

  Future<dynamic> _getMukhyaMaarg(String? nagarID, int? baithakTypeID) async {
    bool isConnected = await Statics.isInternetConnected();
    if (isConnected) {
      String strInput = json.encode({
        "AppUserID": Statics.userDetails['userID'],
        "ShaharID": null,
        "NagarID": int.tryParse(nagarID ?? ""),
        "AnnualBaithakTypeID": baithakTypeID,
        "GeoUnitID": null,
      });
      dynamic retVal = await Statics.getAnnualBaithakMukhyaMaargForApp(strInput);
      return retVal;
    } else {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return null;
    }
  }

  Future<dynamic> _getGraamVikas(String? nagarID, int? baithakTypeID) async {
    bool isConnected = await Statics.isInternetConnected();
    if (isConnected) {
      String strInput = json.encode({
        "AppUserID": Statics.userDetails['userID'],
        "ShaharID": null,
        "NagarID": int.tryParse(nagarID ?? ""),
        "AnnualBaithakTypeID": baithakTypeID,
        "GeoUnitID": null,
      });
      dynamic retVal = await Statics.getAnnualBaithakGraamVikasForApp(strInput);
      return retVal;
    } else {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return null;
    }
  }

  ({String vaarshikotsavMonth, String sewaVastiSampark, String sewaUpakram, String anyaUpakram}) _baithakMetricLabels() {
    if (_baithakType == Statics.abPratinidhiSabhaa) {
      return (
        vaarshikotsavMonth: Statics.getLabel('vaarshikotsavMonth'),
        sewaVastiSampark: Statics.getLabel('sewaVastiSamparkCount'),
        sewaUpakram: Statics.getLabel('sewaUpakramCount'),
        anyaUpakram: Statics.getLabel('anyaUpakramCount'),
      );
    } else if (_baithakType == Statics.praantikBaithak1) {
      return (
        vaarshikotsavMonth: Statics.getLabel('vaarshikotsavMonthFebMar'),
        sewaVastiSampark: Statics.getLabel('sewaVastiSamparkCountFebMar'),
        sewaUpakram: Statics.getLabel('sewaUpakramCountFebMar'),
        anyaUpakram: Statics.getLabel('anyaUpakramCountFebMar'),
      );
    }
    return (
      vaarshikotsavMonth: Statics.getLabel('vaarshikotsavMonthMarJun'),
      sewaVastiSampark: Statics.getLabel('sewaVastiSamparkCount'),
      sewaUpakram: Statics.getLabel('sewaUpakramCountMarJun'),
      anyaUpakram: Statics.getLabel('anyaUpakramCountMarJun'),
    );
  }

  String _cleanText(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return fallback;
    return text;
  }

  Widget _checkIconCell(bool? flag) {
    if (flag == true) {
      return const Icon(Icons.check_circle_rounded, color: Color(0xFF15803D), size: 19);
    }
    return Text('--', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400));
  }

  Widget _yesNoPill(int? val) {
    if (val != 0 && val != 1) {
      return Text('--', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400));
    }
    final isYes = val == 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isYes ? const Color(0xFFECFDF3) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: isYes ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA)),
      ),
      child: Text(
        Statics.getLabel(isYes ? 'ConfirmationYes' : 'ConfirmationNo'),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isYes ? const Color(0xFF15803D) : const Color(0xFFC62828),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String legendKey, int? count) {
    return Row(
      children: [
        Expanded(child: Legend(legendString: legendKey, fontsize: 18)),
        if (count != null && count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF5ECFE),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.purple.withValues(alpha: 0.25)),
            ),
            child: Text(
              '$count',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7B1FA2)),
            ),
          ),
      ],
    );
  }

  Widget _buildShaakhaaVruttaTable() {
    final list = _parsedShaakhaaVrutta;
    if (list == null || list.isEmpty) {
      return _DynamicBaithakTable.empty(message: Statics.getLabel('NoDataFound'));
    }

    final labels = _baithakMetricLabels();
    final columns = <_BaithakColumnSpec>[
      _BaithakColumnSpec(Statics.getLabel('Shaakhaa/Saaptaahik/Maasik/Mandali'), minWidth: 115, maxWidth: 220),
      _BaithakColumnSpec('${Statics.getLabel('FrequencyCode')}/${Statics.getLabel('VayogatCode')}', minWidth: 105, maxWidth: 180),
      _BaithakColumnSpec(Statics.getLabel('Currentlyrunning'), minWidth: 95, maxWidth: 140, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('conductingDayCount'), minWidth: 85, maxWidth: 130, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('conductingSewaDayCount'), minWidth: 90, maxWidth: 135, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('averageSankhyaa'), minWidth: 130, maxWidth: 190, centerAlign: true),
      _BaithakColumnSpec(labels.vaarshikotsavMonth, minWidth: 95, maxWidth: 145, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('isSewaVastiDefined'), minWidth: 80, maxWidth: 125, centerAlign: true),
      _BaithakColumnSpec(labels.sewaVastiSampark, minWidth: 105, maxWidth: 155, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('isSewaKaaryakartaaDefined'), minWidth: 95, maxWidth: 145, centerAlign: true),
      _BaithakColumnSpec(labels.sewaUpakram, minWidth: 95, maxWidth: 145, centerAlign: true),
      _BaithakColumnSpec(labels.anyaUpakram, minWidth: 95, maxWidth: 145, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('HasToli'), minWidth: 85, maxWidth: 125, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('ToliBaithakMeet'), minWidth: 80, maxWidth: 130, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('HasPaalak'), minWidth: 80, maxWidth: 120, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('Edit'), minWidth: 65, maxWidth: 85, centerAlign: true),
    ];

    String shaakhaaCellText(int row, int col) {
      final s = list[row];
      switch (col) {
        case 0:
          return _cleanText(s.geoUnitName, fallback: '--');
        case 1:
          final parts = [_cleanText(s.frequencyCode), _cleanText(s.vayogatCode)].where((e) => e.isNotEmpty).join(', ');
          return parts.isEmpty ? '--' : parts;
        case 2:
          return s.isSadhyaSuruAahe == 1 ? Statics.getLabel('ConfirmationYes') : (s.isSadhyaSuruAahe == 0 ? Statics.getLabel('ConfirmationNo') : '--');
        case 3:
          return _cleanText(s.conductingDayCount, fallback: '--');
        case 4:
          return _cleanText(s.conductingSewaDayCount, fallback: '--');
        case 5:
          return '${s.shishuAverage ?? 0}/${s.baalAverage ?? 0}/${s.tarunVidyaarthiAverage ?? 0}/${s.tarunVyavasaayeeAverage ?? 0}/${s.proudhVyavasaayeeAverage ?? 0}';
        case 6:
          return _cleanText(s.vaarshikotsavMonth, fallback: '--');
        case 8:
          return _cleanText(s.sewaVastiSamparkCount, fallback: '--');
        case 10:
          return _cleanText(s.sewaUpakramCount, fallback: '--');
        case 11:
          return _cleanText(s.anyaUpakramCount, fallback: '--');
        case 13:
          return _cleanText(s.shaakhaaToliBaithakCount, fallback: '--');
        default:
          return '';
      }
    }

    return _DynamicBaithakTable(
      dataToken: list,
      columns: columns,
      itemCount: list.length,
      flexColumnIndex: 0,
      cellTextBuilder: shaakhaaCellText,
      cellBuilder: (context, row, col) {
        final s = list[row];
        switch (col) {
          case 0:
            return _textCell(_cleanText(s.geoUnitName, fallback: '--'), bold: true);
          case 1:
            return _textCell(shaakhaaCellText(row, 1));
          case 2:
            return _yesNoPill(s.isSadhyaSuruAahe);
          case 3:
            return _textCell(_cleanText(s.conductingDayCount, fallback: '--'), center: true);
          case 4:
            return _textCell(_cleanText(s.conductingSewaDayCount, fallback: '--'), center: true);
          case 5:
            return _textCell(shaakhaaCellText(row, 5), center: true);
          case 6:
            return _textCell(_cleanText(s.vaarshikotsavMonth, fallback: '--'), center: true);
          case 7:
            return _checkIconCell(s.isSewaVastiDefined);
          case 8:
            return _textCell(_cleanText(s.sewaVastiSamparkCount, fallback: '--'), center: true);
          case 9:
            return _checkIconCell(s.isSewaKaaryakartaaDefined);
          case 10:
            return _textCell(_cleanText(s.sewaUpakramCount, fallback: '--'), center: true);
          case 11:
            return _textCell(_cleanText(s.anyaUpakramCount, fallback: '--'), center: true);
          case 12:
            return _checkIconCell(s.isShaakhaaToli);
          case 13:
            return _textCell(_cleanText(s.shaakhaaToliBaithakCount, fallback: '--'), center: true);
          case 14:
            return _checkIconCell(s.isShaakhaaPaalak);
          default:
            return IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF7B1FA2)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                _onEditShaakhaaVrutta(
                  s.annualBaithakShaakhaaVruttaID,
                  s.geoUnitID,
                  s.geoUnitName ?? '',
                  s.annualBaithakTypeID,
                  s.annualBaithakTypeCode,
                  s.viewOnly,
                );
              },
            );
        }
      },
    );
  }

  Widget _buildMukhyaMaargTable() {
    final list = _parsedMukhyaMaarg;
    if (list == null || list.isEmpty) {
      return _DynamicBaithakTable.empty(message: Statics.getLabel('NoDataFound'));
    }

    final columns = <_BaithakColumnSpec>[
      _BaithakColumnSpec(Statics.getLabel('Graam'), minWidth: 110, maxWidth: 200),
      _BaithakColumnSpec(Statics.getLabel('mukhyaMaargName'), minWidth: 115, maxWidth: 220),
      _BaithakColumnSpec(Statics.getLabel('shaakhaaCount'), minWidth: 80, maxWidth: 130, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('saaptaahikCount'), minWidth: 85, maxWidth: 135, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('mandaliCount'), minWidth: 80, maxWidth: 130, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('graamPramukhName'), minWidth: 120, maxWidth: 220),
      _BaithakColumnSpec(Statics.getLabel('Edit'), minWidth: 65, maxWidth: 85, centerAlign: true),
    ];

    String mukhyaCellText(int row, int col) {
      final m = list[row];
      switch (col) {
        case 0:
          return _cleanText(m.geoUnitName, fallback: '--');
        case 1:
          return _cleanText(m.mukhyaMaargName, fallback: '--');
        case 2:
          return _cleanText(m.shaakhaaCount, fallback: '--');
        case 3:
          return _cleanText(m.saaptaahikCount, fallback: '--');
        case 4:
          return _cleanText(m.maasikCount, fallback: '--');
        case 5:
          return _cleanText(m.graamPramukhName, fallback: '--');
        default:
          return '';
      }
    }

    return _DynamicBaithakTable(
      dataToken: list,
      columns: columns,
      itemCount: list.length,
      flexColumnIndex: 1,
      cellTextBuilder: mukhyaCellText,
      cellBuilder: (context, row, col) {
        final m = list[row];
        if (col == 6) {
          return IconButton(
            icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF7B1FA2)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _onEditMukhyaMaarg(
              m.annualBaithakMukhyaMaargVruttaID,
              m.geoUnitID,
              m.geoUnitName,
              m.annualBaithakTypeID,
              m.annualBaithakTypeCode,
            ),
          );
        }
        return _textCell(mukhyaCellText(row, col), bold: col == 0, center: col >= 2 && col <= 4);
      },
    );
  }

  Widget _buildGraamVikasTable() {
    final list = _parsedGraamVikas;
    if (list == null || list.isEmpty) {
      return _DynamicBaithakTable.empty(message: Statics.getLabel('NoDataFound'));
    }

    final columns = <_BaithakColumnSpec>[
      _BaithakColumnSpec(Statics.getLabel('Graam'), minWidth: 130, maxWidth: 240),
      _BaithakColumnSpec(Statics.getLabel('isUdayGraam'), minWidth: 90, maxWidth: 140, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('isPrabhaatGraam'), minWidth: 95, maxWidth: 145, centerAlign: true),
      _BaithakColumnSpec(Statics.getLabel('Edit'), minWidth: 65, maxWidth: 85, centerAlign: true),
    ];

    return _DynamicBaithakTable(
      dataToken: list,
      columns: columns,
      itemCount: list.length,
      flexColumnIndex: 0,
      cellTextBuilder: (row, col) => col == 0 ? _cleanText(list[row].geoUnitName, fallback: '--') : '',
      cellBuilder: (context, row, col) {
        final g = list[row];
        switch (col) {
          case 0:
            return _textCell(_cleanText(g.geoUnitName, fallback: '--'), bold: true);
          case 1:
            return _checkIconCell(g.isUdayGraam);
          case 2:
            return _checkIconCell(g.isPrabhaatGraam);
          default:
            return IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF7B1FA2)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => _onEditGraamVikas(
                g.annualBaithakGraamVikasVruttaID,
                g.geoUnitID,
                g.geoUnitName,
                g.annualBaithakTypeID,
                g.annualBaithakTypeCode,
              ),
            );
        }
      },
    );
  }

  Widget _textCell(String text, {bool bold = false, bool center = false}) {
    final isMuted = text == '--';
    return Text(
      text,
      softWrap: true,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontSize: 13,
        height: 1.35,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
        color: isMuted ? Colors.grey.shade400 : const Color(0xFF1F2937),
      ),
    );
  }

  Future<void> exportListToCsv() async {
    final labels = _baithakMetricLabels();
    List<String> header = [
      Statics.getLabel('Shaakhaa/Saaptaahik/Maasik/Mandali'),
      Statics.getLabel('FrequencyCode') + '/' + Statics.getLabel('VayogatCode'),
      Statics.getLabel('conductingDayCount'),
      Statics.getLabel('conductingSewaDayCount'),
      Statics.getLabel('averageSankhyaa'),
      labels.vaarshikotsavMonth,
      Statics.getLabel('isSewaVastiDefined'),
      labels.sewaVastiSampark,
      Statics.getLabel('isSewaKaaryakartaaDefined'),
      labels.sewaUpakram,
      labels.anyaUpakram,
      Statics.getLabel('HasToli'),
      Statics.getLabel('ToliBaithakMeet'),
      Statics.getLabel('HasPaalak'),
      Statics.getLabel('Currentlyrunning'),
      Statics.getLabel("Praant"),
      Statics.getLabel("mahaanagar"),
      Statics.getLabel("vibhaag"),
      Statics.getLabel("Bhaag"),
      Statics.getLabel("Nagar"),
      Statics.getLabel("Mandal"),
      Statics.getLabel("Graam"),
      Statics.getLabel("Vasti"),
    ];

    List<List<String>> csvData = [header] + donloadexportList;
    Statics.convertToCsv(csvData, "AnnualBaithakVrutta" + "_" + DateFormat('ddmmyyyyHHmmss').format(DateTime.now()), context);
  }

  void _onEditShaakhaaVrutta(int? abShaakhaaVruttaID, int? geoUnitID, String? geoUnitName, int? abTypeID, String? abTypeCode, int? viewOnly) async {
    print("acacasc ascasca ssc asc asc ascasca cas casc $viewOnly");
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => EditAnnualBaithakShaakhaaVrutta(
                  annualBaithakShaakhaaVruttaID: abShaakhaaVruttaID,
                  geoUnitID: geoUnitID,
                  geoUnitName: geoUnitName,
                  annualBaithakTypeID: abTypeID,
                  annualBaithakTypeCode: abTypeCode,
                  onSaveDetails: _search,
                  viewType: (viewOnly == 0 ? "EditVrutta" : "ViewOnly"),
                )));
    print(
        "annualBaithakShaakhaaVruttaID ==> ${abShaakhaaVruttaID},\n geoUnitID ==> ${geoUnitID},\n geoUnitName! ==> ${geoUnitName!},\n annualBaithakTypeID ==> ${abTypeID},\n annualBaithakTypeCode ==> ${abTypeCode}\n selectedViewOnly ==> ${selectedViewOnly}");
  }

  void _onEditMukhyaMaarg(int? abMukhyaMaargVruttaID, int? geoUnitID, String? geoUnitName, int? abTypeID, String? abTypeCode) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => EditAnnualBaithakMukhyaMaargVrutta(
                  annualBaithakMukhyaMaargVruttaID: abMukhyaMaargVruttaID,
                  geoUnitID: geoUnitID,
                  geoUnitName: geoUnitName,
                  annualBaithakTypeID: abTypeID,
                  annualBaithakTypeCode: abTypeCode,
                  onSaveDetails: _search,
                  viewType: (selectedViewOnly == 0 ? "EditVrutta" : "ViewOnly"),
                )));
  }

  void _onEditGraamVikas(int? abGraamVikasVruttaID, int? geoUnitID, String? geoUnitName, int? abTypeID, String? abTypeCode) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => EditAnnualBaithakGraamVikasVrutta(
                  annualBaithakGraamVikasVruttaID: abGraamVikasVruttaID,
                  geoUnitID: geoUnitID,
                  geoUnitName: geoUnitName,
                  annualBaithakTypeID: abTypeID,
                  annualBaithakTypeCode: abTypeCode,
                  onSaveDetails: _search,
                  viewType: (selectedViewOnly == 0 ? "EditVrutta" : "ViewOnly"),
                )));
  }

  Future<void> _search() async {
    final ctrl = context.read<GeoHierarchyController>();
    print("searching");
    setState(() {
      _isSearching = true;
      _isExpanded = false;
    });
    _baithakType = _baithakTypeValue == null || _baithakTypeValue == "" ? null : int.parse(_baithakTypeValue!);

    if (ctrl.deepestSelectedGeoUnitId != null) {
      List<dynamic>? rawShaakhaaVrutta;
      List<dynamic>? rawMukhyaMaarg;
      List<dynamic>? rawGraamVikas;

      if (_baithakType != null) {
        rawShaakhaaVrutta = await _getShaakhaaVrutta(ctrl.deepestSelectedGeoUnitId, ctrl.deepestSelectedLevelName ?? "praant", _baithakType);
        rawMukhyaMaarg = await _getMukhyaMaarg(ctrl.deepestSelectedGeoUnitId, _baithakType);
        rawGraamVikas = await _getGraamVikas(ctrl.deepestSelectedGeoUnitId, _baithakType);
      }
      donloadexportList = [];

      final parsedShaakhaa = (_baithakType != null && rawShaakhaaVrutta != null)
          ? rawShaakhaaVrutta.map((e) => AnnualBaithakShaakhaaVruttaBAL.fromMap(e)).toList()
          : null;
      final parsedMukhya = (_baithakType != null && rawMukhyaMaarg != null)
          ? rawMukhyaMaarg.map((e) => AnnualBaithakMukhyaMaargBAL.fromMap(e)).toList()
          : null;
      final parsedGraam = (_baithakType != null && rawGraamVikas != null)
          ? rawGraamVikas.map((e) => AnnualBaithakGraamVikasBAL.fromMap(e)).toList()
          : null;

      if (parsedShaakhaa != null) {
        for (var data in parsedShaakhaa) {
          var exportList = [
            _cleanText(data.geoUnitName),
            [
              _cleanText(data.frequencyCode),
              _cleanText(data.vayogatCode),
            ].where((s) => s.isNotEmpty).join(', '),
            "${data.conductingDayCount?.toString() ?? ''}",
            "${data.conductingSewaDayCount?.toString() ?? ''}",
            "${(data.shishuAverage?.toString() ?? '0')}/${data.baalAverage?.toString() ?? '0'}/${data.tarunVidyaarthiAverage?.toString() ?? '0'}/${data.tarunVyavasaayeeAverage?.toString() ?? '0'}/${data.proudhVyavasaayeeAverage?.toString() ?? '0'}",
            "${data.vaarshikotsavMonth?.toString() ?? ''}",
            "${(data.isSewaVastiDefined == false ? Statics.getLabel('ConfirmationNo') : data.isSewaVastiDefined == true ? Statics.getLabel('ConfirmationYes') : "")}",
            "${data.sewaVastiSamparkCount ?? ''}",
            "${(data.isSewaKaaryakartaaDefined == false ? Statics.getLabel('ConfirmationNo') : data.isSewaKaaryakartaaDefined == true ? Statics.getLabel('ConfirmationYes') : "")}",
            "${data.sewaUpakramCount ?? ''}",
            "${data.anyaUpakramCount ?? ''}",
            "${(data.isShaakhaaToli == false ? Statics.getLabel('ConfirmationNo') : data.isShaakhaaToli == true ? Statics.getLabel('ConfirmationYes') : "")}",
            "${(data.shaakhaaToliBaithakCount == 0 ? Statics.getLabel('ConfirmationNo') : data.shaakhaaToliBaithakCount == 1 ? Statics.getLabel('ConfirmationYes') : "")}",
            "${(data.isShaakhaaPaalak == false ? Statics.getLabel('ConfirmationNo') : data.isShaakhaaPaalak == true ? Statics.getLabel('ConfirmationYes') : "")}",
            "${(data.isSadhyaSuruAahe == 0 ? Statics.getLabel('ConfirmationNo') : data.isSadhyaSuruAahe == 1 ? Statics.getLabel('ConfirmationYes') : "")}",
            _cleanText(data.prantName),
            _cleanText(data.mahaanagarName),
            _cleanText(data.vibhaagName),
            _cleanText(data.bhaagName),
            _cleanText(data.nagarName),
            _cleanText(data.mandalName),
            _cleanText(data.graamName),
            _cleanText(data.vastiName),
          ];
          donloadexportList.add(exportList);
        }
      }

      setState(() {
        _parsedShaakhaaVrutta = parsedShaakhaa;
        _parsedMukhyaMaarg = parsedMukhya;
        _parsedGraamVikas = parsedGraam;
        if (_baithakType == null) {
          _selectedNagarAndBaithak = '';
        } else {
          final trail = ctrl.hierarchyNameTrail;
          _selectedNagarAndBaithak = _baithakTypes!.firstWhere((element) => element.staticID == _baithakType).localizedCodeForDisplay +
              ' | ' +
              (trail.vibhaagName ?? "--") +
              ' | ' +
              (trail.bhaagName ?? "--") +
              ' | ' +
              (trail.nagarName ?? "--") +
              ' | ' +
              (trail.upnagarName ?? "--") +
              ' | ';
        }
        _isSearching = false;
      });
    } else {
      setState(() {
        _isSearching = false;
      });
      Statics.showMessageDialog(context, Statics.getLabel('selectedBhougolikkaryastithi'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: donloadexportList.isNotEmpty
          ? FloatingActionButton(
              mini: true,
              tooltip: Statics.getLabel("ExportToExcel"),
              onPressed: () async {
                exportListToCsv();
              },
              child: Icon(Icons.download_sharp),
              backgroundColor: Colors.green,
            )
          : null,
      appBar: AppBar(
        title: Text(
          Statics.getLabel('annualBaithakVruttaTitle'),
          style: TextStyle(fontSize: 20),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => NirikshanAnnualBaithakVrutta()));
              },
              icon: Icon(Icons.search))
        ],
      ),
      drawer: AppDrawer(),
      body: SingleChildScrollView(
          child: Container(
        padding: EdgeInsets.all(20),
        width: Statics.getDeviceSize(context).width,
        child: Column(
          children: <Widget>[
            Text(
              Statics.getLabel('searchAnnualBaithakVruttaBanner'),
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 10),
            nagarUpnagarDropdown(),
            if (_selectedNagarAndBaithak.isNotEmpty) ...[
              Text(_selectedNagarAndBaithak, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A148C))),
              const SizedBox(height: 12),
            ],
            _buildSectionHeader("shaakhaaVrutta", _parsedShaakhaaVrutta?.length),
            const SizedBox(height: 8),
            (_isSearching)
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(),
                  )
                : _buildShaakhaaVruttaTable(),
            const SizedBox(height: 24),
            if (_baithakType == Statics.abPratinidhiSabhaa && _parsedMukhyaMaarg != null && _parsedMukhyaMaarg!.isNotEmpty) ...[
              _buildSectionHeader("mukhyaMaargVrutta", _parsedMukhyaMaarg!.length),
              const SizedBox(height: 8),
              _buildMukhyaMaargTable(),
              const SizedBox(height: 24),
            ],
            if (_baithakType == Statics.abPratinidhiSabhaa && _parsedGraamVikas != null && _parsedGraamVikas!.isNotEmpty) ...[
              _buildSectionHeader("graamVikasVrutta", _parsedGraamVikas!.length),
              const SizedBox(height: 8),
              _buildGraamVikasTable(),
              const SizedBox(height: 24),
            ],
          ],
        ),
      )),
    );
  }

  Widget nagarUpnagarDropdown() {
    return Consumer<GeoHierarchyController>(builder: (_, ctrl, __) {
      return Column(
        children: [
          ExpansionPanelList(
            expansionCallback: (int index, bool isExpanded) {
              setState(() {
                _isExpanded = isExpanded;
              });
            },
            children: [
              ExpansionPanel(
                headerBuilder: (BuildContext context, bool isExpanded) {
                  return ListTile(
                    title: Text(Statics.getLabel('Filters')),
                  );
                },
                body: Container(
                  margin: EdgeInsets.all(20),
                  child: Column(
                    spacing: 10,
                    children: [
                      GeoDropdownWidget(
                        level: GeoLevel.Mahaanagar,
                        title: 'Mahaanagar',
                        controller: ctrl,
                      ),

                      // if (ctrl.hasItems(GeoLevel.vibhaag))
                      GeoDropdownWidget(
                        level: GeoLevel.Vibhaag,
                        title: 'Vibhaag',
                        controller: ctrl,
                      ),

                      if (ctrl.hasItems(GeoLevel.Bhaag))
                        GeoDropdownWidget(
                          level: GeoLevel.Bhaag,
                          title: 'Bhaag',
                          controller: ctrl,
                        ),

                      if (ctrl.hasItems(GeoLevel.Nagar))
                        GeoDropdownWidget(
                          level: GeoLevel.Nagar,
                          title: 'Nagar',
                          controller: ctrl,
                        ),

                      /// CONDITIONAL

                      if (ctrl.hasItems(GeoLevel.upnagarUpkhanda))
                        GeoDropdownWidget(
                          level: GeoLevel.upnagarUpkhanda,
                          title: 'upnagarUpkhanda',
                          controller: ctrl,
                        ),
                      SizedBox(height: 12),
                      if (_baithakTypes != null)
                        // DropdownSearch<String>(
                        //   popupProps: PopupProps.bottomSheet(
                        //     showSearchBox: true,
                        //     fit: FlexFit.tight,
                        //     itemBuilder: (context, item, isSelected) {
                        //       return Container(
                        //         margin: EdgeInsets.symmetric(horizontal: 8),
                        //         decoration: !isSelected
                        //             ? null
                        //             : BoxDecoration(
                        //           border: Border.all(color: Theme.of(context).primaryColor),
                        //           borderRadius: BorderRadius.circular(5),
                        //           color: Colors.grey[300],
                        //         ),
                        //         child: ListTile(
                        //           title: Text(
                        //             item,
                        //             style: TextStyle(fontSize: 14), ),
                        //           contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8), visualDensity: VisualDensity(vertical: -4),),
                        //       );
                        //     },
                        //     searchFieldProps: TextFieldProps(
                        //       decoration: InputDecoration(
                        //         border: OutlineInputBorder(),
                        //         contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        //       ),
                        //     ),
                        //     constraints: BoxConstraints.tightFor(
                        //       width: double.infinity,   ),
                        //     containerBuilder: (context, popupWidget) {
                        //       return Stack(
                        //         children: [
                        //           popupWidget,
                        //           Positioned(
                        //             right: 10,
                        //             top: 10,
                        //             child: IconButton(
                        //               icon: Icon(Icons.close),
                        //               onPressed: () {
                        //                 Navigator.of(context).pop();
                        //               },
                        //             ),
                        //           ),
                        //         ],
                        //       );
                        //     },
                        //   ),
                        //   items: _baithakTypes!.map((bg) => bg.localizedCodeForDisplay).toList(),
                        //   dropdownDecoratorProps: DropDownDecoratorProps(
                        //     dropdownSearchDecoration: InputDecoration(
                        //       labelText: Statics.getLabel('selectbaithakTypeLabel'),
                        //     ),
                        //   ),
                        //   selectedItem: _baithakTypeValue == "" ? null : _baithakTypes?.firstWhere((element) => element.staticID.toString() == _baithakTypeValue).codeForDisplay,
                        //   onChanged: (value) {
                        //     print(value);
                        //     setState(() {
                        //       selectedViewOnly = _baithakTypes?.firstWhere((element) => element.codeForDisplay == value).ViewOnly;
                        //       _baithakTypeValue = _baithakTypes?.firstWhere((element) => element.codeForDisplay == value).staticID.toString();
                        //     });
                        //     print(selectedViewOnly);
                        //   },
                        // ),
                        DropdownButtonFormField(
                          decoration: InputDecoration(labelText: Statics.getLabel('SankalpCompletionYear')),
                          isExpanded: true,
                          value: _baithakTypeYear == "" ? null : _baithakTypeYear,
                          items: _baithakTypes
                              ?.map((bg) => bg.monthYear.toString().split(',').last)
                              .toSet()
                              .map((year) => DropdownMenuItem(
                                    value: year,
                                    child: Text(year),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            print("Year ---==>  $value");
                            setState(() {
                              _baithakTypeYear = value;
                              _baithakTypeValue = null;
                            });
                          },
                        ),
                      if (_baithakTypes != null)
                        DropdownButtonFormField(
                          decoration: InputDecoration(labelText: Statics.getLabel('baithakType')),
                          isExpanded: true,
                          value: _baithakTypeValue == "" ? null : _baithakTypeValue,
                          items: _baithakTypes!
                              .where((bg) => bg.monthYear.toString().split(',').last == _baithakTypeYear)
                              .map((bg) => DropdownMenuItem(
                                    value: bg.staticID.toString(),
                                    child: Text(bg.localizedCodeForDisplay),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _baithakTypeValue = value;
                              print("value --> $value");
                              print("_baithakTypes -->  ${_baithakTypes!.map((e) => e.ViewOnly)}");
                              try {
                                final matchedItem = _baithakTypes!.firstWhere(
                                  (e) => e.staticID.toString() == value.toString(),
                                );
                                selectedViewOnly = matchedItem.ViewOnly;
                                print("selectedViewOnly --> $selectedViewOnly");
                              } catch (e) {
                                print("No match found for staticID: $value");
                                selectedViewOnly = null;
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
                isExpanded: _isExpanded,
              ),
            ],
          ),
          Container(
            margin: EdgeInsets.all(20),
            child: Column(
              children: [
                Wrap(
                  children: [
                    MaterialButton(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      color: Theme.of(context).primaryColor,
                      textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                      onPressed: () {
                        print("_baithakTypeValue ==> $_baithakTypeValue");
                        if (_baithakTypeValue != null && _baithakTypeValue != '') {
                          _search();
                        } else {
                          Statics.showMessageDialog(context, Statics.getLabel('baithakTypeNotSelected'));
                        }
                      },
                      child: Text(
                        Statics.getLabel('Search'),
                        style: TextStyle(fontSize: 25),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    MaterialButton(
                        onPressed: () {
                          setState(() {
                            _baithakType = null;
                            _baithakTypeYear = _baithakTypeValue = _selectedNagarAndBaithak = '';
                            _isSearching = false;
                            // exportList = [];
                            donloadexportList = [];
                            _parsedShaakhaaVrutta = null;
                            _parsedMukhyaMaarg = null;
                            _parsedGraamVikas = null;
                          });
                          populateDropdown();
                          ctrl.loadHierarchyForUser();
                        },
                        child: Text(Statics.getLabel('clear'))),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _BaithakColumnSpec {
  final String label;
  final double minWidth;
  final double maxWidth;
  final bool centerAlign;

  const _BaithakColumnSpec(
    this.label, {
    this.minWidth = 90,
    this.maxWidth = 180,
    this.centerAlign = false,
  });
}

class _DynamicBaithakTable extends StatefulWidget {
  final Object? dataToken;
  final List<_BaithakColumnSpec> columns;
  final int itemCount;
  final int flexColumnIndex;
  final String Function(int row, int col)? cellTextBuilder;
  final Widget Function(BuildContext context, int row, int col)? cellBuilder;
  final String? emptyMessage;

  const _DynamicBaithakTable({
    required this.dataToken,
    required this.columns,
    required this.itemCount,
    required this.cellBuilder,
    this.cellTextBuilder,
    this.flexColumnIndex = 0,
  }) : emptyMessage = null;

  const _DynamicBaithakTable.empty({required String message})
      : dataToken = null,
        columns = const [],
        itemCount = 0,
        cellBuilder = null,
        cellTextBuilder = null,
        flexColumnIndex = 0,
        emptyMessage = message;

  @override
  State<_DynamicBaithakTable> createState() => _DynamicBaithakTableState();
}

class _DynamicBaithakTableState extends State<_DynamicBaithakTable> {
  static const TextStyle _headerTextStyle = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 12.5,
    color: Color(0xFF4A148C),
  );
  static const TextStyle _cellMeasureStyle = TextStyle(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const double _cellHorizontalPad = 26.0;

  final ScrollController _hScrollCtrl = ScrollController();
  final ScrollController _vScrollCtrl = ScrollController();

  List<double>? _cachedWidths;
  Object? _cachedToken;
  int _cachedItemCount = -1;
  int _cachedColCount = -1;
  TextScaler? _cachedScaler;

  @override
  void dispose() {
    _hScrollCtrl.dispose();
    _vScrollCtrl.dispose();
    super.dispose();
  }

  List<double> _resolveBaseWidths(TextScaler scaler) {
    if (_cachedWidths != null &&
        identical(_cachedToken, widget.dataToken) &&
        _cachedItemCount == widget.itemCount &&
        _cachedColCount == widget.columns.length &&
        _cachedScaler == scaler) {
      return _cachedWidths!;
    }

    final colCount = widget.columns.length;
    final widths = List<double>.filled(colCount, 0);
    final painter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      textScaler: scaler,
    );

    for (int c = 0; c < colCount; c++) {
      final col = widget.columns[c];
      double maxW = col.minWidth;

      painter.text = TextSpan(text: col.label, style: _headerTextStyle);
      painter.layout(maxWidth: col.maxWidth - _cellHorizontalPad);
      maxW = maxW < painter.width + _cellHorizontalPad ? painter.width + _cellHorizontalPad : maxW;

      if (widget.cellTextBuilder != null && widget.itemCount > 0) {
        // Scan string lengths in O(N) without widget allocation, then measure only the longest samples.
        final List<({int len, String text})> topSamples = [];
        for (int r = 0; r < widget.itemCount; r++) {
          final txt = widget.cellTextBuilder!(r, c);
          if (txt.isEmpty || txt == '--') continue;
          final len = txt.length;
          if (topSamples.length < 3) {
            topSamples.add((len: len, text: txt));
          } else {
            int minIdx = 0;
            for (int k = 1; k < topSamples.length; k++) {
              if (topSamples[k].len < topSamples[minIdx].len) minIdx = k;
            }
            if (len > topSamples[minIdx].len) {
              topSamples[minIdx] = (len: len, text: txt);
            }
          }
        }
        for (final sample in topSamples) {
          painter.text = TextSpan(text: sample.text, style: _cellMeasureStyle);
          painter.layout(maxWidth: col.maxWidth - _cellHorizontalPad);
          final candidate = painter.width + _cellHorizontalPad;
          if (candidate > maxW) maxW = candidate;
        }
      }

      widths[c] = maxW.clamp(col.minWidth, col.maxWidth);
    }

    _cachedWidths = widths;
    _cachedToken = widget.dataToken;
    _cachedItemCount = widget.itemCount;
    _cachedColCount = colCount;
    _cachedScaler = scaler;
    return widths;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.emptyMessage != null || widget.itemCount == 0 || widget.cellBuilder == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Text(
            widget.emptyMessage ?? Statics.getLabel('NoDataFound'),
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    final baseWidths = _resolveBaseWidths(MediaQuery.textScalerOf(context));
    final bool useBoundedScroll = widget.itemCount > 8;
    final double boundedBodyHeight = MediaQuery.sizeOf(context).height * 0.55;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widths = List<double>.from(baseWidths);
          final sumWidth = widths.fold<double>(0, (acc, w) => acc + w);
          if (sumWidth < constraints.maxWidth && widths.isNotEmpty) {
            final flexIdx = widget.flexColumnIndex.clamp(0, widths.length - 1);
            widths[flexIdx] += constraints.maxWidth - sumWidth;
          }
          final totalWidth = widths.fold<double>(0, (acc, w) => acc + w);
          final colCount = widget.columns.length;

          Widget buildHeaderRow() {
            return DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF5ECFE),
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int c = 0; c < colCount; c++)
                      Container(
                        width: widths[c],
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: c < colCount - 1
                            ? BoxDecoration(
                                border: Border(right: BorderSide(color: Colors.grey.shade200)),
                              )
                            : null,
                        alignment: widget.columns[c].centerAlign ? Alignment.center : Alignment.centerLeft,
                        child: Text(
                          widget.columns[c].label,
                          softWrap: true,
                          textAlign: widget.columns[c].centerAlign ? TextAlign.center : TextAlign.left,
                          style: _headerTextStyle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          Widget buildVirtualRow(BuildContext ctx, int rowIndex) {
            return RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: rowIndex.isEven ? Colors.white : const Color(0xFFFAFAFC),
                  border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int c = 0; c < colCount; c++)
                        Container(
                          width: widths[c],
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: c < colCount - 1
                              ? BoxDecoration(
                                  border: Border(right: BorderSide(color: Colors.grey.shade200)),
                                )
                              : null,
                          alignment: widget.columns[c].centerAlign ? Alignment.center : Alignment.centerLeft,
                          child: widget.cellBuilder!(ctx, rowIndex, c),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }

          final bodyList = ListView.builder(
            controller: useBoundedScroll ? _vScrollCtrl : null,
            shrinkWrap: !useBoundedScroll,
            physics: useBoundedScroll ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
            cacheExtent: 300,
            itemCount: widget.itemCount,
            itemBuilder: buildVirtualRow,
          );

          return Scrollbar(
            controller: _hScrollCtrl,
            thumbVisibility: totalWidth > constraints.maxWidth + 2,
            child: SingleChildScrollView(
              controller: _hScrollCtrl,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: SizedBox(
                width: totalWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHeaderRow(),
                    if (useBoundedScroll)
                      SizedBox(
                        height: boundedBodyHeight,
                        child: Scrollbar(
                          controller: _vScrollCtrl,
                          thumbVisibility: true,
                          child: bodyList,
                        ),
                      )
                    else
                      bodyList,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
