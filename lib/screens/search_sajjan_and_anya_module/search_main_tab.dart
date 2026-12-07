import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/foundation.dart';

// + imports for Vastisarsajjanshakti and VastisarAnyaprabhavilokam if not already there
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../helpers/static_data.dart' as Statics;
import '../../../models/response_model/dropdown_level_responsemodel.dart';
import '../../../utils/globals.dart';
import '../../../widgets/app_drawer.dart';
import '../../models/response_model/get_vasti_data_by_id_model.dart';
import '../../models/response_model/search_sajjan_anya_model.dart';
import '../../utils/stable_geounit_class.dart';
import '../../widgets/check_mobile_exists_dialog.dart';
import '../../widgets/marquee_name_cell.dart';
import '../shaakhaa_milan_module/report_widgets/helper_widgets.dart';
import '../shatabdi_vrutta_sankalan/pramukh_jansanvad/add_sajjan_anya_pramukh_jan_screen.dart';
import 'edit_sajjan_anya_screen.dart';

class SearchSajjanAnyaMainTab extends StatefulWidget {
  static const routeName = '/search-sajjan-anya-main-tab-screen';

  const SearchSajjanAnyaMainTab({super.key});

  @override
  State<SearchSajjanAnyaMainTab> createState() => _SearchSajjanAnyaMainTabState();
}

/// Columns exported for each sheet: header = field key name, value = getter.
final Map<String, Object? Function(Vastisarsajjanshakti)> _sajjanExcelColumns = {
  Statics.getLabel('name'): (e) => e.name,
  Statics.getLabel('doorabhaash'): (e) => e.doorabhaash,
  Statics.getLabel('address'): (e) => e.address,
  Statics.getLabel('OrganizationName'): (e) => e.sanstheCheNaav,
  Statics.getLabel('kontyaPadavar'): (e) => e.sansthechaKuthalaPadavar,
  Statics.getLabel('samparkSootraNaav'): (e) => e.samparkasutranava,
  Statics.getLabel('samparakSootraDoorbhash'): (e) => e.samparkasutraMobileNumber,
  Statics.getLabel('Gender'): (e) => Statics.getLabel(e.isfemale == 1 ? 'Female' : 'Male', returnKey: true),
  // 'isactive': (e) => e.isactive,
  Statics.getLabel('shreni'): (e) => e.selectedDropdownValueName,
  Statics.getLabel('samparkSthiti'): (e) => e.selectedDropdownValueName1,
  Statics.getLabel('prabhavKshetra'): (e) => e.selectedDropdownValueName2,
  Statics.getLabel('special'): (e) => e.selectedDropdownValueName3,
  Statics.getLabel('OtherCategory'): (e) => e.otherShreniName,
  Statics.getLabel('othervishesh'): (e) => e.otherVisheshName,
  Statics.getLabel('Mahaanagar'): (e) => e.mahanagar,
  Statics.getLabel('Vibhaag'): (e) => e.vibhag,
  Statics.getLabel('Bhaag'): (e) => e.bhaag,
  Statics.getLabel('Nagar'): (e) => e.nagar,
  Statics.getLabel('upnagarUpkhanda'): (e) => e.upnagar,
  Statics.getLabel('Mandal'): (e) => e.mandal,
  Statics.getLabel('vastiGraamName'): (e) => e.vastigram,
  // 'pkid': (e) => e.pkid,
  // 'prabhaavkshetrid': (e) => e.prabhaavkshetrid,
  // 'samparksthitiid': (e) => e.samparksthitiid,
  // 'shreneeid': (e) => e.shreneeid,
  // 'vastiid': (e) => e.vastiid,
  // 'visheshId': (e) => e.visheshId,
};

final Map<String, Object? Function(VastisarAnyaprabhavilokam)> _anyaExcelColumns = {
  Statics.getLabel('name'): (e) => e.name,
  Statics.getLabel('doorabhaash'): (e) => e.doorabhaash,
  Statics.getLabel('address'): (e) => e.address,
  Statics.getLabel('anyavisesamahiti'): (e) => e.anyavisesamahiti,
  Statics.getLabel('samparkSootraNaav'): (e) => e.samparkasutranav,
  Statics.getLabel('samparakSootraDoorbhash'): (e) => e.samparkaSutraDoorbhash,
  Statics.getLabel('Gender'): (e) => Statics.getLabel(e.isfemale == 1 ? 'Female' : 'Male', returnKey: true),
  // 'isactive': (e) => e.isactive,
  Statics.getLabel('shreni'): (e) => e.selectedDropdownValueName,
  Statics.getLabel('upshreni'): (e) => e.selectedDropdownValueName1,
  '${Statics.getLabel('upshreni')}2': (e) => e.selectedDropdownValueName2,
  Statics.getLabel('special'): (e) => e.selectedDropdownValueName3,
  Statics.getLabel('prabhavKshetra'): (e) => e.selectedDropdownValueName4,
  Statics.getLabel('samparkSthiti'): (e) => e.selectedDropdownValueName5,
  Statics.getLabel('otherupshrenee'): (e) => e.otherupshrenee,
  Statics.getLabel('otherupshrenee2'): (e) => e.otherupshrenee2,
  Statics.getLabel('othervishesh'): (e) => e.othervishesh,
  Statics.getLabel('Mahaanagar'): (e) => e.mahanagar,
  Statics.getLabel('Vibhaag'): (e) => e.vibhag,
  Statics.getLabel('Bhaag'): (e) => e.bhaag,
  Statics.getLabel('Nagar'): (e) => e.nagar,
  Statics.getLabel('upnagarUpkhanda'): (e) => e.upnagar,
  Statics.getLabel('Mandal'): (e) => e.mandal,
  Statics.getLabel('vastiGraamName'): (e) => e.vastigram,
  // 'pkid': (e) => e.pkid,
  // 'prabhaavkshetrid': (e) => e.prabhaavkshetrid,
  // 'samparksthitiid': (e) => e.samparksthitiid,
  // 'shreneeid': (e) => e.shreneeid,
  // 'upshreneeid': (e) => e.upshreneeid,
  // 'upshreneeid2': (e) => e.upshreneeid2,
  // 'vastiid': (e) => e.vastiid,
  // 'visheshid': (e) => e.visheshid,
};

/// Everything the background isolate needs (plain data only, no BuildContext/Statics).
class _ExcelPayload {
  final List<Vastisarsajjanshakti> sajjan;
  final List<VastisarAnyaprabhavilokam> anya;
  final String sajjanSheetName;
  final String anyaSheetName;

  _ExcelPayload({
    required this.sajjan,
    required this.anya,
    required this.sajjanSheetName,
    required this.anyaSheetName,
  });
}

/// Runs in a background isolate via compute().
Uint8List? _buildSajjanAnyaExcel(_ExcelPayload p) {
  final excel = ex.Excel.createExcel(); // always has 'Sheet1' (cannot be removed or renamed via the package)

  // First available dataset goes INTO 'Sheet1', which gets renamed afterwards.
  String? firstName;
  ex.Sheet sheetFor(String name) {
    if (firstName == null) {
      firstName = name;
      return excel['Sheet1'];
    }
    return excel[name];
  }

  if (p.sajjan.isNotEmpty) {
    _writeSheet<Vastisarsajjanshakti>(sheetFor(p.sajjanSheetName), _sajjanExcelColumns, p.sajjan);
  }
  if (p.anya.isNotEmpty) {
    _writeSheet<VastisarAnyaprabhavilokam>(sheetFor(p.anyaSheetName), _anyaExcelColumns, p.anya);
  }

  final bytes = excel.encode();
  if (bytes == null) return null;
  if (firstName == null) return Uint8List.fromList(bytes);

  return _renameDefaultSheet(bytes, firstName!);
}

/// Excel.rename()/delete() crash with the installed archive version, so the
/// default sheet is renamed directly inside the saved .xlsx (a zip file).
Uint8List _renameDefaultSheet(List<int> xlsx, String newName) {
  try {
    final src = ZipDecoder().decodeBytes(xlsx);
    final out = Archive();

    final safe = newName.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

    bool renamed = false;

    for (final f in src.files) {
      if (!f.isFile) continue;
      List<int> data = List<int>.from(f.content as List<int>);

      if (f.name == 'xl/workbook.xml') {
        final xml = utf8.decode(data);
        final updated = xml.replaceFirstMapped(
          RegExp(r'(<sheet\b[^>]*?\bname=")Sheet1(")'),
          (m) => '${m[1]}$safe${m[2]}',
        );
        renamed = updated != xml;
        if (!renamed) debugPrint('workbook.xml has no Sheet1 entry: $xml');
        data = utf8.encode(updated);
      }
      out.addFile(ArchiveFile(f.name, data.length, data));
    }

    final encoded = ZipEncoder().encode(out);
    debugPrint('Sheet1 -> "$newName" renamed: $renamed');
    return Uint8List.fromList(encoded ?? xlsx);
  } catch (e) {
    debugPrint('Sheet rename failed: $e');
    return Uint8List.fromList(xlsx); // still a valid file, first sheet just stays "Sheet1"
  }
}

void _writeSheet<T>(ex.Sheet sheet, Map<String, Object? Function(T)> cols, List<T> items) {
  final keys = cols.keys.toList();
  final getters = cols.values.toList();

  sheet.appendRow(['Index', ...keys]);
  try {
    for (int c = 0; c <= keys.length; c++) {
      sheet.cell(ex.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = ex.CellStyle(bold: true);
    }
  } catch (_) {} // cosmetic only

  for (int i = 0; i < items.length; i++) {
    final item = items[i];
    sheet.appendRow([
      i + 1,
      for (final g in getters) g(item) ?? '-',
    ]);
  }
}

/// Excel sheet names: max 31 chars, none of  [ ] : * ? / \
String _safeSheetName(String name, String fallback) {
  var s = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  if (s.isEmpty) s = fallback;
  return s.length > 31 ? s.substring(0, 31) : s;
}

/// File names: strip characters that are invalid on file systems.
String _safeFileName(String name) => name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();

// SingleTickerProviderStateMixin -> TickerProviderStateMixin (we now have 2 controllers)
class _SearchSajjanAnyaMainTabState extends State<SearchSajjanAnyaMainTab> with TickerProviderStateMixin {
  final _controller = createGeoController();

  TabController? _tabController;
  late final TabController _resultTabController;

  final TextEditingController _searchController = TextEditingController(); // kept for future use

  int selectedId = 0;
  bool _isSearching = false;
  int _selectedDataStatus = 0; // 0 = all, 1 = proper, 2 = improper

  static const List<({int value, String key, String fallback, Color activeColor})> _dataFilterOptions = [
    (value: 0, key: 'all', fallback: 'सर्व', activeColor: Color(0xFF9C2AA0)),
    (value: 1, key: 'proper', fallback: 'माहिती पूर्ण', activeColor: Color(0xFF1E8E3E)),
    (value: 2, key: 'improper', fallback: 'माहिती अपूर्ण', activeColor: Color(0xFFC62828)),
  ];

  SearchSajjanAnyaRespModel? response;

  // selection is tracked by item references
  final Set<Vastisarsajjanshakti> _selectedSajjan = {};
  final Set<VastisarAnyaprabhavilokam> _selectedAnya = {};

  static const double _colW = 140;
  static const List<double> _sajjanWidths = [_colW, _colW, _colW, _colW, _colW];
  static const List<double> _anyaWidths = [_colW, _colW, _colW, _colW];
  static const List<String> _sajjanHeaders = ['name', 'doorBhash', 'address', 'OrganizationName', 'shrenee'];
  static const List<String> _anyaHeaders = ['name', 'doorBhash', 'address', 'shrenee'];

  String? errorMessage;

  // String? from;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => getInitialData());
    _tabController = TabController(length: 2, vsync: this);
    _resultTabController = TabController(length: 2, vsync: this);
    _resultTabController.addListener(() {
      if (mounted) setState(() {});
    });
    _tabController?.addListener(_handleTabChange);
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabChange);
    _tabController?.dispose();
    _resultTabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   // from = ModalRoute.of(context)?.settings.arguments as String?;
  //
  //   // _getVruttaList();
  //   log("didChangeDependencies SearchSajjanAnyaMainTab -> $from");
  // }

  getInitialData() async {
    DropDownModel dm = await MyAppGlobals.getLevelLDB();

    if (dm.levelID == 1) selectedId = dm.geoUnitID ?? 0;
    await _controller.initialize(dm);
    setState(() {
      userLevelId = dm.levelID;
      userGeoUnitId = dm.geoUnitID;
      ddm = dm;
    });
    log("initState _HinduSanmelanMainTabState runnn >>>>>>>>>>>>>> $userLevelId");
  }

  void onIdSelected(int id, bool fromYes, String viewType) {
    setState(() {
      selectedId = id;
    });

    // switch to first tab
    _tabController?.animateTo(1);
  }

  // final GlobalKey<ShakhaaSaptahReportTabState> _reportTabKey = GlobalKey<ShakhaaSaptahReportTabState>();

  Future<void> _fetchData({int? status}) async {
    if (status != null) {
      _selectedDataStatus = status;
    }
    setState(() {
      _isSearching = true;
      errorMessage = null;
    });
    try {
      final req = {
        "cuserid": int.tryParse(Statics.userDetails['userID'] ?? "0") ?? 0,
        "geounitid": int.tryParse(_controller.deepestSelectedGeoUnitId ?? "0"),
        "status": status ?? _selectedDataStatus,
        // "SearchText": _searchController.text.trim(), // hidden for now
      };
      final res = await Statics.getSajjanAndAnyaSearchData(req);
      if (!mounted) return;
      setState(() {
        response = res; // null => "no data found"
        _selectedSajjan.clear();
        _selectedAnya.clear();
        _isSearching = false;
      });
      _tabController?.animateTo(1);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        response = null;
        errorMessage = "internetNotConnected";
        _isSearching = false;
      });
    }
  }

  Widget _buildDataFilterChips({void Function(int val)? onChanged}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _dataFilterOptions.map((opt) {
          final isSelected = _selectedDataStatus == opt.value;
          final label = Statics.getLabel(opt.key, returnKey: true);
          final displayLabel = (label.isEmpty || label == opt.key || label == '--') ? opt.fallback : label;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                if (_selectedDataStatus == opt.value && onChanged == null) return;
                setState(() => _selectedDataStatus = opt.value);
                onChanged?.call(opt.value);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? opt.activeColor : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? opt.activeColor : Colors.grey.shade300,
                    width: isSelected ? 1.4 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: opt.activeColor.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(Icons.check, size: 14, color: Colors.white),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      Statics.getLabel(displayLabel, returnKey: true),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _onDeletePressed() async {
    final sajjanCount = _selectedSajjan.length;
    final anyaCount = _selectedAnya.length;
    if (sajjanCount + anyaCount == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(Statics.getLabel('alert')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Statics.getLabel("deleteconfirmText")),
            const SizedBox(height: 12),
            if (sajjanCount > 0) _confirmRow(Icons.person_rounded, 'sajjan', sajjanCount),
            if (anyaCount > 0) _confirmRow(Icons.groups_rounded, 'anya', anyaCount),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Statics.getLabel('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Statics.getLabel('DeleteMenu')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final sajjanIds = _selectedSajjan.map((e) => e.pkid).whereType<int>().toList();
    final anyaIds = _selectedAnya.map((e) => e.pkid).whereType<int>().toList();

    if (sajjanIds.isEmpty && anyaIds.isEmpty) {
      _showSnack('Nothing to delete', isError: true); // TODO: label
      return;
    }

    setState(() => _isSearching = true);

    final result = await Statics.deleteSajjanAndAnyaData({
      "sajjanshaktiID": sajjanIds.join(','),
      "anyaprabhavilokamid": anyaIds.join(','),
    });

    if (!mounted) return;

    if (result.success) {
      final sajjanSet = sajjanIds.toSet();
      final anySet = anyaIds.toSet();
      setState(() {
        response?.sajjanlist?.removeWhere((e) => e.pkid != null && sajjanSet.contains(e.pkid));
        response?.annyalist?.removeWhere((e) => e.pkid != null && anySet.contains(e.pkid));
        _selectedSajjan.clear();
        _selectedAnya.clear();
        _isSearching = false;
      });
      _showSnack(Statics.getLabel('MemberDeletedSuccessfully'));
    } else {
      setState(() => _isSearching = false);
      _showSnack(Statics.getLabel('errorOccurred'), isError: true);
    }
  }

  Widget _confirmRow(IconData icon, String label, int count) {
    final primary = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: primary),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(Statics.getLabel(label, returnKey: true), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
          Text('$count', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: primary)),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        ),
      );
  }

  void _handleTabChange() {
    if (mounted) {
      setState(() {}); // Rebuilds to update the PopScope's allowed status
    }
  }

  int get _totalSelected => _selectedSajjan.length + _selectedAnya.length;

  bool get _hasData => (response?.sajjanlist?.isNotEmpty ?? false) || (response?.annyalist?.isNotEmpty ?? false);

  void _onChangeGeoPressed() {
    if (_totalSelected == 0) return;

    final List<_SelectedPersonSummary> summaries = [
      for (final s in _selectedSajjan)
        _SelectedPersonSummary(
          pkid: s.pkid,
          name: s.name ?? '-',
          mobile: s.doorabhaash ?? '-',
          trail: [
            s.mahanagar,
            s.vibhag,
            s.bhaag,
            s.nagar,
            s.upnagar,
            s.mandal,
            s.vastigram,
          ].where((v) => v != null && v.toString().trim().isNotEmpty).join(' -> '),
          isSajjan: true,
        ),
      for (final a in _selectedAnya)
        _SelectedPersonSummary(
          pkid: a.pkid,
          name: a.name ?? '-',
          mobile: a.doorabhaash ?? '-',
          trail: [
            a.mahanagar,
            a.vibhag,
            a.bhaag,
            a.nagar,
            a.upnagar,
            a.mandal,
            a.vastigram,
          ].where((v) => v != null && v.toString().trim().isNotEmpty).join(' -> '),
          isSajjan: false,
        ),
    ];

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ChangeGeoDialog(selectedItems: summaries),
    ).then((success) {
      if (success == true && mounted) {
        _showSnack(
          Statics.getLabel('GeoChangedSuccessfully', returnKey: true) == '--' ? 'Geo location changed successfully' : Statics.getLabel('GeoChangedSuccessfully'),
        );
        setState(() {
          _selectedSajjan.clear();
          _selectedAnya.clear();
        });
        _fetchData();
      }
    });
  }

  Widget? _buildFabs() {
    if (_tabController?.index != 1 || !_hasData) return null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        if (_totalSelected > 0) ...[
          FloatingActionButton.extended(
            heroTag: 'fab_change_geo',
            tooltip: Statics.getLabel('ChangeGeo', returnKey: true) == '--' ? 'Change Geo' : Statics.getLabel('ChangeGeo'),
            onPressed: _onChangeGeoPressed,
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_location_alt_rounded),
            label: Text(
              Statics.getLabel('ChangeGeo', returnKey: true) == '--' ? 'Change Geo' : Statics.getLabel('ChangeGeo'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          FloatingActionButton(
            heroTag: 'fab_delete',
            tooltip: Statics.getLabel('Delete'),
            onPressed: _onDeletePressed,
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            child: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ],
    );
  }

  Future<void> _onExportPressed() async {
    final sajjanAll = response?.sajjanlist ?? [];
    final anyaAll = response?.annyalist ?? [];
    if (sajjanAll.isEmpty && anyaAll.isEmpty) return;

    // nothing selected -> everything; otherwise only the selected rows
    final bool selectedOnly = _totalSelected > 0;

    final sajjan = selectedOnly ? _selectedSajjan.toList() : sajjanAll;
    final anya = selectedOnly ? _selectedAnya.toList() : anyaAll;
    final total = sajjan.length + anya.length;
    if (total == 0) return;

    // ── Summary + confirmation ──
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(Statics.getLabel('ExportToExcel')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Statics.getLabel(selectedOnly ? 'SelectedRecordsOnly' : 'AllRecords'),
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            if (sajjan.isNotEmpty) _confirmRow(Icons.person_rounded, 'sajjan', sajjan.length),
            if (anya.isNotEmpty) _confirmRow(Icons.groups_rounded, 'anya', anya.length),
            const Divider(height: 20),
            _confirmRow(Icons.table_chart_rounded, 'Total', total),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Statics.getLabel('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.green.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Statics.getLabel('downloadBtn')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // ── Export ──
    Statics.showLoaderDialog(context);
    try {
      final bytes = await compute(
        _buildSajjanAnyaExcel,
        _ExcelPayload(
          sajjan: sajjan,
          anya: anya,
          sajjanSheetName: _safeSheetName(Statics.getLabel('sajjan'), 'Sajjan'),
          anyaSheetName: _safeSheetName(Statics.getLabel('anya'), 'Anya'),
        ),
      );
      if (bytes == null) throw Exception('Could not build the Excel file');

      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${_safeFileName(Statics.getLabel('SajjanAndAnya', returnKey: true).replaceAll(" / ", "_").replaceAll(" ", "_"))}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '${directory.path}/$fileName';

      final file = File(path);
      await file.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);

      await OpenFilex.open(path);

      if (mounted) _showSnack(Statics.getLabel('ExportToExcelSuccess', returnKey: true));
    } catch (e, st) {
      log('exportToExcel failed: $e', error: e, stackTrace: st);
      if (mounted) _showSnack('${Statics.getLabel("ExportToExcelFailed")}: $e', isError: true);
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop(); // close loader
    }
  }

  @override
  Widget build(BuildContext context) {
    // 2. Determine if the system back button is allowed to close/pop the screen.
    // It should pop normally if it's a single screen OR if the user is already on the first tab (index 0).
    final bool canPopScreen = _tabController?.index == 0;

    // final _reportTabState = _reportTabKey.currentState;
    // final _reportTabCtrl = _reportTabState?.controller;

    return PopScope(
      canPop: canPopScreen,
      onPopInvokedWithResult: (didPop, result) {
        // If the system already handled the pop (canPop was true), do nothing.
        if (didPop) return;

        // If canPop was false, it means we are on the multi-tab layout and on the second tab (index 1).
        // Move back to the first tab instead of exiting.
        if (_tabController?.index == 1) {
          _tabController?.animateTo(0);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: Text(
              "${Statics.getLabel('SearchSajjanAndAnya')}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.add_circle),
                onSelected: (value) {
                  if (value == 'singleEntry') {
                    showCheckMobileNoExistsDialog(
                      context: context,
                      onNotFound: (mobile, name) {
                        Navigator.of(context).pushNamed(
                          AddSajjanAnyaPrakukhJanScreen.routeName,
                          arguments: {
                            'geoUnitId': (_controller.deepestSelectedGeoUnitId ?? 0).toString(),
                            'headerText': Statics.getLabel("addNewSajjAnyaBtn"),
                            'isBulkMode': false,
                            'prefilledMobile': mobile,
                            if (name != null && name.trim().isNotEmpty) 'prefilledName': name.trim(),
                          },
                        ).then((res) {
                          if (res == true) _fetchData();
                        });
                      },
                      onAfterEditSajjanAnya: _fetchData,
                    );
                  } else if (value == 'bulkUpload') {
                    Navigator.of(context).pushNamed(
                      AddSajjanAnyaPrakukhJanScreen.routeName,
                      arguments: {
                        'geoUnitId': (_controller.deepestSelectedGeoUnitId ?? 0).toString(),
                        'headerText': Statics.getLabel("addNewSajjAnyaBtn"),
                        'isBulkMode': true,
                      },
                    ).then((res) {
                      if (res == true) _fetchData();
                    });
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem<String>(
                    value: 'singleEntry',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_add_alt_1_rounded, color: Colors.purple),
                      title: Text(Statics.getLabel('singleEntry')),
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'bulkUpload',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.upload_file_rounded, color: Colors.purple),
                      title: Text(Statics.getLabel('bulkUpload')),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 18)
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              physics: NeverScrollableScrollPhysics(),
              tabs: <Widget>[
                Tab(
                  child: Row(
                    spacing: 16,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people),
                      Text(
                        "${Statics.getLabel('search')}",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    spacing: 16,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 18,
                      ),
                      Text(
                        "${Statics.getLabel('listOnly')}",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          drawer: AppDrawer(),
          floatingActionButton: _buildFabs(),
          body: ModalProgressHUD(
            inAsyncCall: _isSearching,
            child: TabBarView(
              controller: _tabController,
              physics: NeverScrollableScrollPhysics(),
              children: <Widget>[
                ///TAB 1
                _filterSection(),

                ///TAB 2
                _resultSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterSection() {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<GeoHierarchyController>(builder: (_, ctrl, __) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /* // ── Geo hierarchy dropdowns ──────────────────
              FilterLabel('१. ${Statics.getLabel("search")}'),
              SizedBox(height: 6),
              TextFormField(
                controller: _searchController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: Statics.getLabel('searchSwayamsevakLabel'),
                  hintStyle: TextStyle(fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, size: 22),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withOpacity(0.25)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withOpacity(0.25)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                  ),
                ),
              ),*/

              // ── Geo hierarchy dropdowns ──────────────────
              SizedBox(height: 16),
              FilterLabel('${Statics.getLabel("selectStar")}'),
              SizedBox(height: 6),

              GeoDropdownWidget(
                level: GeoLevel.Mahaanagar,
                title: 'Mahaanagar',
                controller: ctrl,
                decoration: styledDropdownDecoration(Statics.getLabel("Mahaanagar")),
                onChanged: (p0) => setState(() => response = null),
              ),

              GeoDropdownWidget(
                level: GeoLevel.Vibhaag,
                title: 'Vibhaag',
                controller: ctrl,
                decoration: styledDropdownDecoration(Statics.getLabel("Vibhaag")),
                onChanged: (p0) => setState(() => response = null),
              ),

              if (ctrl.hasItems(GeoLevel.Bhaag))
                GeoDropdownWidget(
                  level: GeoLevel.Bhaag,
                  title: 'Bhaag',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Bhaag")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Nagar))
                GeoDropdownWidget(
                  level: GeoLevel.Nagar,
                  title: 'Nagar',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Nagar")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.upnagarUpkhanda))
                GeoDropdownWidget(
                  level: GeoLevel.upnagarUpkhanda,
                  title: 'upnagarUpkhanda',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("upnagarUpkhanda")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Mandal))
                GeoDropdownWidget(
                  level: GeoLevel.Mandal,
                  title: 'Mandal',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Mandal")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Graam))
                GeoDropdownWidget(
                  level: GeoLevel.Graam,
                  title: 'Graam',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Graam")),
                  isSankalpit: true,
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Vasti))
                GeoDropdownWidget(
                  level: GeoLevel.Vasti,
                  title: 'Vasti',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Vasti")),
                  isSankalpit: true,
                  onChanged: (p0) => setState(() => response = null),
                ),
              const SizedBox(height: 10),

              // ── Data filter (All / Proper / Improper) ──────────────────
              FilterLabel(Statics.getLabel("data")),
              const SizedBox(height: 6),
              _buildDataFilterChips(),
              const SizedBox(height: 14),

              // ── Kalavadhi + Vayogat row ──────────────────
              // if (![2, 3].contains(ctrl.ctrlUserLevelId))
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  // Search button
                  MaterialButton(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    color: Theme.of(context).primaryColor,
                    textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                    onPressed: _fetchData,
                    child: Text(
                      Statics.getLabel('Search'),
                      style: const TextStyle(fontSize: 21),
                    ),
                  ),

                  // Clear button
                  MaterialButton(
                      onPressed: () {
                        setState(() {
                          response = null;
                          _selectedSajjan.clear();
                          _selectedAnya.clear();
                          _isSearching = false;
                          _selectedDataStatus = 0;
                        });
                        ctrl.loadHierarchyForUser();
                      },
                      child: Text(Statics.getLabel('clear')))
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _resultSection() {
    final sajjan = response?.sajjanlist ?? [];
    final anya = response?.annyalist ?? [];
    final isSajjanTab = _resultTabController.index == 0;
    final activeSelected = isSajjanTab ? _selectedSajjan : _selectedAnya;

    final query = _searchController.text.trim().toLowerCase();

    final filteredSajjan = sajjan.where((e) {
      if (query.isEmpty) return true;
      final name = (e.name ?? '').toLowerCase();
      final phone = (e.doorabhaash ?? '').replaceAll(' ', '');
      return name.contains(query) || phone.contains(query);
    }).toList();

    final filteredAnya = anya.where((e) {
      if (query.isEmpty) return true;
      final name = (e.name ?? '').toLowerCase();
      final phone = (e.doorabhaash ?? '').replaceAll(' ', '');
      return name.contains(query) || phone.contains(query);
    }).toList();

    return Column(
      children: [
        // ── Search bar (Name or Mobile number only) ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              hintText: Statics.getLabel('SearchByNameOrMobile', returnKey: true) == '--' ? 'नाव किंवा मोबाईल नंबर शोधा' : Statics.getLabel('SearchByNameOrMobile'),
              hintStyle: TextStyle(fontSize: 13.5, color: Colors.grey.shade500),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: Theme.of(context).primaryColor),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
              ),
            ),
          ),
        ),

        // ── Data filter chips ─────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
          child: Row(
            children: [
              Text(
                '${Statics.getLabel("data")}:',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDataFilterChips(
                  onChanged: (val) => _fetchData(status: val),
                ),
              ),
            ],
          ),
        ),

        // ── Segmented tab switcher ─────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: Container(
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _resultTabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              splashBorderRadius: BorderRadius.circular(11),
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey.shade600,
              labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              tabs: [
                _segmentTab('sajjan', filteredSajjan.length, isSajjanTab),
                _segmentTab('anya', filteredAnya.length, !isSajjanTab),
              ],
            ),
          ),
        ),

        // ── Selection bar (animated in/out) ────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: activeSelected.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded, size: 16, color: Theme.of(context).primaryColor),
                            const SizedBox(width: 6),
                            Text(
                              '${activeSelected.length} ${Statics.getLabel("Selected")}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: _onChangeGeoPressed,
                        icon: const Icon(Icons.edit_location_alt_rounded, size: 16),
                        label: Text(
                          Statics.getLabel('ChangeGeo', returnKey: true) == '--' ? 'Change Geo' : Statics.getLabel('ChangeGeo'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: () => setState(() => activeSelected.clear()),
                        child: Text(Statics.getLabel('clear')),
                      ),
                    ],
                  ),
                ),
        ),

        // ── Tables ─────────────────────────────────────
        Expanded(
          child: TabBarView(
            controller: _resultTabController,
            children: [
              _buildTable<Vastisarsajjanshakti>(
                headers: _sajjanHeaders,
                widths: _sajjanWidths,
                selected: _selectedSajjan,
                items: filteredSajjan,
                rowBuilder: (e) => [e.name, e.doorabhaash, e.address, e.sanstheCheNaav, e.selectedDropdownValueName],
                onView: showSajjanShaktiPopup,
                onEdit: (item) => Navigator.of(context)
                    .pushNamed(EditSajjanAnyaScreen.routeName, arguments: {'sajjanAnyaType': 1, "sajjanAnyaModel": item.toJson()}).then((value) => value == true ? _fetchData() : null),
              ),
              _buildTable<VastisarAnyaprabhavilokam>(
                headers: _anyaHeaders,
                widths: _anyaWidths,
                selected: _selectedAnya,
                items: filteredAnya,
                rowBuilder: (e) => [e.name, e.doorabhaash, e.address, e.selectedDropdownValueName],
                onView: showAnyaPopup,
                onEdit: (item) => Navigator.of(context)
                    .pushNamed(EditSajjanAnyaScreen.routeName, arguments: {'sajjanAnyaType': 0, "sajjanAnyaModel": item.toJson()}).then((value) => value == true ? _fetchData() : null),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Tab _segmentTab(String title, int count, bool active) {
    final primary = Theme.of(context).primaryColor;
    return Tab(
      height: 38,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(Statics.getLabel(title, returnKey: true)),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: active ? primary.withOpacity(0.12) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? primary : Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const double _checkW = 52;
  static const double _actionsW = 84; // eye + edit icons
  static const double _rowH = 60;

  Widget _buildTable<T>({
    required List<String> headers,
    required List<double> widths,
    required List<T> items,
    required List<String?> Function(T item) rowBuilder,
    required Set<T> selected,
    void Function(T item)? onView,
    void Function(T item)? onEdit,
  }) {
    final primary = Theme.of(context).primaryColor;

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              Statics.getLabel("noDataFoundTryAnotherSearch"),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    final bool allSelected = items.isNotEmpty && items.every((e) => selected.contains(e));
    final bool noneSelected = !items.any((e) => selected.contains(e));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.hardEdge,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = widths; // fixed widths, no stretching
              final totalW = _checkW + _actionsW + w.fold<double>(0, (a, b) => a + b);

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: totalW,
                  child: Column(
                    children: [
                      // ── Sticky header ──
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: _checkW,
                              child: Checkbox(
                                tristate: true,
                                value: allSelected ? true : (noneSelected ? false : null),
                                visualDensity: VisualDensity.compact,
                                onChanged: (_) {
                                  setState(() {
                                    if (allSelected) {
                                      selected.removeAll(items);
                                    } else {
                                      selected.addAll(items);
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: _actionsW), // aligns with the eye/edit column
                            for (int c = 0; c < headers.length; c++)
                              SizedBox(
                                width: w[c],
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    Statics.getLabel(headers[c], returnKey: true),
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // ── Virtualized rows: only visible ones are built ──
                      Expanded(
                        child: ListView.builder(
                          itemCount: items.length,
                          itemExtent: _rowH, // fixed height = much cheaper layout
                          padding: const EdgeInsets.only(bottom: 96), // room for the FAB
                          itemBuilder: (context, i) => _tableRow<T>(
                            item: items[i],
                            cells: rowBuilder(items[i]),
                            widths: w,
                            selected: selected,
                            primary: primary,
                            onView: onView,
                            onEdit: onEdit,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tableRow<T>({
    required T item,
    required List<String?> cells,
    required List<double> widths,
    required Set<T> selected,
    required Color primary,
    void Function(T item)? onView,
    void Function(T item)? onEdit,
  }) {
    final isSel = selected.contains(item);

    void toggle() {
      setState(() {
        if (isSel) {
          selected.remove(item);
        } else {
          selected.add(item);
        }
      });
    }

    return InkWell(
      onTap: toggle,
      child: Container(
        decoration: BoxDecoration(
          color: isSel ? primary.withOpacity(0.07) : Colors.white,
          border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 0.8)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: _checkW,
              child: Checkbox(
                value: isSel,
                visualDensity: VisualDensity.compact,
                onChanged: (_) => toggle(),
              ),
            ),

            // ── View / Edit actions ──
            SizedBox(
              width: _actionsW,
              child: Row(
                children: [
                  _rowAction(Icons.visibility_outlined, primary, () => onView?.call(item)),
                  _rowAction(Icons.edit_outlined, Colors.orange.shade700, () => onEdit?.call(item)),
                ],
              ),
            ),
            for (int c = 0; c < cells.length; c++)
              SizedBox(
                width: widths[c],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: marqueeNameCell(
                    cells[c] ?? "--",
                    maxWidth: _colW,
                    textAlign: TextAlign.center,
                    alignment: Alignment.center,
                    style: TextStyle(fontSize: 14, color: cells[c] == '-' ? Colors.grey.shade400 : Colors.grey.shade900),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _rowAction(IconData icon, Color color, VoidCallback onTap) {
    return InkResponse(
      onTap: onTap,
      radius: 20,
      child: Container(
        width: 34,
        height: 34,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  void showSajjanShaktiPopup(Vastisarsajjanshakti selectedData) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 21),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Center(
            child: Column(
              children: [
                Text(
                  "${Statics.getLabel('SajjanShaktiDetails')}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.purpleAccent,
                  ),
                ),
                Text(
                  [
                    selectedData.mahanagar,
                    selectedData.vibhag,
                    selectedData.bhaag,
                    selectedData.nagar,
                    selectedData.upnagar,
                    selectedData.mandal,
                    selectedData.vastigram,
                  ].where((value) => value != null && value.toString().trim().isNotEmpty).join(' -> '),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.purpleAccent,
                  ),
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),
              ],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Divider(thickness: 1, color: Colors.purpleAccent.shade100),
                SizedBox(height: 8),
                _buildInfoRow("${Statics.getLabel('Name')}", selectedData.name),
                _buildInfoRow("${Statics.getLabel('Address')}", selectedData.address),
                _buildInfoRow("${Statics.getLabel('doorBhash')}", selectedData.doorabhaash),
                _buildInfoRow("${Statics.getLabel('Gender')}", Statics.getLabel(selectedData.isfemale == 1 ? 'Female' : 'Male')),
                _buildInfoRow("${Statics.getLabel('shrenee')}", selectedData.selectedDropdownValueName),
                _buildInfoRow("${Statics.getLabel('OtherCategory')}", selectedData.otherShreniName),
                _buildInfoRow("${Statics.getLabel('OrganizationName')}", selectedData.sanstheCheNaav),
                _buildInfoRow("${Statics.getLabel('kontyaPadavar')}", selectedData.sansthechaKuthalaPadavar),
                _buildInfoRow("${Statics.getLabel('samparkStithi')}", selectedData.selectedDropdownValueName1),
                _buildInfoRow("${Statics.getLabel('special')}", selectedData.selectedDropdownValueName3),
                _buildInfoRow("${Statics.getLabel('otherSpecial')}", selectedData.otherVisheshName),
                _buildInfoRow("${Statics.getLabel('prabhavKshetra')}", selectedData.selectedDropdownValueName2),
                _buildInfoRow("${Statics.getLabel('samparkSootraNaav')}", selectedData.samparkasutranava),
                _buildInfoRow("${Statics.getLabel('samparakSootraDoorbhash')}", selectedData.samparkasutraMobileNumber),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("${Statics.getLabel('bandKara')}", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showAnyaPopup(VastisarAnyaprabhavilokam selectedData) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 21),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Center(
            child: Column(
              children: [
                Text(
                  "${Statics.getLabel('anyaPrabhaviLokDetails')}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.purpleAccent,
                  ),
                ),
                Text(
                  [
                    selectedData.mahanagar,
                    selectedData.vibhag,
                    selectedData.bhaag,
                    selectedData.nagar,
                    selectedData.upnagar,
                    selectedData.mandal,
                    selectedData.vastigram,
                  ].where((value) => value != null && value.toString().trim().isNotEmpty).join(' -> '),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.purpleAccent,
                  ),
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),
              ],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Divider(thickness: 1, color: Colors.deepPurple.shade100),
                SizedBox(height: 8),
                _buildInfoRow("${Statics.getLabel('Name')}", selectedData.name),
                _buildInfoRow("${Statics.getLabel('Address')}", selectedData.address),
                _buildInfoRow("${Statics.getLabel('doorBhash')}", selectedData.doorabhaash),
                _buildInfoRow("${Statics.getLabel('Gender')}", Statics.getLabel(selectedData.isfemale == 1 ? 'Female' : 'Male')),
                _buildInfoRow("${Statics.getLabel('Category')}", selectedData.selectedDropdownValueName),
                _buildInfoRow("${Statics.getLabel('upshreni')}", selectedData.selectedDropdownValueName1),
                _buildInfoRow("${Statics.getLabel('otherUpshreni')}", selectedData.otherupshrenee),
                _buildInfoRow("${Statics.getLabel('upshreni')} 1", selectedData.selectedDropdownValueName2),
                _buildInfoRow("${Statics.getLabel('special')}", selectedData.selectedDropdownValueName3),
                _buildInfoRow("${Statics.getLabel('prabhavKshetra')}", selectedData.selectedDropdownValueName4),
                _buildInfoRow("${Statics.getLabel('anyaVisheshMahiti')}", selectedData.othervishesh),
                _buildInfoRow("${Statics.getLabel('samparkStithi')}", selectedData.selectedDropdownValueName5),
                _buildInfoRow("${Statics.getLabel('samparkSootraNaav')}", selectedData.samparkasutranav),
                _buildInfoRow("${Statics.getLabel('samparakSootraDoorbhash')}", selectedData.samparkaSutraDoorbhash),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("${Statics.getLabel('bandKara')}", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String title, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            "$title : ",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.purpleAccent,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value ?? "—",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectedPersonSummary {
  final int? pkid;
  final String name;
  final String mobile;
  final String trail;
  final bool isSajjan;

  _SelectedPersonSummary({
    required this.pkid,
    required this.name,
    required this.mobile,
    required this.trail,
    required this.isSajjan,
  });
}

class _ChangeGeoDialog extends StatefulWidget {
  final List<_SelectedPersonSummary> selectedItems;

  const _ChangeGeoDialog({super.key, required this.selectedItems});

  @override
  State<_ChangeGeoDialog> createState() => _ChangeGeoDialogState();
}

class _ChangeGeoDialogState extends State<_ChangeGeoDialog> {
  final GeoHierarchyController _geoController = createGeoController();
  bool _isLoadingGeo = true;
  bool _isSubmitting = false;
  bool _isSummaryExpanded = true;

  @override
  void initState() {
    super.initState();
    _initGeo();
  }

  Future<void> _initGeo() async {
    try {
      DropDownModel dm = await MyAppGlobals.getLevelLDB();
      await _geoController.initialize(dm);
    } catch (e) {
      log("Error initializing geo controller for ChangeGeo: $e");
    } finally {
      if (mounted) setState(() => _isLoadingGeo = false);
    }
  }

  @override
  void dispose() {
    _geoController.dispose();
    super.dispose();
  }

  Future<void> _submitChangeGeo(String targetVastiGramId) async {
    final sajjanPkids = widget.selectedItems.where((e) => e.isSajjan && e.pkid != null).map((e) => e.pkid!).toList();

    final anyaPkids = widget.selectedItems.where((e) => !e.isSajjan && e.pkid != null).map((e) => e.pkid!).toList();

    if (sajjanPkids.isEmpty && anyaPkids.isEmpty) {
      Statics.showToast("No valid members selected");
      return;
    }

    setState(() => _isSubmitting = true);

    final appUserId = int.tryParse(Statics.userDetails['userID']?.toString() ?? "0") ?? 0;
    final vastiGramIdInt = int.tryParse(targetVastiGramId) ?? 0;

    final result = await Statics.changeGeoForSajjanAnya(
      appUserID: appUserId,
      selectedSajjanIds: sajjanPkids.join(','),
      selectedAnyaIds: anyaPkids.join(','),
      vastiGramId: vastiGramIdInt,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      Navigator.pop(context, true);
    } else {
      Statics.showErrorDialog(context, result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          maxWidth: 620,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Dialog Header ──
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.edit_location_alt_rounded, size: 20, color: primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    Statics.getLabel('ChangeGeoTitle', returnKey: true) == '--' ? 'Change Geo Location' : Statics.getLabel('ChangeGeoTitle'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.selectedItems.length}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primary),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
                ),
              ],
            ),
            const Divider(height: 16),

            // ── Scrollable Body ──
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── 1. Expandable Summary Section ──
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(() => _isSummaryExpanded = !_isSummaryExpanded),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                children: [
                                  Icon(Icons.groups_rounded, size: 18, color: primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${Statics.getLabel("SelectedMembers", returnKey: true) == "--" ? "Selected Members" : Statics.getLabel("SelectedMembers")} (${widget.selectedItems.length})',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: primary),
                                    ),
                                  ),
                                  Text(
                                    _isSummaryExpanded ? 'संक्षिप्त करा' : 'तपशील पहा',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primary),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(_isSummaryExpanded ? Icons.expand_less : Icons.expand_more, size: 20, color: primary),
                                ],
                              ),
                            ),
                          ),
                          if (_isSummaryExpanded) ...[
                            const Divider(height: 1),
                            Container(
                              constraints: const BoxConstraints(maxHeight: 180),
                              child: Scrollbar(
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.vertical,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columnSpacing: 14,
                                      horizontalMargin: 12,
                                      dataRowMinHeight: 38,
                                      dataRowMaxHeight: 46,
                                      headingRowHeight: 38,
                                      headingRowColor: WidgetStateProperty.all(primary.withOpacity(0.08)),
                                      columns: [
                                        const DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                        DataColumn(
                                            label: Text(Statics.getLabel('Category', returnKey: true) == '--' ? 'Type' : Statics.getLabel('Category'),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                        DataColumn(label: Text(Statics.getLabel('Name', returnKey: true), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                        DataColumn(label: Text(Statics.getLabel('doorBhash', returnKey: true), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                        DataColumn(
                                            label: Text(Statics.getLabel('CurrentTrail', returnKey: true) == '--' ? 'Current Trail' : Statics.getLabel('CurrentTrail'),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                      ],
                                      rows: [
                                        for (int i = 0; i < widget.selectedItems.length; i++)
                                          DataRow(
                                            cells: [
                                              DataCell(Text('${i + 1}', style: const TextStyle(fontSize: 12))),
                                              DataCell(
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: widget.selectedItems[i].isSajjan ? Colors.blue.shade50 : Colors.teal.shade50,
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: widget.selectedItems[i].isSajjan ? Colors.blue.shade300 : Colors.teal.shade300,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    widget.selectedItems[i].isSajjan ? Statics.getLabel('sajjan', returnKey: true) : Statics.getLabel('anya', returnKey: true),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: widget.selectedItems[i].isSajjan ? Colors.blue.shade800 : Colors.teal.shade800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(Text(widget.selectedItems[i].name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                                              DataCell(Text(widget.selectedItems[i].mobile, style: const TextStyle(fontSize: 12))),
                                              DataCell(Text(widget.selectedItems[i].trail.isNotEmpty ? widget.selectedItems[i].trail : '-', style: const TextStyle(fontSize: 11.5))),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── 2. Select New Geo Location Section ──
                    Row(
                      children: [
                        Icon(Icons.add_location_alt_rounded, size: 18, color: primary),
                        const SizedBox(width: 6),
                        Text(
                          Statics.getLabel('SelectNewGeo', returnKey: true) == '--' ? 'Select New Geo Location' : Statics.getLabel('SelectNewGeo'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (_isLoadingGeo)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      ChangeNotifierProvider.value(
                        value: _geoController,
                        child: Consumer<GeoHierarchyController>(
                          builder: (context, ctrl, _) {
                            final vastiId = ctrl.getSelectedValue(GeoLevel.Vasti);
                            final graamId = ctrl.getSelectedValue(GeoLevel.Graam);
                            final bool isVastiOrGraamSelected = (vastiId != null && vastiId.trim().isNotEmpty) || (graamId != null && graamId.trim().isNotEmpty);
                            final selectedTargetName = (vastiId != null && vastiId.trim().isNotEmpty) ? ctrl.state.selectedNames[GeoLevel.Vasti] : ctrl.state.selectedNames[GeoLevel.Graam];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                GeoDropdownWidget(
                                  level: GeoLevel.Mahaanagar,
                                  title: 'Mahaanagar',
                                  controller: ctrl,
                                  decoration: styledDropdownDecoration(Statics.getLabel("Mahaanagar")),
                                ),
                                const SizedBox(height: 8),
                                GeoDropdownWidget(
                                  level: GeoLevel.Vibhaag,
                                  title: 'Vibhaag',
                                  controller: ctrl,
                                  decoration: styledDropdownDecoration(Statics.getLabel("Vibhaag")),
                                ),
                                if (ctrl.hasItems(GeoLevel.Bhaag)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.Bhaag,
                                    title: 'Bhaag',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("Bhaag")),
                                  ),
                                ],
                                if (ctrl.hasItems(GeoLevel.Nagar)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.Nagar,
                                    title: 'Nagar',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("Nagar")),
                                  ),
                                ],
                                if (ctrl.hasItems(GeoLevel.upnagarUpkhanda)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.upnagarUpkhanda,
                                    title: 'upnagarUpkhanda',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("upnagarUpkhanda")),
                                  ),
                                ],
                                if (ctrl.hasItems(GeoLevel.Mandal)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.Mandal,
                                    title: 'Mandal',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("Mandal")),
                                  ),
                                ],
                                if (ctrl.hasItems(GeoLevel.Graam)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.Graam,
                                    title: 'Graam',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("Graam")),
                                    isSankalpit: true,
                                  ),
                                ],
                                if (ctrl.hasItems(GeoLevel.Vasti)) ...[
                                  const SizedBox(height: 8),
                                  GeoDropdownWidget(
                                    level: GeoLevel.Vasti,
                                    title: 'Vasti',
                                    controller: ctrl,
                                    decoration: styledDropdownDecoration(Statics.getLabel("Vasti")),
                                    isSankalpit: true,
                                  ),
                                ],
                                const SizedBox(height: 10),

                                // Validation Indicator Box
                                if (!isVastiOrGraamSelected)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.orange.shade300),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline, size: 16, color: Colors.orange.shade800),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            Statics.getLabel('SelectVastiOrGraamValidation', returnKey: true) == '--'
                                                ? 'वस्ती किंवा ग्राम निवडणे आवश्यक आहे'
                                                : Statics.getLabel('SelectVastiOrGraamValidation'),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.orange.shade900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.green.shade300),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, size: 16, color: Colors.green),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            'निवडलेले स्थान: ${selectedTargetName ?? "-"}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.green.shade900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // ── Dialog Actions ──
            ChangeNotifierProvider.value(
              value: _geoController,
              child: Consumer<GeoHierarchyController>(
                builder: (context, ctrl, _) {
                  final vastiId = ctrl.getSelectedValue(GeoLevel.Vasti);
                  final graamId = ctrl.getSelectedValue(GeoLevel.Graam);
                  final bool isVastiOrGraamSelected = (vastiId != null && vastiId.trim().isNotEmpty) || (graamId != null && graamId.trim().isNotEmpty);
                  final selectedTargetId = (vastiId != null && vastiId.trim().isNotEmpty) ? vastiId : (graamId ?? '');

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
                        child: Text(Statics.getLabel('Cancel')),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: isVastiOrGraamSelected ? primary : Colors.grey.shade400,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: (isVastiOrGraamSelected && !_isSubmitting && !_isLoadingGeo) ? () => _submitChangeGeo(selectedTargetId) : null,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check, size: 17),
                                  const SizedBox(width: 5),
                                  Text(
                                    Statics.getLabel('Submit', returnKey: true) == '--' ? 'Submit' : Statics.getLabel('Submit'),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
