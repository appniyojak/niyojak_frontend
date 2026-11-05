import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/event_master_list_resp_model.dart';
import '../screens/edit_event.dart';
import '../widgets/app_drawer.dart';
import '../widgets/event_card.dart';

String _formatDate(String? d) {
  if (d == null || d.trim().isEmpty) return '-';
  try {
    return DateFormat('dd/MM/yyyy').format(DateTime.parse(d));
  } catch (_) {
    return d;
  }
}

String _getStatusLabel(int? isfuture) {
  if (isfuture == 1) return Statics.getLabel('upcomingEventLabel');
  if (isfuture == 2) return Statics.getLabel('ongoingEventLabel');
  if (isfuture == 0) return Statics.getLabel('completedEventLabel');
  return '-';
}

String _getRsvpStatus(int? code) {
  if (code == 1) return Statics.getLabel('Present');
  if (code == 2) return Statics.getLabel('AttendanceHalf');
  if (code == 0) return Statics.getLabel('Absent');
  return '-';
}

/// Columns exported for each sheet: header = field key name, value = getter.
final Map<String, Object? Function(EventMaster)> _eventExcelColumns = {
  'ID': (e) => e.eventID,
  Statics.getLabel('EventName'): (e) => e.eventName,
  Statics.getLabel('EventType'): (e) => e.eventTypeCode,
  Statics.getLabel('Description'): (e) => e.description,
  Statics.getLabel('PreparationDetail'): (e) => e.preparationDetail,
  Statics.getLabel('FromDate'): (e) => _formatDate(e.fromDateStr ?? e.eventDateStr),
  Statics.getLabel('ToDate'): (e) => _formatDate(e.toDateStr ?? e.eventDateStr ?? e.fromDateStr),
  Statics.getLabel('FromTime'): (e) => e.fromTimeStr,
  Statics.getLabel('ToTime'): (e) => e.toTimeStr,
  Statics.getLabel('Venue'): (e) => e.venue,
  Statics.getLabel('TargetGeoUnit'): (e) => e.geoUnitName,
  Statics.getLabel('EventOwner'): (e) => e.ownerSwayamsevakName,
  Statics.getLabel('doorabhaash'): (e) => e.ownerSwayamsevakMobileNumber,
  Statics.getLabel('Apekshit'): (e) => e.apekshitCnt ?? 0,
  Statics.getLabel('Present'): (e) => e.presentCnt ?? 0,
  Statics.getLabel('AttendanceHalf'): (e) => e.halfCnt ?? 0,
  Statics.getLabel('Absent'): (e) => e.absentCnt ?? 0,
  Statics.getLabel('Status'): (e) => _getStatusLabel(e.isfuture),
  Statics.getLabel('attendance'): (e) => _getRsvpStatus(e.pStatus),
  Statics.getLabel('ReasonLabel'): (e) => (e.reason != null && e.reason!.isNotEmpty) ? e.reason : ((e.areason != null && e.areason!.isNotEmpty) ? e.areason : '-'),
  Statics.getLabel('Sharing'): (e) => e.isSharing == 1 ? Statics.getLabel('ConfirmationYes') : Statics.getLabel('ConfirmationNo'),
};

/// Everything the background isolate needs (plain data only).
class _EventExcelPayload {
  final List<EventMaster> upcoming;
  final List<EventMaster> ongoing;
  final List<EventMaster> past;
  final String upcomingSheetName;
  final String ongoingSheetName;
  final String pastSheetName;
  final String? languagePreference;

  _EventExcelPayload({
    required this.upcoming,
    required this.ongoing,
    required this.past,
    required this.upcomingSheetName,
    required this.ongoingSheetName,
    required this.pastSheetName,
    this.languagePreference,
  });
}

/// Runs in a background isolate via compute().
Uint8List? _buildEventExcel(_EventExcelPayload p) {
  if (p.languagePreference != null) {
    Statics.userDetails['languagePreference'] = p.languagePreference;
  }
  final excel = ex.Excel.createExcel(); // always has 'Sheet1'

  // First available dataset goes INTO 'Sheet1', which gets renamed afterwards.
  String? firstName;
  ex.Sheet sheetFor(String name) {
    if (firstName == null) {
      firstName = name;
      return excel['Sheet1'];
    }
    return excel[name];
  }

  if (p.ongoing.isNotEmpty) {
    _writeSheet<EventMaster>(sheetFor(p.ongoingSheetName), _eventExcelColumns, p.ongoing);
  }
  if (p.upcoming.isNotEmpty) {
    _writeSheet<EventMaster>(sheetFor(p.upcomingSheetName), _eventExcelColumns, p.upcoming);
  }
  if (p.past.isNotEmpty) {
    _writeSheet<EventMaster>(sheetFor(p.pastSheetName), _eventExcelColumns, p.past);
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
    return Uint8List.fromList(xlsx);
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

String _safeFileName(String name) => name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();

class SearchEvent extends StatefulWidget {
  static const routeName = '/search-event-screen';

  @override
  _SearchEventState createState() => _SearchEventState();
}

class _SearchEventState extends State<SearchEvent> with TickerProviderStateMixin {
  late TabController _tabController;
  late TabController _tabController2;

  final _searchController = TextEditingController();
  DateTime? _fromDate;
  final _fromDateCntrl = TextEditingController();
  DateTime? _toDate;
  final _toDateCntrl = TextEditingController();

  // 0 = मी अपेक्षित, 1 = अन्य कार्यक्रम
  int isanya = 0;

  // Separate event lists for sub-tabs:
  // Tab 0: Upcoming (isfuture = 1)
  // Tab 1: Ongoing  (isfuture = 2) - Middle tab!
  // Tab 2: Past     (isfuture = 0) - Last tab!
  List<EventMaster>? _upcomingList;
  List<EventMaster>? _ongoingList;
  List<EventMaster>? _pastList;

  bool _isSearching = false;
  bool _isLoadingUpcoming = false;
  bool _isLoadingOngoing = false;
  bool _isLoadingPast = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController2 = TabController(length: 3, vsync: this);
    // _tabController.addListener(_handleTabChange);
    // _tabController2.addListener(_handleSubTabChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => initData());
  }

  initData() async {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    if (args != null && args != "0") {
      await _performSearch(specificEventId: int.tryParse(args) ?? 0);
    }
  }

  @override
  void dispose() {
    // _tabController.removeListener(_handleTabChange);
    // _tabController2.removeListener(_handleSubTabChange);
    _tabController.dispose();
    _tabController2.dispose();
    _searchController.dispose();
    _fromDateCntrl.dispose();
    _toDateCntrl.dispose();
    super.dispose();
  }

  /*void _handleTabChange() {
    if (mounted) {
      if (_tabController.index == 1 && !_hasSearched) {
        _performSearch();
      }
      setState(() {});
    }
  }

  void _handleSubTabChange() {
    if (mounted && _tabController.index == 1) {
      final index = _tabController2.index;
      _fetchTabEvents(index);
    }
  }*/

  _pickFromDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 80),
      lastDate: DateTime(DateTime.now().year + 80),
    );

    if (date != null) {
      if (_toDate != null && _toDate!.isBefore(date)) {
        Statics.showToast(Statics.getLabel("fromDateValidation"));
        return;
      }
      setState(() {
        _fromDate = date;
        _fromDateCntrl.text = DateFormat('dd-MMM-yyyy').format(date);
      });
    }
  }

  _pickToDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 80),
      lastDate: DateTime(DateTime.now().year + 80),
    );

    if (date != null) {
      if (_fromDate != null && date.isBefore(_fromDate!)) {
        Statics.showToast(Statics.getLabel("toDateValidation"));
        return;
      }
      setState(() {
        _toDate = date;
        _toDateCntrl.text = DateFormat('dd-MMM-yyyy').format(date);
      });
    }
  }

  /// Main search execution:
  /// Ongoing (middle tab, isfuture = 2) always opens first if not empty;
  /// else opens Upcoming (first tab, isfuture = 1);
  /// with Past (isfuture = 0) as last tab.
  Future<void> _performSearch({int? specificEventId}) async {
    setState(() {
      _isSearching = true;
      _upcomingList = null;
      _ongoingList = null;
      _pastList = null;
      _hasSearched = true;
    });

    final searchString = _searchController.text.trim();
    final frmDate = _fromDate == null ? null : DateFormat('dd-MM-yyyy').format(_fromDate!);
    final toDate = _toDate == null ? null : DateFormat('dd-MM-yyyy').format(_toDate!);

    // Step 1: Check Ongoing first (isfuture: 2)
    final ongoing = await Statics.getEventList(
      eventID: specificEventId == 0 ? null : specificEventId,
      searchPattern: searchString.isEmpty ? null : searchString,
      fromDate: frmDate,
      toDate: toDate,
      isfuture: 2,
      isanya: isanya,
    );

    _ongoingList = ongoing;

    if (ongoing.isNotEmpty) {
      // Ongoing has events! Open Ongoing tab (middle tab, index 1)
      if (mounted) {
        setState(() {
          _isSearching = false;
          _tabController2.index = 1;
        });
        _tabController.animateTo(1);
      }
    } else {
      // Ongoing is empty! Fetch Upcoming (isfuture: 1) and open Upcoming tab (first tab, index 0)
      final upcoming = await Statics.getEventList(
        eventID: specificEventId == 0 ? null : specificEventId,
        searchPattern: searchString.isEmpty ? null : searchString,
        fromDate: frmDate,
        toDate: toDate,
        isfuture: 1,
        isanya: isanya,
      );

      if (mounted) {
        setState(() {
          _upcomingList = upcoming;
          _isSearching = false;
          _tabController2.index = 0;
        });
        _tabController.animateTo(1);
      }
    }
  }

  Future<List<EventMaster>> _fetchSubTabList(int tabIndex) async {
    int isfutureCode = tabIndex == 0 ? 1 : (tabIndex == 1 ? 2 : 0);
    final searchString = _searchController.text.trim();
    final frmDate = _fromDate == null ? null : DateFormat('dd-MM-yyyy').format(_fromDate!);
    final toDate = _toDate == null ? null : DateFormat('dd-MM-yyyy').format(_toDate!);

    return await Statics.getEventList(
      eventID: null,
      searchPattern: searchString.isEmpty ? null : searchString,
      fromDate: frmDate,
      toDate: toDate,
      isfuture: isfutureCode,
      isanya: isanya,
    );
  }

  /// Lazy loader / refresher for individual sub-tabs:
  /// index 0 -> Upcoming (isfuture: 1)
  /// index 1 -> Ongoing  (isfuture: 2)
  /// index 2 -> Past     (isfuture: 0)
  Future<void> _fetchTabEvents(int tabIndex, {bool isRefresh = false}) async {
    if (tabIndex == 0) {
      if (!isRefresh && _upcomingList != null) return;
      setState(() => _isLoadingUpcoming = true);
    } else if (tabIndex == 1) {
      if (!isRefresh && _ongoingList != null) return;
      setState(() => _isLoadingOngoing = true);
    } else {
      if (!isRefresh && _pastList != null) return;
      setState(() => _isLoadingPast = true);
    }

    final list = await _fetchSubTabList(tabIndex);

    if (!mounted) return;
    setState(() {
      if (tabIndex == 0) {
        _upcomingList = list;
        _isLoadingUpcoming = false;
      } else if (tabIndex == 1) {
        _ongoingList = list;
        _isLoadingOngoing = false;
      } else {
        _pastList = list;
        _isLoadingPast = false;
      }
    });
  }

  Widget _confirmRow(IconData icon, String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF9C2AA0)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Future<void> _onExportPressed() async {
    // If no search has been performed and no lists have been loaded
    if (!_hasSearched && _upcomingList == null && _ongoingList == null && _pastList == null) {
      Statics.showToast(Statics.getLabel('noDataFoundTryAnotherSearch'));
      return;
    }

    // Lazy load any un-fetched lists so export includes all matching categories
    Statics.showLoaderDialog(context);
    try {
      if (_upcomingList == null) _upcomingList = await _fetchSubTabList(0);
      if (_ongoingList == null) _ongoingList = await _fetchSubTabList(1);
      if (_pastList == null) _pastList = await _fetchSubTabList(2);
      if (mounted) setState(() {});
    } catch (e) {
      log('Error fetching missing lists for export: $e');
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }

    final upcoming = _upcomingList ?? [];
    final ongoing = _ongoingList ?? [];
    final past = _pastList ?? [];
    final total = upcoming.length + ongoing.length + past.length;

    if (total == 0) {
      if (mounted) Statics.showToast(Statics.getLabel('noDataFoundTryAnotherSearch'));
      return;
    }

    // Summary + confirmation dialog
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
              Statics.getLabel('AllRecords'),
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            if (ongoing.isNotEmpty) _confirmRow(Icons.event_available, Statics.getLabel('ongoingEventLabel'), ongoing.length),
            if (upcoming.isNotEmpty) _confirmRow(Icons.event, Statics.getLabel('upcomingEventLabel'), upcoming.length),
            if (past.isNotEmpty) _confirmRow(Icons.event_busy, Statics.getLabel('completedEventLabel'), past.length),
            const Divider(height: 20),
            _confirmRow(Icons.table_chart_rounded, Statics.getLabel('Total'), total),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Statics.getLabel('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF9C2AA0)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Statics.getLabel('DoDownload')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    Statics.showLoaderDialog(context);
    try {
      final bytes = await compute(
        _buildEventExcel,
        _EventExcelPayload(
          upcoming: upcoming,
          ongoing: ongoing,
          past: past,
          upcomingSheetName: _safeSheetName(Statics.getLabel('upcomingEventLabel'), 'Upcoming'),
          ongoingSheetName: _safeSheetName(Statics.getLabel('ongoingEventLabel'), 'Ongoing'),
          pastSheetName: _safeSheetName(Statics.getLabel('completedEventLabel'), 'Completed'),
          languagePreference: Statics.userDetails['languagePreference']?.toString(),
        ),
      );
      if (bytes == null) throw Exception('Could not build the Excel file');

      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${_safeFileName(Statics.getLabel('searchEventsScreenLabel', returnKey: true).replaceAll(" / ", "_").replaceAll(" ", "_"))}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '${directory.path}/$fileName';

      final file = File(path);
      await file.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);

      await OpenFilex.open(path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Statics.getLabel('ExportToExcelSuccess', returnKey: true)),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e, st) {
      log('exportToExcel failed: $e', error: e, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${Statics.getLabel("ExportToExcelFailed")}: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _fromDateCntrl.clear();
      _toDateCntrl.clear();
      _fromDate = null;
      _toDate = null;
      isanya = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool canPopScreen = _tabController.index == 0;

    return PopScope(
      canPop: canPopScreen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_tabController.index == 1) {
          _tabController.animateTo(0);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F5FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF9C2AA0),
          elevation: 0,
          title: Text(
            Statics.getLabel('searchEventsScreenLabel'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          actions: <Widget>[
            if ((_upcomingList?.isNotEmpty ?? false) || (_ongoingList?.isNotEmpty ?? false) || (_pastList?.isNotEmpty ?? false))
              IconButton(
                padding: const EdgeInsets.all(8),
                icon: const Icon(Icons.download_rounded, color: Colors.white),
                tooltip: Statics.getLabel('ExportToExcel'),
                onPressed: _onExportPressed,
              ),
            IconButton(
              padding: const EdgeInsets.all(8),
              icon: const Icon(Icons.add, color: Colors.white),
              tooltip: Statics.getLabel('EditMenu'),
              onPressed: () {
                Navigator.of(context)
                    .pushNamed(
                  EditEvent.routeName,
                  arguments: Statics.ScreenArguments(0, Statics.getLabel('EditMenu')),
                )
                    .then((result) {
                  if (result == true) {
                    _hasSearched = true;
                    _tabController.animateTo(1);
                    _tabController2.animateTo(0);
                    _fetchTabEvents(0, isRefresh: true);
                  } else if (_hasSearched) {
                    _fetchTabEvents(_tabController2.index, isRefresh: true);
                  }
                });
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            tabs: <Widget>[
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(FontAwesomeIcons.sliders, size: 16),
                    const SizedBox(width: 8),
                    Text(Statics.getLabel("Filters")),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.event_note, size: 18),
                    const SizedBox(width: 8),
                    Text(Statics.getLabel("searchEventsScreenLabel")),
                  ],
                ),
              ),
            ],
          ),
        ),
        drawer: AppDrawer(),
        body: ModalProgressHUD(
          inAsyncCall: _isSearching,
          child: TabBarView(
            controller: _tabController,
            children: <Widget>[
              _buildFilterTab(),
              _buildResultsTab(),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== 1. FILTERS TAB =====================

  Widget _buildFilterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          /*// Header description card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Color(0xFF9C2AA0), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Statics.getLabel('Filters'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'नाव, तारीख आणि वर्गवारीनुसार कार्यक्रम शोधा',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),*/
          const SizedBox(height: 16),

          // Main form card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Name field
                TextFormField(
                  controller: _searchController,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: Statics.getLabel('EventName'),
                    hintText: 'उदा. शाखा वार्षिक उत्सव',
                    prefixIcon: const Icon(Icons.event_outlined, color: Color(0xFF9C2AA0), size: 22),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setState(() => _searchController.clear());
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFFAF9FC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                      borderSide: const BorderSide(color: Color(0xFF9C2AA0), width: 1.5),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Date Span Picker Cards
                Row(
                  children: [
                    // From Date
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickFromDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9FC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              const Icon(FontAwesomeIcons.calendarDay, size: 16, color: Color(0xFF9C2AA0)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Statics.getLabel('FromDate'),
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _fromDate != null ? DateFormat('dd-MMM-yyyy').format(_fromDate!) : 'तारीख निवडा',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: _fromDate != null ? FontWeight.w600 : FontWeight.w400,
                                        color: _fromDate != null ? Colors.black87 : Colors.grey.shade500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (_fromDate != null)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _fromDate = null;
                                      _fromDateCntrl.clear();
                                    });
                                  },
                                  child: Icon(Icons.close, size: 16, color: Colors.grey.shade600),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // To Date
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickToDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9FC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              const Icon(FontAwesomeIcons.calendarCheck, size: 16, color: Color(0xFF9C2AA0)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Statics.getLabel('ToDate'),
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _toDate != null ? DateFormat('dd-MMM-yyyy').format(_toDate!) : 'तारीख निवडा',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: _toDate != null ? FontWeight.w600 : FontWeight.w400,
                                        color: _toDate != null ? Colors.black87 : Colors.grey.shade500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (_toDate != null)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _toDate = null;
                                      _toDateCntrl.clear();
                                    });
                                  },
                                  child: Icon(Icons.close, size: 16, color: Colors.grey.shade600),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ==================== isanya Filter (मी अपेक्षित, अन्य कार्यक्रम) ====================
                Row(
                  children: [
                    const Icon(Icons.category_outlined, size: 16, color: Color(0xFF9C2AA0)),
                    const SizedBox(width: 6),
                    Text(
                      Statics.getLabel('eventCategory'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Modern Segmented Selector for isanya
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EEF6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      // Option 0: मी अपेक्षित (Me Apekshit)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (isanya != 0) {
                              setState(() => isanya = 0);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isanya == 0 ? const Color(0xFF9C2AA0) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: isanya == 0
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF9C2AA0).withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.how_to_reg_outlined,
                                  size: 16,
                                  color: isanya == 0 ? Colors.white : Colors.black87,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  Statics.getLabel('meApekshit'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isanya == 0 ? FontWeight.w700 : FontWeight.w500,
                                    color: isanya == 0 ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),

                      // Option 1: अन्य कार्यक्रम (Other Events)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (isanya != 1) {
                              setState(() => isanya = 1);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isanya == 1 ? const Color(0xFF9C2AA0) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: isanya == 1
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF9C2AA0).withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.groups_outlined,
                                  size: 16,
                                  color: isanya == 1 ? Colors.white : Colors.black87,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  Statics.getLabel('anyaKaryakram'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isanya == 1 ? FontWeight.w700 : FontWeight.w500,
                                    color: isanya == 1 ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.search_rounded, size: 20),
                  label: Text(
                    Statics.getLabel('Search'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C2AA0),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _performSearch(),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(
                    Statics.getLabel('clear'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade800,
                    side: BorderSide(color: Colors.grey, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _clearFilters,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===================== 2. RESULTS TAB =====================

  Widget _buildResultsTab() {
    return Column(
      children: <Widget>[
        // Sub-TabBar (Upcoming | Ongoing | Past)
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController2,
            indicatorColor: const Color(0xFF9C2AA0),
            indicatorWeight: 3,
            labelColor: const Color(0xFF9C2AA0),
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            tabs: <Widget>[
              // Tab 0: Upcoming Events (isfuture = 1)
              Tab(
                text: Statics.getLabel("upcomingEventLabel"),
              ),
              // Tab 1: Ongoing Events (isfuture = 2) - Middle Tab
              Tab(
                text: Statics.getLabel("ongoingEventLabel"),
              ),
              // Tab 2: Past Events (isfuture = 0) - Last Tab
              Tab(
                text: Statics.getLabel("completedEventLabel"),
              ),
            ],
          ),
        ),

        // Sub-TabBarView
        Expanded(
          child: TabBarView(
            controller: _tabController2,
            children: [
              _buildTabList(0, _upcomingList, _isLoadingUpcoming, Statics.getLabel("upcomingEventLabel")),
              _buildTabList(1, _ongoingList, _isLoadingOngoing, Statics.getLabel("ongoingEventLabel")),
              _buildTabList(2, _pastList, _isLoadingPast, Statics.getLabel("completedEventLabel")),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabList(int tabIndex, List<EventMaster>? list, bool isLoading, String tabTitle) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF9C2AA0)),
      );
    }

    if (list == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(
              'माहिती आणण्यासाठी कृपया शोधा',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => _fetchTabEvents(tabIndex),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C2AA0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('माहिती मिळवा'),
            ),
          ],
        ),
      );
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFF3E5F5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.event_busy_outlined, size: 40, color: Color(0xFF9C2AA0)),
              ),
              const SizedBox(height: 16),
              Text(
                Statics.getLabel('noDataFoundTryAnotherSearch'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              Text(
                '$tabTitle मध्ये सध्या कोणतेही कार्यक्रम उपलब्ध नाहीत.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('फिल्टर बदला'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF9C2AA0),
                  side: const BorderSide(color: Color(0xFF9C2AA0)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _tabController.animateTo(0),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF9C2AA0),
      onRefresh: () => _fetchTabEvents(tabIndex, isRefresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 24),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return EventCard(
            list[index],
            () => _fetchTabEvents(tabIndex, isRefresh: true),
            isanya,
          );
        },
      ),
    );
  }
}
