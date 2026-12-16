import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/event_attendance_resp_model.dart';
import '../models/response_model/new_search_swayamsevak_model.dart';

/// Attendance status for a single swayamsevak on this event.
enum AttendanceStatus { total, expected, present, half, absent, notSure, noResponse, isnew }

extension AttendanceStatusVars on AttendanceStatus {
  /// Maps to the same Status codes used by updateSwayamsevakEventStatus
  /// (1 = present/yes, 0 = absent/no, 2 = half, 3 = notSure).
  /// noResponse has no pk value — it's never sent to the API, only used
  /// for local filtering/display before a status exists.
  int? get pkValue {
    switch (this) {
      case AttendanceStatus.total:
        return 10;
      case AttendanceStatus.expected:
        return 11;
      case AttendanceStatus.present:
        return 1;
      case AttendanceStatus.absent:
        return 0;
      case AttendanceStatus.half:
        return 2;
      case AttendanceStatus.notSure:
        return 3;
      case AttendanceStatus.isnew:
        return 7;
      case AttendanceStatus.noResponse:
        return null;
    }
  }

  String get label {
    switch (this) {
      case AttendanceStatus.total:
        return Statics.getLabel('Total');
      case AttendanceStatus.expected:
        return Statics.getLabel('Apekshit');
      case AttendanceStatus.present:
        return Statics.getLabel('AttendancePresent');
      case AttendanceStatus.half:
        return Statics.getLabel('AttendanceHalf');
      case AttendanceStatus.absent:
        return Statics.getLabel('AttendanceAbsent');
      case AttendanceStatus.notSure:
        return Statics.getLabel('AttendanceNotSure');
      case AttendanceStatus.noResponse:
        return Statics.getLabel('AttendanceNoResponse');
      case AttendanceStatus.isnew:
        return Statics.getLabel('NewLabel');
    }
  }

  /// Short label used inside the take-attendance status toggle.
  String get shortLabel {
    switch (this) {
      case AttendanceStatus.total:
        return Statics.getLabel('Total');
      case AttendanceStatus.expected:
        return Statics.getLabel('Apekshit');
      case AttendanceStatus.present:
        return Statics.getLabel('AttendancePresentShort');
      case AttendanceStatus.half:
        return Statics.getLabel('AttendanceHalf');
      case AttendanceStatus.absent:
        return Statics.getLabel('AttendanceAbsentShort');
      case AttendanceStatus.notSure:
        return Statics.getLabel('AttendanceNotSureShort');
      case AttendanceStatus.isnew:
        return Statics.getLabel('NewLabel');
      case AttendanceStatus.noResponse:
        return label;
    }
  }

  Color get fgColor {
    switch (this) {
      case AttendanceStatus.total:
        return const Color(0xFF651E8E);
      case AttendanceStatus.expected:
        return const Color(0xFF798E1E);
      case AttendanceStatus.present:
        return const Color(0xFF1E8E3E);
      case AttendanceStatus.half:
        return const Color(0xFFB76E00);
      case AttendanceStatus.absent:
        return const Color(0xFFC62828);
      case AttendanceStatus.notSure:
        return const Color(0xFF00796B);
      case AttendanceStatus.noResponse:
        return const Color(0xFF5F5F5F);
      case AttendanceStatus.isnew:
        return const Color(0xFF1E4B8E);
    }
  }

  Color get bgColor {
    switch (this) {
      case AttendanceStatus.total:
        return const Color(0xFFEEE8F5);
      case AttendanceStatus.expected:
        return const Color(0xFFF2F5E8);
      case AttendanceStatus.present:
        return const Color(0xFFF5F5F5);
      case AttendanceStatus.half:
        return const Color(0xFFFFF8E1);
      case AttendanceStatus.absent:
        return const Color(0xFFFFEBEE);
      case AttendanceStatus.notSure:
        return const Color(0xFFE0F2F1);
      case AttendanceStatus.noResponse:
        return const Color(0xFFF5F5F5);
      case AttendanceStatus.isnew:
        return const Color(0xFFE8EEF5);
    }
  }

  Color get borderColor {
    switch (this) {
      case AttendanceStatus.total:
        return const Color(0xFFEDCDFF);
      case AttendanceStatus.expected:
        return const Color(0xFFEEFFCD);
      case AttendanceStatus.present:
        return const Color(0xFFA5D6A7);
      case AttendanceStatus.half:
        return const Color(0xFFFFE082);
      case AttendanceStatus.absent:
        return const Color(0xFFFFCDD2);
      case AttendanceStatus.notSure:
        return const Color(0xFF80CBC4);
      case AttendanceStatus.noResponse:
        return const Color(0xFFE0E0E0);
      case AttendanceStatus.isnew:
        return const Color(0xFFA5B6D6);
    }
  }

  IconData get icon {
    switch (this) {
      case AttendanceStatus.total:
        return Icons.group;
      case AttendanceStatus.expected:
        return Icons.event_available;
      case AttendanceStatus.present:
        return Icons.check_circle_rounded;
      case AttendanceStatus.half:
        return Icons.access_time_rounded;
      case AttendanceStatus.absent:
        return Icons.cancel_rounded;
      case AttendanceStatus.notSure:
        return Icons.help_center_rounded;
      case AttendanceStatus.noResponse:
        return Icons.help_outline_rounded;
      case AttendanceStatus.isnew:
        return Icons.new_releases;
    }
  }
}

class EventAttendanceStatusScreen extends StatefulWidget {
  static const String routeName = '/event-attendance-status';

  const EventAttendanceStatusScreen({Key? key}) : super(key: key);

  @override
  State<EventAttendanceStatusScreen> createState() => _EventAttendanceStatusScreenState();
}

class _EventAttendanceStatusScreenState extends State<EventAttendanceStatusScreen> {
  int? eventId;

  bool _isLoading = true;
  bool _isTakingAttendance = false;
  bool _isExporting = false;

  /// isUpasthit == 1 -> data is actual ongoing / post-event attendance, organizer can take attendance.
  /// isUpasthit == 0 -> data is pre-event RSVP commitment only, view-only (no editing).
  int _isUpasthit = 0;

  int _totalExpected = 0;
  int _totalPresent = 0;
  int _totalHalf = 0;
  int _totalAbsent = 0;
  int _totalNotSure = 0;
  int _totalNoResponse = 0;
  int _totalisnewCnt = 0;
  int _totalCnt = 0;

  List<AttendanceSwayamsevak> _allSwayamsevak = [];

  /// null == "सगळे" (no status filter).
  AttendanceStatus? _activeFilter = AttendanceStatus.total;

  /// Search keyword (filters by name, daayitva, or mobile).
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  /// Per-row locally-selected status while in take-attendance mode, keyed by swayamsevakId.
  Map<int, AttendanceStatus> _editedStatus = {};

  /// One reason controller per person, seeded with their existing reason.
  Map<int, TextEditingController> _reasonControllers = {};

  /// swayamsevakId currently mid-save.
  int? _savingId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => initData());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (var c in _reasonControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void initData() async {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) {
      eventId = args;
    } else if (args is Map) {
      eventId = args['eventID'] ?? args['eventId'];
    }

    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() => _isLoading = true);

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      setState(() => _isLoading = false);
      return;
    }

    try {
      var inputData = {
        "AppUserID": Statics.userDetails["userID"],
        "EventID": eventId,
      };

      var data = await Statics.getEventStatusForAllSwayamsevakData(inputData);

      if (data == null || (data.status != 'Success' && data.status != '200')) {
        Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
        setState(() => _isLoading = false);
        return;
      }

      _totalExpected = data.totalExpected ?? 0;
      _totalPresent = data.totalPresentCnt ?? 0;
      _totalHalf = data.totalHalfpresentCnt ?? 0;
      _totalAbsent = data.totalAbsentCnt ?? 0;
      _totalNotSure = data.totalNotSureCnt ?? (data.notSure?.length ?? 0);
      _totalNoResponse = data.noResponseCnt ?? 0;
      _totalisnewCnt = data.totalisnewCnt ?? 0;
      _totalCnt = data.totalCnt ?? 0;
      _isUpasthit = data.isUpasthit ?? 0;

      List<AttendanceSwayamsevak> combined = [];
      combined.addAll(data.present ?? []);
      combined.addAll(data.halfpresent ?? []);
      combined.addAll(data.absent ?? []);
      combined.addAll(data.notSure ?? []);
      combined.addAll(data.noResponse ?? []);
      combined.addAll(data.isnew ?? []);

      if (_isTakingAttendance) {
        for (var sw in combined) {
          final id = sw.swayamsevakID;
          if (id != null && !_reasonControllers.containsKey(id)) {
            _reasonControllers[id] = TextEditingController(text: sw.reason ?? '');
            if (sw.status != AttendanceStatus.noResponse) {
              _editedStatus[id] = sw.status;
            }
          }
        }
      }

      setState(() {
        _allSwayamsevak = combined;
        _isLoading = false;
      });
    } catch (e, st) {
      log("exception in _fetchAttendance >>> $e", error: e, stackTrace: st);
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      setState(() => _isLoading = false);
    }
  }

  List<AttendanceSwayamsevak> get _filteredList {
    final q = _searchQuery.trim().toLowerCase();

    return _allSwayamsevak.where((e) {
      // 1. Status filter
      switch (_activeFilter) {
        case null:
        case AttendanceStatus.total:
          break; // no status restriction
        case AttendanceStatus.isnew:
          if (e.isnew != 1) return false;
          break;
        default:
          if (e.status != _activeFilter) return false;
      }

      // 2. Search filter
      if (q.isNotEmpty) {
        final name = (e.fullName ?? '').toLowerCase();
        final dname = (e.dname ?? '').toLowerCase();
        final mobile = (e.mobileNumber ?? '').toLowerCase();
        if (!name.contains(q) && !dname.contains(q) && !mobile.contains(q)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<AttendanceSwayamsevak> get _filteredEditList {
    if (_searchQuery.isEmpty) return _allSwayamsevak;
    final q = _searchQuery.toLowerCase();
    return _allSwayamsevak.where((e) {
      final name = (e.fullName ?? '').toLowerCase();
      final dname = (e.dname ?? '').toLowerCase();
      final mobile = (e.mobileNumber ?? '').toLowerCase();
      return name.contains(q) || dname.contains(q) || mobile.contains(q);
    }).toList();
  }

  void _startTakingAttendance() {
    if (_isUpasthit != 1) {
      Statics.showToast(Statics.getLabel('attendanceOnlyAfterEventStarts'));
      return;
    }

    Map<int, AttendanceStatus> seeded = {};
    Map<int, TextEditingController> reasonCtrls = {};

    for (var sw in _allSwayamsevak) {
      final id = sw.swayamsevakID;
      if (id == null) continue;

      if (sw.status != AttendanceStatus.noResponse) {
        seeded[id] = sw.status;
      }
      reasonCtrls[id] = TextEditingController(text: sw.reason ?? '');
    }

    for (var c in _reasonControllers.values) {
      c.dispose();
    }

    setState(() {
      _editedStatus = seeded;
      _reasonControllers = reasonCtrls;
      _searchCtrl.clear();
      _searchQuery = '';
      _isTakingAttendance = true;
    });
  }

  Future<void> _exitTakingAttendance() async {
    setState(() {
      _isTakingAttendance = false;
      _searchCtrl.clear();
      _searchQuery = '';
    });
    await _fetchAttendance();
  }

  Future<bool> _handleBackPressed() async {
    if (_isTakingAttendance) {
      await _exitTakingAttendance();
      return false;
    }
    return true;
  }

  Future<void> _updateAttendanceFor(AttendanceSwayamsevak person, AttendanceStatus newStatus) async {
    if (_savingId != null) return;
    final id = person.swayamsevakID;
    if (id == null) return;

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      return;
    }

    final reasonText = newStatus == AttendanceStatus.absent ? (_reasonControllers[id]?.text.trim() ?? '') : '';

    setState(() => _savingId = id);

    bool success = false;
    try {
      var inputData = {
        "EventID": eventId,
        "AppUserID": Statics.userDetails["userID"],
        "Status": newStatus.pkValue,
        "SwayamsevakID": id,
        "Remark": reasonText,
      };
      var result = await Statics.changeEventStatusForSwayamsevakData(inputData);
      success = result == true;
    } finally {
      if (mounted) setState(() => _savingId = null);
    }

    if (success) {
      setState(() => _editedStatus[id] = newStatus);
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    } else {
      Statics.showToast(Statics.getLabel('RsvpUpdateFailed'));
    }
  }

  void _onToggleTapped(AttendanceSwayamsevak person, AttendanceStatus opt) {
    final id = person.swayamsevakID;
    if (id == null) return;

    if (opt == AttendanceStatus.absent) {
      setState(() => _editedStatus[id] = AttendanceStatus.absent);
      return;
    }
    _updateAttendanceFor(person, opt);
  }

  Future<void> _onReasonConfirmed(AttendanceSwayamsevak person) async {
    final id = person.swayamsevakID;
    if (id == null) return;

    final controller = _reasonControllers[id];
    if (controller == null || controller.text.trim().isEmpty) {
      Statics.showToast(Statics.getLabel('ReasonValidationMessage'));
      return;
    }
    await _updateAttendanceFor(person, AttendanceStatus.absent);
  }

  Future<void> _exportAttendanceToExcel() async {
    if (_isExporting) return;
    if (_allSwayamsevak.isEmpty) {
      Statics.showToast(Statics.getLabel('NoDataFound'));
      return;
    }

    setState(() => _isExporting = true);
    try {
      final List<List<dynamic>> rows = [
        [
          Statics.getLabel('FullName'),
          Statics.getLabel('Status'),
          Statics.getLabel('Daayitva'),
          Statics.getLabel('Level'),
          Statics.getLabel('NewLabel'),
          // if (_isUpasthit == 1) ...[
          Statics.getLabel('Apekshit'),
          Statics.getLabel('ReasonLabel'),
          // ],
          Statics.getLabel('mobileNumberLabel'),
        ],
      ];

      for (final person in _allSwayamsevak) {
        final name = (person.fullName ?? '').trim();
        final mobile = (person.mobileNumber ?? '').trim();
        final daayitva = (person.dname ?? '').trim();
        final level = (person.sthar ?? '').trim();
        final reason = (person.reason ?? '').trim();
        rows.add([
          name.isEmpty ? '--' : name,
          person.status.label,
          daayitva.isEmpty ? '--' : Statics.getLabel(daayitva, returnKey: true),
          level.isEmpty ? '--' : Statics.getLabel(level, returnKey: true),
          person.isnew == 1 ? Statics.getLabel('ConfirmationYes') : '-',
          // if (_isUpasthit == 1) ...[
          person.expectedIsPresent == null ? '--' : person.expectedLabel,
          reason.isEmpty ? '--' : reason,
          // ],
          mobile.isEmpty ? '--' : mobile,
        ]);
      }

      final sheetName = Statics.getLabel('attendance');
      final fileName = 'EventAttendance_${eventId ?? 0}_${DateFormat('ddMMyyyyHHmmss').format(DateTime.now())}';
      await Statics.exportMultiSheetExcel(
        sheets: {sheetName: rows},
        fileName: fileName,
        context: context,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _makePhoneCall(String? mobile) async {
    if (mobile == null || mobile.trim().isEmpty) return;
    final rawNum = mobile.trim();
    final uri = Uri.parse('tel:$rawNum');
    try {
      if (await UrlLauncher.canLaunchUrl(uri)) {
        await UrlLauncher.launchUrl(uri);
      }
    } catch (e) {
      log('Error launching phone call: $e');
    }
  }

  Future<List<SwayamsevakNewData>> _populateSwayamSevak(String pattern) async {
    if (pattern.trim().length < 2) return [];

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      return [];
    }

    try {
      var inputData = {
        'AppUserID': Statics.userDetails["userID"],
        'GeounitId': 0,
        "SearchText": pattern.trim(),
        "From": "karyakram",
      };

      var swList = await Statics.searchSwayamsevakNewData(inputData);
      return swList ?? [];
    } catch (e, st) {
      log("exception in _populateSwayamSevak >>> $e", error: e, stackTrace: st);
      return [];
    }
  }

  Future<void> _saveMemberFromDialog(
    SwayamsevakNewData suggestion,
    BuildContext dialogCtx,
    void Function(void Function()) setDialogState,
  ) async {
    if (eventId == null) return;
    final swId = suggestion.swayamSevakID;
    if (swId == null) {
      setDialogState(() {});
      return;
    }

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      setDialogState(() {});
      return;
    }

    try {
      var inputData = json.encode({
        "PraantID": 1,
        "EventID": int.parse(eventId.toString()),
        "SwayamsevakID": swId,
        "SoochiID": null,
        "ApekshitOrSharing": "Apekshit",
        "IsUpasthit": 1,
        "ModifiedBy": Statics.userDetails["userID"],
      });

      var data = await Statics.saveEventMembers(inputData);

      if (data == "-1") {
        Statics.showToast(Statics.getLabel('MemberExits'));
        setDialogState(() {});
      } else if (data.isNotEmpty) {
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        if (dialogCtx.mounted) {
          Navigator.of(dialogCtx).pop();
        }
        await _fetchAttendance();
      } else {
        Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
        setDialogState(() {});
      }
    } catch (e, st) {
      log("exception in saveEventMembers >>> $e", error: e, stackTrace: st);
      Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
      setDialogState(() {});
    }
  }

  void _showAddMoreMemberDialog() {
    final TextEditingController swController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
              contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9C2AA0).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF9C2AA0), size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      Statics.getLabel('AddMembers'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.grey, size: 20),
                    onPressed: isSaving ? null : () => Navigator.of(dialogCtx).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              content: SizedBox(
                width: Statics.getDeviceSize(context).width * 0.9,
                child: isSaving
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: Color(0xFF9C2AA0)),
                            const SizedBox(height: 12),
                            Text(
                              Statics.getLabel('addingEllipsis'),
                              style: const TextStyle(fontSize: 13, color: Color(0xFF9C2AA0), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TypeAheadField<SwayamsevakNewData>(
                            controller: swController,
                            autoFlipDirection: true,
                            constraints: const BoxConstraints(maxHeight: 250),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: true,
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: Statics.getLabel('searchSwayamsevakLabel'),
                                  hintText: Statics.getLabel('searchSwayamsevakLabel'),
                                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                                  labelStyle: const TextStyle(fontSize: 13),
                                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF9C2AA0), size: 20),
                                  suffixIcon: controller.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.cancel_rounded, color: Colors.grey, size: 18),
                                          onPressed: () {
                                            controller.clear();
                                            setDialogState(() {});
                                          },
                                        )
                                      : null,
                                  border: const UnderlineInputBorder(),
                                ),
                                onChanged: (_) => setDialogState(() {}),
                              );
                            },
                            suggestionsCallback: (pattern) async {
                              return await _populateSwayamSevak(pattern);
                            },
                            itemBuilder: (context, suggestion) {
                              return ListTile(
                                dense: true,
                                title: Text(
                                  suggestion.fullName ?? "--",
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                subtitle: Wrap(
                                  children: [
                                    if (suggestion.daayitvaGeoUnitName != null && suggestion.daayitvaGeoUnitName!.isNotEmpty)
                                      Text(
                                        "${suggestion.daayitvaGeoUnitName} - ",
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    if (suggestion.levelName != null && suggestion.levelName!.isNotEmpty)
                                      Text(
                                        "${Statics.getLabel(suggestion.levelName ?? '', returnKey: true)} - ",
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    if (suggestion.daayitvaName != null && suggestion.daayitvaName!.isNotEmpty)
                                      Text(
                                        suggestion.daayitvaName!,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    if (suggestion.mobileNumber != null && suggestion.mobileNumber!.isNotEmpty)
                                      Text(
                                        " • ${suggestion.mobileNumber}",
                                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                                      ),
                                  ],
                                ),
                              );
                            },
                            emptyBuilder: (context) {
                              if (swController.text.trim().length < 2) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.all(12),
                                child: Center(
                                  child: Text(
                                    Statics.getLabel('NoDataFound'),
                                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                                  ),
                                ),
                              );
                            },
                            onSelected: (suggestion) async {
                              setDialogState(() {
                                isSaving = true;
                              });
                              await _saveMemberFromDialog(suggestion, dialogCtx, setDialogState);
                            },
                          ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isTakingAttendance,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackPressed();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F5FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF9C2AA0),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () async {
              final shouldPop = await _handleBackPressed();
              if (shouldPop && mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            Statics.getLabel(_isTakingAttendance ? 'attdRegistration' : (_isUpasthit == 1 ? 'AttendanceStatusTitle' : 'expectedAttendees'), returnKey: true),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
          ),
          actions: [
            if (_isTakingAttendance) ...[
              IconButton(
                icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
                tooltip: Statics.getLabel('AddMore'),
                onPressed: _showAddMoreMemberDialog,
              ),
              TextButton.icon(
                onPressed: _exitTakingAttendance,
                icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                label: Text(
                  Statics.getLabel('completed'),
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ] else ...[
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                tooltip: Statics.getLabel('refresh'),
                onPressed: _fetchAttendance,
              ),
            ],
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: (_isLoading || _isExporting) ? null : _exportAttendanceToExcel,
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
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF9C2AA0)))
            : _isTakingAttendance
                ? _buildTakeAttendanceBody()
                : _buildViewBody(),
      ),
    );
  }

  // ---------------- View mode ----------------

  Widget _buildViewBody() {
    return RefreshIndicator(
      color: const Color(0xFF9C2AA0),
      onRefresh: _fetchAttendance,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Banner based on isUpasthit (0 = RSVP view-only, 1 = Live attendance)
          if (_isUpasthit == 0) _buildViewOnlyInfoBanner() else _buildLiveAttendanceBanner(),
          const SizedBox(height: 12),

          // Stat Cards Grid
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.total,
                  count: _totalCnt,
                  label: AttendanceStatus.total.label,
                  icon: AttendanceStatus.total.icon,
                ),
              ),
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.expected,
                  count: _totalExpected,
                  label: AttendanceStatus.expected.label,
                  icon: AttendanceStatus.expected.icon,
                ),
              ),
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.isnew,
                  count: _totalisnewCnt,
                  label: AttendanceStatus.isnew.label,
                  icon: AttendanceStatus.isnew.icon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.present,
                  count: _totalPresent,
                  label: AttendanceStatus.present.label,
                  icon: AttendanceStatus.present.icon,
                ),
              ),
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.half,
                  count: _totalHalf,
                  label: AttendanceStatus.half.label,
                  icon: AttendanceStatus.half.icon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.absent,
                  count: _totalAbsent,
                  label: AttendanceStatus.absent.label,
                  icon: AttendanceStatus.absent.icon,
                ),
              ),
              Expanded(
                child: _buildStatCard(
                  status: AttendanceStatus.noResponse,
                  count: _totalNoResponse,
                  label: AttendanceStatus.noResponse.label,
                  icon: Icons.help_outline_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Informational note for "New" (isnew) label definition
          _buildIsNewNote(),
          const SizedBox(height: 14),

          // Action Buttons: Take Attendance (if isUpasthit == 1) + Add More (whether isUpasthit == 1 or 0)
          if (_isUpasthit == 1)
            Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9C2AA0), Color(0xFF7B1FA2)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9C2AA0).withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _allSwayamsevak.isEmpty ? null : _startTakingAttendance,
                      icon: const Icon(Icons.checklist_rounded, size: 19, color: Colors.white),
                      label: Text(
                        Statics.getLabel("TakeAttendanceButton"),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: _isUpasthit == 1
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF9C2AA0), Color(0xFF7B1FA2)],
                            ),
                      color: _isUpasthit == 1 ? Colors.white : null,
                      border: _isUpasthit == 1 ? Border.all(color: const Color(0xFF9C2AA0), width: 1.5) : null,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9C2AA0).withValues(alpha: _isUpasthit == 1 ? 0.12 : 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _showAddMoreMemberDialog,
                      icon: Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 19,
                        color: _isUpasthit == 1 ? const Color(0xFF9C2AA0) : Colors.white,
                      ),
                      label: Text(
                        Statics.getLabel("AddMore"),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _isUpasthit == 1 ? const Color(0xFF9C2AA0) : Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),

          // Search bar
          _buildSearchBar(hintText: Statics.getLabel('gruhSearchByNameOrNumber')),

          // Horizontal Filter Chips
          const SizedBox(height: 8),
          _buildFilterChips(),
          const SizedBox(height: 12),

          // Count summary line
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${Statics.getLabel("totalDisplayed")}: ${_filteredList.length}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
              ),
              if (_activeFilter != null || _searchQuery.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _activeFilter = null;
                      _searchCtrl.clear();
                      _searchQuery = '';
                    });
                  },
                  child: Text(
                    Statics.getLabel('resetFilter'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF9C2AA0)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Attendees List
          if (_filteredList.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _buildViewCard(_filteredList[index]);
              },
            ),
        ],
      ),
    );
  }

  /// Banner when isUpasthit == 0 (Pre-event RSVP mode: View only).
  Widget _buildViewOnlyInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE7F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD1C4E9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.visibility_rounded, color: Color(0xFF7B1FA2), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // const Row(
                //   children: [
                Text(
                  Statics.getLabel('expRes'),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4A148C)),
                ),
                // SizedBox(width: 6),
                // Text(
                //   '(अपेक्षित प्रतिसाद / RSVP)',
                //   style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Color(0xFF6A1B9A)),
                // ),
                //   ],
                // ),
                const SizedBox(height: 3),
                Text(
                  Statics.getLabel("expResDesc"),
                  style: TextStyle(fontSize: 11.5, color: Colors.purple.shade900.withValues(alpha: 0.85), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Banner when isUpasthit == 1 (Live Attendance mode).
  Widget _buildLiveAttendanceBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFF1B5E20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Statics.getLabel('liveAttd'),
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF1B5E20)),
                ),
                const SizedBox(height: 2),
                Text(
                  Statics.getLabel("liveAttdDesc").replaceAll("{length}", _totalExpected.toString()),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D32)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required AttendanceStatus status,
    required int count,
    required String label,
    required IconData icon,
  }) {
    final bool isSelected = _activeFilter == status;
    return InkWell(
      onTap: () {
        if (status == AttendanceStatus.expected) return;
        setState(() {
          if (_activeFilter == status) {
            _activeFilter = null;
          } else {
            _activeFilter = status;
          }
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: status.bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? status.fgColor : status.borderColor,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: status.fgColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$count',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: status.fgColor),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: status.fgColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 15, color: status.fgColor),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: status.fgColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar({required String hintText}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
        style: const TextStyle(fontSize: 13.5),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.search_rounded, size: 20, color: Colors.grey.shade600),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final options = AttendanceStatus.values;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.where((e) => e != AttendanceStatus.expected && e != AttendanceStatus.notSure).map((opt) {
          final isSelected = _activeFilter == opt;
          final label = opt.label;
          final count = switch (opt) {
            AttendanceStatus.total => _totalCnt,
            AttendanceStatus.expected => _totalExpected,
            AttendanceStatus.present => _totalPresent,
            AttendanceStatus.half => _totalHalf,
            AttendanceStatus.absent => _totalAbsent,
            AttendanceStatus.notSure => _totalNotSure,
            AttendanceStatus.noResponse => _totalNoResponse,
            AttendanceStatus.isnew => _totalisnewCnt,
          };

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _activeFilter = opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF9C2AA0) : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF9C2AA0) : Colors.grey.shade300,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF9C2AA0).withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Statics.getLabel(label, returnKey: true),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withValues(alpha: 0.25) : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                        ),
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

  Widget _buildViewCard(AttendanceSwayamsevak person) {
    final fullName = person.fullName ?? '--';
    final initial = fullName.trim().isNotEmpty ? fullName.trim().characters.first : '?';
    final hasReason = person.reason != null && person.reason!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with initial
              CircleAvatar(
                radius: 19,
                backgroundColor: person.status.bgColor,
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: person.status.fgColor,
                  ),
                ),
              ),

              // Swayamsevak name & details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        if (person.isnew == 1) _buildNewBadge(),
                      ],
                    ),
                    if (person.dname != null && person.dname!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        Statics.getLabel(person.dname!, returnKey: true),
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                    ],
                    if (person.mobileNumber != null && person.mobileNumber!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () => _makePhoneCall(person.mobileNumber),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_rounded, size: 12, color: Color(0xFF9C2AA0)),
                            const SizedBox(width: 4),
                            Text(
                              person.mobileNumber!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF9C2AA0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Actual attendance status pill
              if (person.isnew == 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: person.status.bgColor,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: person.status.borderColor, width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(person.status.icon, size: 13, color: person.status.fgColor),
                      const SizedBox(width: 4),
                      Text(
                        person.status.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: person.status.fgColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          // Previous RSVP commitment badge - ONLY when isUpasthit == 1
          if (_isUpasthit == 1) _buildCommitmentBadge(person),

          // Reason if available
          if (hasReason && _isUpasthit == 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 12, color: Colors.grey.shade600),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${Statics.getLabel("ReasonLabel")}: ${person.reason}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Displays the attendee's previous RSVP commitment (ExpectedIsPresent)
  /// and shows whether they stuck to it or not.
  Widget _buildCommitmentBadge(AttendanceSwayamsevak person) {
    final expected = person.expectedIsPresent;
    final actual = person.status;

    Color bg;
    Color border;
    Color textCol;
    IconData icon;
    String text = "${Statics.getLabel("Apekshit")}: {expected} • ${Statics.getLabel('Actually')}: {actually}";

    if (person.isnew == 1) {
      bg = const Color(0xFFE8EEF5);
      border = const Color(0xFFA5B6D6);
      textCol = const Color(0xFF1E4B8E);
      icon = Icons.person_add_alt_1_rounded;
      text = '${Statics.getLabel("NewLabel")}: ${Statics.getLabel("isNewAttendeeShortNote")}';
    } else if (expected == 1) {
      // Promised Present
      if (actual == AttendanceStatus.present) {
        bg = const Color(0xFFE8F5E9);
        border = const Color(0xFFA5D6A7);
        textCol = const Color(0xFF1B5E20);
        icon = Icons.check_circle_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendancePresent')).replaceAll("{actually}", Statics.getLabel('AttendancePresent'));
      } else if (actual == AttendanceStatus.absent) {
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFFFCDD2);
        textCol = const Color(0xFFB71C1C);
        icon = Icons.warning_amber_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendancePresent')).replaceAll("{actually}", Statics.getLabel('AttendanceAbsent'));
      } else if (actual == AttendanceStatus.half) {
        bg = const Color(0xFFFFF8E1);
        border = const Color(0xFFFFE082);
        textCol = const Color(0xFFB76E00);
        icon = Icons.info_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendancePresent')).replaceAll("{actually}", Statics.getLabel('AttendanceHalf'));
      } else if (actual == AttendanceStatus.notSure) {
        bg = AttendanceStatus.notSure.bgColor;
        border = AttendanceStatus.notSure.borderColor;
        textCol = AttendanceStatus.notSure.fgColor;
        icon = AttendanceStatus.notSure.icon;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendancePresent')).replaceAll("{actually}", Statics.getLabel('AttendanceNotSure'));
      } else {
        bg = const Color(0xFFF5F5F5);
        border = const Color(0xFFE0E0E0);
        textCol = const Color(0xFF616161);
        icon = Icons.history_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendancePresent')).replaceAll("{actually}", Statics.getLabel('AttendanceNoResponse'));
      }
    } else if (expected == 0) {
      // Promised Absent
      if (actual == AttendanceStatus.present) {
        bg = const Color(0xFFE3F2FD);
        border = const Color(0xFF90CAF9);
        textCol = const Color(0xFF0D47A1);
        icon = Icons.sentiment_satisfied_alt_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceAbsent')).replaceAll("{actually}", Statics.getLabel('Present'));
      } else if (actual == AttendanceStatus.absent) {
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFFFCDD2);
        textCol = const Color(0xFFB71C1C);
        icon = Icons.warning_amber_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceAbsent')).replaceAll("{actually}", Statics.getLabel('Absent'));
      } else if (actual == AttendanceStatus.half) {
        bg = const Color(0xFFFFF8E1);
        border = const Color(0xFFFFE082);
        textCol = const Color(0xFFB76E00);
        icon = Icons.info_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceAbsent')).replaceAll("{actually}", Statics.getLabel('AttendanceHalf'));
      } else if (actual == AttendanceStatus.notSure) {
        bg = AttendanceStatus.notSure.bgColor;
        border = AttendanceStatus.notSure.borderColor;
        textCol = AttendanceStatus.notSure.fgColor;
        icon = AttendanceStatus.notSure.icon;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceAbsent')).replaceAll("{actually}", Statics.getLabel('AttendanceNotSure'));
      } else {
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFFFCDD2);
        textCol = const Color(0xFFC62828);
        icon = Icons.cancel_outlined;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceAbsent')).replaceAll("{actually}", Statics.getLabel('AttendanceNoResponse'));
      }
    } else if (expected == 2) {
      // Promised Half
      if (actual == AttendanceStatus.present) {
        bg = const Color(0xFFE8F5E9);
        border = const Color(0xFFA5D6A7);
        textCol = const Color(0xFF1B5E20);
        icon = Icons.arrow_upward_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceHalf')).replaceAll("{actually}", Statics.getLabel('Present'));
      } else if (actual == AttendanceStatus.absent) {
        bg = const Color(0xFFFFF8E1);
        border = const Color(0xFFFFE082);
        textCol = const Color(0xFFB76E00);
        icon = Icons.check_circle_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceHalf')).replaceAll("{actually}", Statics.getLabel('Absent'));
      } else if (actual == AttendanceStatus.half) {
        bg = const Color(0xFFFFF8E1);
        border = const Color(0xFFFFE082);
        textCol = const Color(0xFFB76E00);
        icon = Icons.check_circle_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceHalf')).replaceAll("{actually}", Statics.getLabel('AttendanceHalf'));
      } else if (actual == AttendanceStatus.notSure) {
        bg = AttendanceStatus.notSure.bgColor;
        border = AttendanceStatus.notSure.borderColor;
        textCol = AttendanceStatus.notSure.fgColor;
        icon = AttendanceStatus.notSure.icon;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceHalf')).replaceAll("{actually}", Statics.getLabel('AttendanceNotSure'));
      } else {
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFFFCDD2);
        textCol = const Color(0xFFB71C1C);
        icon = Icons.warning_amber_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceHalf')).replaceAll("{actually}", Statics.getLabel('AttendanceNoResponse'));
      }
    } else if (expected == 4) {
      // Promised Not Sure
      if (actual == AttendanceStatus.present) {
        bg = const Color(0xFFE8F5E9);
        border = const Color(0xFFA5D6A7);
        textCol = const Color(0xFF1B5E20);
        icon = Icons.check_circle_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNotSure')).replaceAll("{actually}", Statics.getLabel('AttendancePresent'));
      } else if (actual == AttendanceStatus.half) {
        bg = const Color(0xFFFFF8E1);
        border = const Color(0xFFFFE082);
        textCol = const Color(0xFFB76E00);
        icon = Icons.info_outline_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNotSure')).replaceAll("{actually}", Statics.getLabel('AttendanceHalf'));
      } else if (actual == AttendanceStatus.absent) {
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFFFCDD2);
        textCol = const Color(0xFFB71C1C);
        icon = Icons.warning_amber_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNotSure')).replaceAll("{actually}", Statics.getLabel('AttendanceAbsent'));
      } else if (actual == AttendanceStatus.notSure) {
        bg = AttendanceStatus.notSure.bgColor;
        border = AttendanceStatus.notSure.borderColor;
        textCol = AttendanceStatus.notSure.fgColor;
        icon = AttendanceStatus.notSure.icon;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNotSure')).replaceAll("{actually}", Statics.getLabel('AttendanceNotSure'));
      } else {
        bg = const Color(0xFFF5F5F5);
        border = const Color(0xFFE0E0E0);
        textCol = const Color(0xFF616161);
        icon = Icons.history_rounded;
        text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNotSure')).replaceAll("{actually}", Statics.getLabel('AttendanceNoResponse'));
      }
    } else {
      // null / uncommitted
      bg = const Color(0xFFF5F5F5);
      border = const Color(0xFFE0E0E0);
      textCol = const Color(0xFF757575);
      icon = Icons.help_outline_rounded;
      text = text.replaceAll("{expected}", Statics.getLabel('AttendanceNoResponse')).replaceAll("{actually}", actual.label);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textCol),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: textCol,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.person_search_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              Statics.getLabel('NoDataFound'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Take-attendance (edit) mode ----------------

  Widget _buildTakeAttendanceBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        // Mode Banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3E5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCE93D8)),
          ),
          child: Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: Color(0xFF7B1FA2), size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Statics.getLabel("startLiveAttd"),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4A148C)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Statics.getLabel("startLiveAttdDesc"),
                      style: TextStyle(fontSize: 11.5, color: Colors.purple.shade900.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Search Bar in Edit Mode
        _buildSearchBar(hintText: Statics.getLabel('gruhSearchByNameOrNumber')),
        const SizedBox(height: 8),

        // Edit rows
        if (_filteredEditList.isEmpty) _buildEmptyState() else ..._filteredEditList.where((e) => e.isnew == 0).map((person) => _buildEditRow(person)),
      ],
    );
  }

  Widget _buildEditRow(AttendanceSwayamsevak person) {
    final id = person.swayamsevakID;
    final current = id != null ? _editedStatus[id] : null;
    final isSaving = id != null && _savingId == id;
    final showReason = current == AttendanceStatus.absent;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        Text(
                          person.fullName ?? "--",
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (person.isnew == 1) _buildNewBadge(),
                      ],
                    ),
                    if (person.dname != null && person.dname!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        person.dname!,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                    // Show expected RSVP commitment tag in edit mode
                    if (_isUpasthit == 1) ...[
                      const SizedBox(height: 4),
                      _buildEditCommitmentBadge(person),
                    ],
                  ],
                ),
              ),
              if (isSaving) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF9C2AA0)),
                ),
              ],
            ],
          ),
          if (!isSaving) ...[
            const SizedBox(height: 8),
            _buildStatusToggle(person, current),
          ],
          if (showReason) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _reasonControllers[id],
              enabled: !isSaving,
              minLines: 1,
              maxLines: 3,
              style: const TextStyle(fontSize: 12.5),
              onSubmitted: (_) => _onReasonConfirmed(person),
              decoration: InputDecoration(
                isDense: true,
                labelText: Statics.getLabel('ReasonLabel'),
                hintText: Statics.getLabel('ReasonHintLabel'),
                labelStyle: const TextStyle(fontSize: 12.5),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF9C2AA0), size: 22),
                  onPressed: isSaving ? null : () => _onReasonConfirmed(person),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Compact expected RSVP commitment tag for edit mode rows.
  Widget _buildEditCommitmentBadge(AttendanceSwayamsevak person) {
    if (person.isnew == 1) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EEF5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFA5B6D6), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_add_alt_1_rounded, size: 11, color: Color(0xFF1E4B8E)),
            const SizedBox(width: 4),
            Text(
              '${Statics.getLabel("NewLabel")}: ${Statics.getLabel("isNewAttendeeShortNote")}',
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF1E4B8E)),
            ),
          ],
        ),
      );
    }
    final expected = person.expectedIsPresent;
    String text = '${Statics.getLabel("Apekshit")}: ${person.expectedLabel}';
    Color col;
    Color bg;

    if (expected == 1) {
      col = const Color(0xFF1E8E3E);
      bg = const Color(0xFFE8F5E9);
    } else if (expected == 2) {
      col = const Color(0xFFB76E00);
      bg = const Color(0xFFFFF8E1);
    } else if (expected == 0) {
      col = const Color(0xFFC62828);
      bg = const Color(0xFFFFEBEE);
    } else if (expected == 4) {
      col = AttendanceStatus.notSure.fgColor;
      bg = AttendanceStatus.notSure.bgColor;
    } else {
      col = const Color(0xFF757575);
      bg = const Color(0xFFF5F5F5);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: col.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history_rounded, size: 10, color: col),
          const SizedBox(width: 3),
          Text(
            Statics.getLabel(text, returnKey: true),
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: col),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggle(AttendanceSwayamsevak person, AttendanceStatus? current) {
    final options = [
      AttendanceStatus.present,
      AttendanceStatus.half,
      AttendanceStatus.absent,
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: options.map((opt) {
        final isSelected = current == opt;
        return GestureDetector(
          onTap: isSelected ? null : () => _onToggleTapped(person, opt),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? opt.fgColor : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: opt.fgColor, width: 1.2),
            ),
            child: Text(
              opt.shortLabel,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : opt.fgColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Informational note for the "New" attendee label
  Widget _buildIsNewNote() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD0DCEB), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: AttendanceStatus.isnew.fgColor),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.blueGrey.shade900,
                  height: 1.35,
                ),
                children: [
                  TextSpan(
                    text: '${Statics.getLabel("NewLabel")}: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AttendanceStatus.isnew.fgColor,
                    ),
                  ),
                  TextSpan(
                    text: Statics.getLabel('isNewAttendeeNote'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Compact badge indicating an attendee with isnew == 1
  Widget _buildNewBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: AttendanceStatus.isnew.bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AttendanceStatus.isnew.borderColor, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AttendanceStatus.isnew.icon, size: 10, color: AttendanceStatus.isnew.fgColor),
          const SizedBox(width: 3),
          Text(
            Statics.getLabel('NewLabel'),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AttendanceStatus.isnew.fgColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
