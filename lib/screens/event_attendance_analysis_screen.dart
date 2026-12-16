import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/dropdown_level_responsemodel.dart';
import '../models/response_model/upastit_report_resp_model.dart';
import '../utils/globals.dart';
import '../utils/stable_geounit_class.dart';
import 'event_attendance_screen.dart' show AttendanceStatus, AttendanceStatusVars;

/// Attendance Analysis (`getupastitreport`) screen showing Karyakshetra selector,
/// distinct analytics-styled summary Stat Cards Grid, and Level-wise / Daayitva-wise
/// breakdown table with a fixed left label column and scrollable count columns.
class EventAttendanceAnalysisScreen extends StatefulWidget {
  static const String routeName = '/event-attendance-analysis';

  const EventAttendanceAnalysisScreen({super.key});

  @override
  State<EventAttendanceAnalysisScreen> createState() => _EventAttendanceAnalysisScreenState();
}

class _EventAttendanceAnalysisScreenState extends State<EventAttendanceAnalysisScreen> {
  static const Color _primaryPurple = Color(0xFF7B1FA2);
  static const Color _accentPurple = Color(0xFF9C2AA0);

  final _geoController = createGeoController();
  bool _isInitializing = true;

  int? _eventId;
  String? _eventName;

  bool _isLoading = true;
  bool _isExporting = false;
  UpastitReportRespModel? _report;

  /// 0 = Level Wise (`slevel`), 1 = Daayitva Wise (`dlevel`)
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initFromArgs());
  }

  void _initFromArgs() async {
    try {
      final DropDownModel dm = await MyAppGlobals.getLevelLDB();
      await _geoController.initialize(dm);
    } catch (e, st) {
      log('Error initializing GeoUnit filter dialog: $e', error: e, stackTrace: st);
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) {
      _eventId = args;
    } else if (args is Map) {
      final rawEventId = args['eventID'] ?? args['eventId'];
      _eventId = rawEventId is int ? rawEventId : int.tryParse('${rawEventId ?? ''}');
      final rawGeoId = args['geoUnitID'] ?? args['geoUnitId'];
      /*_initialGeoUnitId = rawGeoId is int ? rawGeoId : int.tryParse('${rawGeoId ?? ''}');
      _initialGeoUnitName = args['geoUnitName']?.toString().trim();*/
      _eventName = args['eventName']?.toString().trim();
    }

    /*_selectedGeoUnitId = int.tryParse((_geoController.deepestSelectedGeoUnitId ?? _initialGeoUnitId).toString());
    _selectedGeoUnitName = (_initialGeoUnitName != null && _initialGeoUnitName!.isNotEmpty)
        ? _geoController.deepestSelectedGeoUnitId ?? _initialGeoUnitName
        : _geoController.deepestSelectedGeoUnitId ?? Statics.userDetails['geoUnitName']?.toString().trim();*/

    _fetchReport();
  }

  Future<void> _fetchReport() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final resp = await Statics.getUpastitReportData(
        eventID: _eventId,
        geoUnitID: int.tryParse(_geoController.deepestSelectedGeoUnitId ?? "0"),
      );
      if (!mounted) return;

      if (resp == null || (resp.status != 'Success' && resp.status != '200')) {
        Statics.showToast(resp?.message?.isNotEmpty == true ? resp!.message! : Statics.getLabel('unableToCompleteProcess'));
      }
      setState(() {
        _report = resp;
        _isLoading = false;
      });
    } catch (e, st) {
      log('Exception in _fetchReport: $e', error: e, stackTrace: st);
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openGeoUnitPicker() async {
    final result = await showDialog<({int? geoUnitId, String? geoUnitName})>(
      context: context,
      builder: (ctx) => _geoUnitFilterDialog(),
    );
    if (result == null || !mounted) return;

    setState(() {
      // _selectedGeoUnitId = result.geoUnitId;
      // _selectedGeoUnitName = result.geoUnitName;
    });
    await _fetchReport();
  }

  Future<void> _exportReportToExcel() async {
    if (_isExporting) return;
    final report = _report;
    final sRows = report?.slevel ?? [];
    final dRows = report?.dlevel ?? [];

    if (report == null || (sRows.isEmpty && dRows.isEmpty)) {
      Statics.showToast(Statics.getLabel('NoDataFound'));
      return;
    }

    setState(() => _isExporting = true);
    try {
      final Map<String, List<List<dynamic>>> sheets = {};
      if (sRows.isNotEmpty) {
        sheets[Statics.getLabel('levelWiseTab')] = [
          _tableExcelHeaders(Statics.getLabel('Level')),
          ...sRows.map(_detailToExcelRow),
          _totalExcelRow(sRows),
        ];
      }
      if (dRows.isNotEmpty) {
        final dKey = Statics.getLabel('daayitvaWiseTab');
        final uniqueKey = sheets.containsKey(dKey) ? '${dKey}_2' : dKey;
        sheets[uniqueKey] = [
          _tableExcelHeaders(Statics.getLabel('Daayitva')),
          ...dRows.map(_detailToExcelRow),
          _totalExcelRow(dRows),
        ];
      }

      final fileName = 'AttendanceAnalysis_${_eventId ?? 0}_${DateFormat('ddMMyyyyHHmmss').format(DateTime.now())}';
      await Statics.exportMultiSheetExcel(
        sheets: sheets,
        fileName: fileName,
        context: context,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  List<dynamic> _tableExcelHeaders(String labelTitle) => [
        labelTitle,
        Statics.getLabel('sadbhavReportTable7'),
        Statics.getLabel('totalanya_upastiti'),
        Statics.getLabel('AttendancePresent'),
        Statics.getLabel('AttendanceHalf'),
        Statics.getLabel('AttendanceAbsent'),
        Statics.getLabel('NewLabel2'),
        Statics.getLabel('percentage'),
      ];

  List<dynamic> _detailToExcelRow(UpastitCountDetail row) => [
        Statics.getLabel(row.label, returnKey: true),
        row.totalApekshitCnt,
        row.totalUpasthitCnt,
        row.totalPresentCnt,
        row.totalHalfpresentCnt,
        row.totalAbsentCnt,
        row.totalNewJoinedCnt,
        row.totalPercent,
      ];

  List<dynamic> _totalExcelRow(List<UpastitCountDetail> items) {
    final t = _computeTotals(items);
    return [
      Statics.getLabel('Total'),
      t.totalApekshitCnt,
      t.totalUpasthitCnt,
      t.totalPresentCnt,
      t.totalHalfpresentCnt,
      t.totalAbsentCnt,
      t.totalNewJoinedCnt,
      ((t.totalPresentCnt + t.totalHalfpresentCnt) / t.totalApekshitCnt) * 100, //"--",
    ];
  }

  UpastitCountDetail _computeTotals(List<UpastitCountDetail> items) {
    int apekshit = 0;
    int upasthit = 0;
    int present = 0;
    int half = 0;
    int absent = 0;
    int newJoined = 0;
    double percent = 0;
    for (final item in items) {
      apekshit += item.totalApekshitCnt;
      upasthit += item.totalUpasthitCnt;
      present += item.totalPresentCnt;
      half += item.totalHalfpresentCnt;
      absent += item.totalAbsentCnt;
      newJoined += item.totalNewJoinedCnt;
      percent += item.totalPercent;
    }
    return UpastitCountDetail(
      label: Statics.getLabel('Total'),
      totalApekshitCnt: apekshit,
      totalUpasthitCnt: upasthit,
      totalPresentCnt: present,
      totalHalfpresentCnt: half,
      totalAbsentCnt: absent,
      totalNewJoinedCnt: newJoined,
      totalPercent: ((present + half) / apekshit) * 100, //0, //percent,//percent/items.length,
    );
  }

  List<UpastitCountDetail> get _activeRows {
    if (_selectedTabIndex == 0) {
      return _report?.slevel ?? const [];
    }
    return _report?.dlevel ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      appBar: AppBar(
        backgroundColor: _accentPurple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Statics.getLabel('attendanceAnalysis'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
            ),
            if (_eventName != null && _eventName!.isNotEmpty)
              Text(
                _eventName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w500),
              ),
          ],
        ),
        /*actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: Statics.getLabel('refresh'),
            onPressed: _isLoading ? null : _fetchReport,
          ),
        ],*/
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_isLoading || _isExporting) ? null : _exportReportToExcel,
        label: _isExporting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
              )
            : const Icon(Icons.download_rounded, color: Colors.white),
        backgroundColor: Colors.green,
        tooltip: Statics.getLabel('ExportToExcel'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accentPurple))
          : RefreshIndicator(
              color: _accentPurple,
              onRefresh: _fetchReport,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  _buildAnalyticsSummaryCard(),
                  const SizedBox(height: 14),
                  _buildKaryakshetraHeader(),
                  const SizedBox(height: 16),
                  _buildSegmentedToggle(),
                  const SizedBox(height: 18),
                  Row(
                    spacing: 2,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "* " + Statics.getLabel('Note') + " : ",
                        style: TextStyle(
                            fontSize: 12, color: Colors.red.shade700, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: Colors.red, fontStyle: FontStyle.italic),
                      ),
                      Flexible(
                        child: Text(
                          Statics.getLabel('tableNote'),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600, backgroundColor: Colors.yellow.shade200, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildAnalysisTableCard(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
    );
  }

  Widget _buildKaryakshetraHeader() {
    final geoLabel = _geoController.deepestSelectedGeoUnitName;
    final levelLabel = Statics.getLabel(_geoController.deepestSelectedLevelName ?? "Praant");
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9D5FF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        spacing: 10,
        children: [
          Text(
            '${Statics.getLabel('karyakshetraLabel')}:',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: const Color(0xFFF5ECFE),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _openGeoUnitPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _primaryPurple.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            geoLabel == null ? levelLabel : "$geoLabel - $levelLabel",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _primaryPurple,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _primaryPurple),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          /*if (_geoController.deepestSelectedGeoUnitId != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: Statics.getLabel('deleteMenu'),
              onPressed: _isLoading
                  ? null
                  : () async {
                      await _geoController.loadHierarchyForUser();
                      _fetchReport();
                    },
            ),*/
        ],
      ),
    );
  }

  /// Distinct analytics-oriented Stat Cards Grid powered by `upasitcount`,
  /// visually differentiated from `EventAttendanceStatusScreen`.
  Widget _buildAnalyticsSummaryCard() {
    final counts = _report?.upasitcount;
    final totalCnt = counts?.totalCnt ?? 0;
    final totalExpected = counts?.totalExpected ?? 0;
    final totalNew = counts?.totalisnewCnt ?? 0;
    final totalPresent = counts?.totalPresentCnt ?? 0;
    final totalHalf = counts?.totalHalfpresentCnt ?? 0;
    final totalAbsent = counts?.totalAbsentCnt ?? 0;
    final totalNoResp = counts?.noResponseCnt ?? 0;

    final int attendedSum = totalPresent + totalHalf;
    final int denominator = totalExpected > 0 ? totalExpected : totalCnt;
    final int attendancePct = denominator > 0 ? ((attendedSum * 100) / denominator).round().clamp(0, 100) : 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A148C).withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Analytics Card Header (distinct identity from AttendanceStatus screen)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics_rounded, color: Colors.white, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Statics.getLabel('attendanceSummaryOverview'),
                    style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ),
                /*Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$attendancePct%',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),*/
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.total,
                        count: totalCnt,
                        label: AttendanceStatus.total.label,
                        icon: AttendanceStatus.total.icon,
                      ),
                    ),
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.expected,
                        count: totalExpected,
                        label: AttendanceStatus.expected.label,
                        icon: AttendanceStatus.expected.icon,
                      ),
                    ),
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.isnew,
                        count: totalNew,
                        label: AttendanceStatus.isnew.label,
                        icon: AttendanceStatus.isnew.icon,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.present,
                        count: totalPresent,
                        label: AttendanceStatus.present.label,
                        icon: AttendanceStatus.present.icon,
                      ),
                    ),
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.half,
                        count: totalHalf,
                        label: AttendanceStatus.half.label,
                        icon: AttendanceStatus.half.icon,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.absent,
                        count: totalAbsent,
                        label: AttendanceStatus.absent.label,
                        icon: AttendanceStatus.absent.icon,
                      ),
                    ),
                    Expanded(
                      child: _buildAnalyticsStatTile(
                        status: AttendanceStatus.noResponse,
                        count: totalNoResp,
                        label: AttendanceStatus.noResponse.label,
                        icon: AttendanceStatus.noResponse.icon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsStatTile({
    required AttendanceStatus status,
    required int count,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: status.borderColor.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: 36,
            decoration: BoxDecoration(
              color: status.fgColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '$count',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: status.fgColor),
                      ),
                    ),
                    Icon(icon, size: 15, color: status.fgColor.withValues(alpha: 0.8)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedToggle() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegmentButton(
              index: 0,
              icon: Icons.layers_rounded,
              label: Statics.getLabel('levelWiseTab'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildSegmentButton(
              index: 1,
              icon: Icons.assignment_ind_rounded,
              label: Statics.getLabel('daayitvaWiseTab'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isActive = _selectedTabIndex == index;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        if (_selectedTabIndex != index) {
          setState(() => _selectedTabIndex = index);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [_accentPurple, _primaryPurple],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: isActive ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isActive ? Colors.white : const Color(0xFF4B5563)),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : const Color(0xFF374151),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Table card with fixed left label column and horizontally scrollable count columns.
  Widget _buildAnalysisTableCard() {
    final rows = _activeRows;
    final String firstColHeader = Statics.getLabel(_selectedTabIndex == 0 ? 'Level' : 'Daayitva');

    if (rows.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            Icon(Icons.table_chart_outlined, size: 42, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(
              Statics.getLabel('NoDataFound'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    const double headerHeight = 54.0;
    const double rowHeight = 50.0;
    const double metricColWidth = 88.0;
    final double leftColWidth = (MediaQuery.sizeOf(context).width * 0.34).clamp(115.0, 155.0);
    final totals = _computeTotals(rows);

    final columns = [
      (title: Statics.getLabel('sadbhavReportTable7'), color: const Color(0xFFD81D9D), getter: (UpastitCountDetail d) => d.totalApekshitCnt),
      (title: Statics.getLabel('totalanya_upastiti'), color: const Color(0xFF1D4ED8), getter: (UpastitCountDetail d) => d.totalUpasthitCnt),
      (title: Statics.getLabel('AttendancePresent'), color: const Color(0xFF15803D), getter: (UpastitCountDetail d) => d.totalPresentCnt),
      (title: Statics.getLabel('AttendanceHalf'), color: const Color(0xFFD97706), getter: (UpastitCountDetail d) => d.totalHalfpresentCnt),
      (title: Statics.getLabel('AttendanceAbsent'), color: const Color(0xFFDC2626), getter: (UpastitCountDetail d) => d.totalAbsentCnt),
      (title: Statics.getLabel('NewLabel2'), color: const Color(0xFF0F766E), getter: (UpastitCountDetail d) => d.totalNewJoinedCnt),
      (title: Statics.getLabel('percentage'), color: const Color(0xFF500F76), getter: (UpastitCountDetail d) => d.totalPercent),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Fixed Left Column (Labels) ──
            Container(
              width: leftColWidth,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Colors.grey.shade200, width: 1.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: headerHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Text(
                      firstColHeader,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
                    ),
                  ),
                  for (int i = 0; i < rows.length; i++)
                    Container(
                      height: rowHeight,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: i.isEven ? Colors.white : const Color(0xFFFAFAFC),
                        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                      ),
                      child: Text(
                        Statics.getLabel(rows[i].label, returnKey: true),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                      ),
                    ),
                  // Total Row (Fixed Left)
                  Container(
                    height: rowHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.centerLeft,
                    color: const Color(0xFFF5ECFE),
                    child: Text(
                      totals.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: _primaryPurple),
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable Right Columns (Counts) ──
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Container(
                      height: headerHeight,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                      ),
                      child: Row(
                        children: [
                          for (final col in columns)
                            SizedBox(
                              width: metricColWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  col.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: col.color),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Data Rows
                    for (int i = 0; i < rows.length; i++)
                      Container(
                        height: rowHeight,
                        decoration: BoxDecoration(
                          color: i.isEven ? Colors.white : const Color(0xFFFAFAFC),
                          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                        ),
                        child: Row(
                          children: [
                            for (final col in columns)
                              SizedBox(
                                width: metricColWidth,
                                child: Text(
                                  '${col.getter(rows[i])}${col == columns.last ? "%" : ""}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: col.color),
                                ),
                              ),
                          ],
                        ),
                      ),

                    // Total Row (Scrollable Right)
                    Container(
                      height: rowHeight,
                      color: const Color(0xFFF5ECFE),
                      child: Row(
                        children: [
                          for (final col in columns)
                            SizedBox(
                              width: metricColWidth,
                              child: Text(
                                '${col == columns.last ? col.getter(totals).toStringAsFixed(2) : col.getter(totals)}${col == columns.last ? "%" : ""}', //col == columns.last ? "--" :
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: col.color),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _geoUnitFilterDialog() {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          maxWidth: 560,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.location_city_rounded, color: Color(0xFF7B1FA2), size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Statics.getLabel('selectGeoUnitFilter'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 16),
            Flexible(
              child: _isInitializing
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator(color: Color(0xFF9C2AA0)))),
                    )
                  : SingleChildScrollView(
                      child: ChangeNotifierProvider.value(
                        value: _geoController,
                        child: Consumer<GeoHierarchyController>(
                          builder: (_, ctrl, __) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: ctrl.hierarchy.map((node) {
                                final isRoot = node.level == ctrl.hierarchy.first.level;
                                if (!isRoot && !ctrl.hasItems(node.level)) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: GeoDropdownWidget(
                                    level: node.level,
                                    title: node.levelName,
                                    controller: ctrl,
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: _isInitializing
                      ? null
                      : () async {
                          await _geoController.loadHierarchyForUser();
                          if (mounted) {
                            Navigator.of(context).pop((
                              geoUnitId: int.tryParse(_geoController.deepestSelectedGeoUnitId ?? "0"),
                              geoUnitName: _geoController.deepestSelectedGeoUnitName,
                            ));
                          }
                        },
                  child: Text(Statics.getLabel('clear')),
                ),
                const Spacer(),
                /*TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(Statics.getLabel('Cancel')),
                ),*/
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E24AA),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isInitializing
                      ? null
                      : () {
                          final selectedIdStr = _geoController.deepestSelectedGeoUnitId;
                          final selectedId = int.tryParse(selectedIdStr ?? '');
                          final deepest = _geoController.deepestSelectedLevel;
                          String? selectedName = deepest != null ? _geoController.state.selectedNames[deepest] : null;
                          if (selectedName == null || selectedName.trim().isEmpty || selectedName == '--') {
                            try {
                              selectedName = _geoController.deepestSelectedGeoUnitName;
                            } catch (_) {}
                          }
                          Navigator.of(context).pop((
                            geoUnitId: selectedId ?? 0,
                            geoUnitName: (selectedName != null && selectedName.trim().isNotEmpty && selectedName != '--') ? selectedName.trim() : Statics.getLabel("Praant"),
                          ));
                        },
                  child: Text(Statics.getLabel('Submit')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/*
class _GeoUnitFilterDialog extends StatefulWidget {
  final GeoHierarchyController geoController;
  final int? currentGeoUnitId;
  final int? fallbackGeoUnitId;
  final String? fallbackGeoUnitName;

  const _GeoUnitFilterDialog({
    required this.geoController,
    required this.currentGeoUnitId,
    required this.fallbackGeoUnitId,
    required this.fallbackGeoUnitName,
  });

  @override
  State<_GeoUnitFilterDialog> createState() => _GeoUnitFilterDialogState();
}

class _GeoUnitFilterDialogState extends State<_GeoUnitFilterDialog> {
  final GeoHierarchyController _geoController = createGeoController();
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initGeo();
  }

  Future<void> _initGeo() async {
    try {
      final DropDownModel dm = await MyAppGlobals.getLevelLDB();
      await _geoController.initialize(dm);
      final targetId = widget.currentGeoUnitId?.toString();
      await _geoController.setHierarchyFromGeoUnitId(geoUnitId: targetId);
    } catch (e, st) {
      log('Error initializing GeoUnit filter dialog: $e', error: e, stackTrace: st);
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  @override
  void dispose() {
    _geoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          maxWidth: 560,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.location_city_rounded, color: Color(0xFF7B1FA2), size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Statics.getLabel('selectGeoUnitFilter'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 16),
            Flexible(
              child: _isInitializing
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator(color: Color(0xFF9C2AA0)))),
                    )
                  : SingleChildScrollView(
                      child: ChangeNotifierProvider.value(
                        value: _geoController,
                        child: Consumer<GeoHierarchyController>(
                          builder: (_, ctrl, __) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: ctrl.hierarchy.map((node) {
                                final isRoot = node.level == ctrl.hierarchy.first.level;
                                if (!isRoot && !ctrl.hasItems(node.level)) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: GeoDropdownWidget(
                                    level: node.level,
                                    title: node.levelName,
                                    controller: ctrl,
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: _isInitializing
                      ? null
                      : () async {
                          await _geoController.loadHierarchyForUser();
                          if (mounted) {
                            Navigator.of(context).pop((
                              geoUnitId: _geoController.deepestSelectedGeoUnitId,
                              geoUnitName: _geoController.deepestSelectedGeoUnitName,
                            ));
                          }
                        },
                  child: Text(Statics.getLabel('clear')),
                ),
                const Spacer(),
                */
/*TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(Statics.getLabel('Cancel')),
                ),*/ /*

                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E24AA),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isInitializing
                      ? null
                      : () {
                          final selectedIdStr = _geoController.deepestSelectedGeoUnitId;
                          final selectedId = int.tryParse(selectedIdStr ?? '');
                          final deepest = _geoController.deepestSelectedLevel;
                          String? selectedName = deepest != null ? _geoController.state.selectedNames[deepest] : null;
                          if (selectedName == null || selectedName.trim().isEmpty || selectedName == '--') {
                            try {
                              selectedName = _geoController.deepestSelectedGeoUnitName;
                            } catch (_) {}
                          }
                          Navigator.of(context).pop((
                            geoUnitId: selectedId ?? widget.fallbackGeoUnitId,
                            geoUnitName: (selectedName != null && selectedName.trim().isNotEmpty && selectedName != '--') ? selectedName.trim() : widget.fallbackGeoUnitName,
                          ));
                        },
                  child: Text(Statics.getLabel('Submit')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
*/
