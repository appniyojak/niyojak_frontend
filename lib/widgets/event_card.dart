import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/event_master_list_resp_model.dart';
import '../models/response_model/new_search_swayamsevak_model.dart';
import '../screens/edit_event.dart';
import '../screens/event_attendance_analysis_screen.dart';
import '../screens/event_attendance_screen.dart';
import '../screens/event_members.dart';
import '../screens/event_vrutta.dart';

/// RSVP answer for "तुम्ही येणार का?" — maps to eventItem.pStatus.
/// Adjust the int mapping in [_EventCardState._rsvpStatusFromCode] if your API uses different codes.
enum RsvpStatus { yes, no, half, notSure }

extension RsvpStatusVars on RsvpStatus {
  String get name {
    switch (this) {
      case RsvpStatus.yes:
        return Statics.getLabel('ConfirmationYes', returnKey: true);
      case RsvpStatus.no:
        return Statics.getLabel('ConfirmationNo', returnKey: true);
      case RsvpStatus.half:
        return Statics.getLabel('ConfirmationHalf', returnKey: true);
      case RsvpStatus.notSure:
        return Statics.getLabel('ConfirmationNotSure', returnKey: true);
    }
  }

  int get pkValues {
    switch (this) {
      case RsvpStatus.yes:
        return 1;
      case RsvpStatus.no:
        return 0;
      case RsvpStatus.half:
        return 2;
      case RsvpStatus.notSure:
        return 3;
    }
  }
}

class EventCard extends StatefulWidget {
  final EventMaster eventItem;
  final int? isanya;
  final void Function() search;
  final int? tabIndex;

  EventCard(this.eventItem, this.search, this.isanya, this.tabIndex);

  @override
  State<EventCard> createState() => _EventCardState();
}

// NOTE on the fix: EventCard used to be a StatelessWidget storing RSVP/menu
// state as plain instance fields. Every rebuild of the parent list (e.g. the
// keyboard opening for the reason TextField, or the PopupMenuButton
// triggering a rebuild) creates a brand-new EventCard(...) instance in your
// itemBuilder, which wiped those fields back to their defaults. Converting
// to StatefulWidget means Flutter keeps ONE _EventCardState object alive
// across those rebuilds, so _selectedRsvp / _reasonController / _swController
// now actually persist. Everything else stays as plain methods on this
// State class — no extra widget classes.
class _EventCardState extends State<EventCard> {
  TextEditingController _swController = TextEditingController();
  String? _swValue;

  RsvpStatus? _selectedRsvp;
  TextEditingController _reasonController = TextEditingController();
  bool _isUpdatingRsvp = false;

  // Whether the "कारण" (reason) TextField is currently expanded for editing
  // when "नाही" is selected.
  bool _isEditingReason = false;

  var _todaysDate = DateTime.parse(DateFormat('yyyy-MM-dd').format(DateTime.now()));

  var _eventnameCtrl = TextEditingController();
  DateTime? _fromDate, _toDate;
  var _fromDateCntrl = TextEditingController();
  var _toDateCntrl = TextEditingController();

  TimeOfDay? _fromTime;
  var _fromTimeCntrl = TextEditingController();

  TimeOfDay? _toTime;
  var _toTimeCntrl = TextEditingController();

  @override
  void didUpdateWidget(covariant EventCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldItem = oldWidget.eventItem;
    final newItem = widget.eventItem;
    final bool statusChanged = oldItem.eventID != newItem.eventID ||
        oldItem.enableattendence != newItem.enableattendence ||
        oldItem.pStatus != newItem.pStatus ||
        oldItem.aStatus != newItem.aStatus ||
        oldItem.reason != newItem.reason ||
        oldItem.areason != newItem.areason;
    if (statusChanged) {
      _selectedRsvp = null;
      _reasonController.clear();
      _isEditingReason = false;
    }
  }

  @override
  void dispose() {
    _swController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<List<SwayamsevakNewData>> populateSwayamSevak(String pattern) async {
    bool isConnected = await Statics.isInternetConnected();

    if (pattern.length < 4) return [];
    if (isConnected) {
      var inputData = {
        'AppUserID': Statics.userDetails["userID"],
        'GeounitId': 0,
        "SearchText": pattern.isEmpty ? "" : pattern,
        "From": "karyakram",
      };

      var swList = await Statics.searchSwayamsevakNewData(inputData);

      return swList ?? [];
    } else {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      return [];
    }
  }

  Future<bool> updateSwayamsevakEventStatus() async {
    bool isConnected = await Statics.isInternetConnected();

    if (isConnected) {
      var inputData = {
        "EventID": widget.eventItem.eventID,
        "AppUserID": Statics.userDetails["userID"],
        "Status": _selectedRsvp?.pkValues,
        "SwayamsevakID": Statics.userDetails["userID"],
        "Remark": _selectedRsvp == RsvpStatus.no ? _reasonController.text.trim() : ""
      };

      var swList = await Statics.changeEventStatusForSwayamsevakData(inputData);

      return swList;
    } else {
      Statics.showToast(Statics.getLabel('internetNotConnected'));
      return false;
    }
  }

  // ---- RSVP submit flow (wired to updateSwayamsevakEventStatus) ----

  /// Calls the change-status API with whatever is currently in
  /// _selectedRsvp / _reasonController, shows a loading state while the
  /// request is in flight, toasts the result, and refreshes the parent
  /// list (widget._search()) on success — same pattern _changeEventOwner
  /// already uses.
  Future<bool> _submitRsvp() async {
    if (_isUpdatingRsvp) return false;

    setState(() => _isUpdatingRsvp = true);
    bool success = false;
    try {
      success = await updateSwayamsevakEventStatus();
    } finally {
      if (mounted) setState(() => _isUpdatingRsvp = false);
    }

    if (success) {
      Statics.showToast(Statics.getLabel('RsvpUpdateSuccess') ?? 'तुमचा प्रतिसाद नोंदवला गेला');
      if (mounted) setState(() => _isEditingReason = false);
      widget.search();
    } else {
      Statics.showToast(Statics.getLabel('RsvpUpdateFailed') ?? 'प्रतिसाद नोंदवताना अडचण आली, पुन्हा प्रयत्न करा');
    }
    return success;
  }

  /////////////////////////////////////////////
  _pickFromDate() async {
    DateTime? date = await showDatePicker(
        context: context,
        initialDate: _fromDate == null ? DateTime.now() : _fromDate!,
        firstDate: DateTime((_fromDate == null ? DateTime.now().year : _fromDate!.year) - 80),
        lastDate: DateTime((_fromDate == null ? DateTime.now().year : _fromDate!.year) + 80));

    var _todaysDate = DateTime.parse(DateFormat('yyyy-MM-dd').format(DateTime.now()));
    if (date != null && _todaysDate.isAfter(date)) {
      Statics.showToast(Statics.getLabel('CanNotCreateEventInPast'));
      return;
    }

    if (date != null) {
      setState(() {
        _fromDate = date;
        _fromDateCntrl.text = DateFormat('dd-MMM-yyyy').format(date);
        if (_toDate == null) {
          _toDate = date;
          _toDateCntrl.text = DateFormat('dd-MMM-yyyy').format(date);
        }
      });
    }
  }

  _pickToDate() async {
    DateTime? date = await showDatePicker(
        context: context,
        initialDate: _toDate == null ? DateTime.now() : _toDate!,
        firstDate: DateTime((_toDate == null ? DateTime.now().year : _toDate!.year) - 80),
        lastDate: DateTime((_toDate == null ? DateTime.now().year : _toDate!.year) + 80));

    var _todaysDate = DateTime.parse(DateFormat('yyyy-MM-dd').format(DateTime.now()));
    if (date != null && _todaysDate.isAfter(date)) {
      Statics.showToast(Statics.getLabel('CanNotCreateEventInPast'));
      return;
    }
    if (date != null && _fromDate!.isAfter(date)) {
      Statics.showToast(Statics.getLabel('CanNotCreateEventInPast'));
      return;
    }

    if (date != null) {
      setState(() {
        _toDate = date;
        _toDateCntrl.text = DateFormat('dd-MMM-yyyy').format(date);
      });
    }
  }

  _pickFrmTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _fromTime == null ? TimeOfDay.now() : _fromTime!,
    );

    if (time != null) {
      setState(() {
        _fromTime = time;
        _fromTimeCntrl.text =
            DateFormat("hh:mm").format(new DateFormat("yyyy-MM-dd hh:mm").parse("2021-02-01 " + time.hour.toString() + ":" + time.minute.toString())) + (time.period == DayPeriod.am ? " AM" : " PM");
      });
    }
  }

  _pickToTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _toTime == null ? TimeOfDay.now() : _toTime!,
    );

    if (time != null) {
      setState(() {
        _toTime = time;
        _toTimeCntrl.text =
            DateFormat("hh:mm").format(new DateFormat("yyyy-MM-dd hh:mm").parse("2021-02-01 " + time.hour.toString() + ":" + time.minute.toString())) + (time.period == DayPeriod.am ? " AM" : " PM");
      });
    }
  }

  showDuplicateDialog() async {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Column(
              spacing: 12,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Statics.getLabel("DuplicateEvent"),
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.black),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: TextFormField(
                          controller: _fromDateCntrl,
                          decoration: InputDecoration(labelText: Statics.getLabel('FromEventDate')),
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value!.isEmpty) return (Statics.getLabel('FromEventDateValidationMessage'));
                            return null;
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      color: Colors.purple,
                      icon: FaIcon(FontAwesomeIcons.solidCalendarAlt),
                      onPressed: _pickFromDate,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: TextFormField(
                          controller: _fromTimeCntrl,
                          decoration: InputDecoration(labelText: Statics.getLabel('FromTime')),
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value!.isEmpty) return (Statics.getLabel('FromTimeValidationMessage'));
                            return null;
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      color: Colors.purple,
                      icon: FaIcon(FontAwesomeIcons.clock),
                      onPressed: _pickFrmTime,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: TextFormField(
                          controller: _toDateCntrl,
                          decoration: InputDecoration(labelText: Statics.getLabel('ToEventDate')),
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value!.isEmpty) return (Statics.getLabel('ToEventDateValidationMessage'));
                            return null;
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      color: Colors.purple,
                      icon: FaIcon(FontAwesomeIcons.solidCalendarAlt),
                      onPressed: _pickToDate,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: TextFormField(
                          controller: _toTimeCntrl,
                          decoration: InputDecoration(labelText: Statics.getLabel('ToTime')),
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value!.isEmpty) return (Statics.getLabel('ToTimeValidationMessage'));
                            return null;
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      color: Colors.purple,
                      icon: FaIcon(FontAwesomeIcons.clock),
                      onPressed: _pickToTime,
                    ),
                  ],
                ),
                SizedBox(height: 10),
                MaterialButton(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  color: Theme.of(context).primaryColor,
                  textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                  onPressed: () => _submitDuplicate(ctx),
                  child: Text(
                    Statics.getLabel('Submit'),
                    style: TextStyle(fontSize: 25),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).then(
      (value) => value == true ? widget.search() : null,
    );
  }

  deleteEventFun() async {
    final _res = await _showDeleteConfirmDialog();

    final inputJson = {"EventID": widget.eventItem.eventID, "ModifiedBy": Statics.userDetails["userID"]};

    if (_res == true) {
      final _stat = await Statics.deleteEventData(jsonEncode(inputJson));
      if (_stat)
        Statics.showToast(Statics.getLabel('EventDeletedSuccessfully'));
      else
        Statics.showToast(Statics.getLabel('CouldnotDeleteEvent'));
      widget.search.call();
    }
  }

  /// Generic confirm-delete dialog — returns `true` if user confirms.
  Future<bool?> _showDeleteConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          Statics.getLabel('AskConfirmation'),
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade700, fontSize: 18),
        ),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(Statics.getLabel("AreyouSureYouWantToDeleteEvent"), style: TextStyle(fontSize: 16, color: Colors.red.shade800)),
        ),
        actions: [
          TextButton(
            child: Text(Statics.getLabel('ConfirmationNo')),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Statics.getLabel('ConfirmationYes'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  _submitDuplicate(BuildContext ctx) async {
    if (_fromDate!.isAfter(_toDate!)) {
      Statics.showErrorDialog(context, Statics.getLabel('ToDateCanNotBeBeforeFromDate'));
      return;
    }
    var inputData = json.encode({
      "EventID": widget.eventItem.eventID,
      "FromDateStr": (_fromDate != null ? DateFormat('dd-MM-yyyy').format(_fromDate!) : null),
      "ToDateStr": (_toDate != null ? DateFormat('dd-MM-yyyy').format(_toDate!) : null),
      "FromTimeStr": (_fromTime != null
          ? DateFormat("hh:mm").format(new DateFormat("yyyy-MM-dd hh:mm").parse("2021-02-01 " + _fromTime!.hour.toString() + ":" + _fromTime!.minute.toString())) +
              (_fromTime!.period == DayPeriod.am ? " AM" : " PM")
          : null),
      "ToTimeStr": (_toTime != null
          ? DateFormat("hh:mm").format(new DateFormat("yyyy-MM-dd hh:mm").parse("2021-02-01 " + _toTime!.hour.toString() + ":" + _toTime!.minute.toString())) +
              (_toTime!.period == DayPeriod.am ? " AM" : " PM")
          : null),
      "ModifiedBy": Statics.userDetails["userID"]
    });

    var data = await Statics.saveDuplicateEventDetails(inputData);

    if (data == null) {
      Statics.showToast(Statics.getLabel('unableToSaveData'));
      return;
    } else if (data == false) {
      Statics.showToast(Statics.getLabel('dataAlreadyExists'));
      return;
    }
    setState(() {});

    Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    Navigator.pop(ctx, true);
  }

  /////////////////////////////////////////////

  /// Handles a tap on होय / नाही / अर्ध.
  /// - होय / अर्ध submit immediately (no reason needed) and collapse back
  ///   to the confirmed summary line on success.
  /// - नाही reveals the reason field; actual submit happens from the
  ///   field's confirm button via _onReasonConfirmed.
  Future<void> _onRsvpOptionTapped(RsvpStatus status) async {
    if (_isUpdatingRsvp) return;

    final previous = _selectedRsvp;
    setState(() {
      _selectedRsvp = status;
      _isEditingReason = status == RsvpStatus.no;
    });

    if (status == RsvpStatus.no) {
      // Wait for the reason field's confirm action.
      return;
    }

    final ok = await _submitRsvp();
    if (!ok && mounted) {
      setState(() => _selectedRsvp = previous);
    }
  }

  Future<void> _onReasonConfirmed() async {
    if (_reasonController.text.trim().isEmpty) {
      Statics.showToast(Statics.getLabel('ReasonValidationMessage') ?? 'कृपया कारण नमूद करा');
      return;
    }
    await _submitRsvp();
  }

  void _changeEventOwner(var context, var eventID) async {
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Select'),
            content: Row(
              children: [
                Container(
                  width: Statics.getDeviceSize(context).width * 0.5,
                  child: TypeAheadField(
                    controller: _swController,
                    builder: (context, controller, focusNode) {
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          isDense: true,
                          border: UnderlineInputBorder(),
                          labelText: Statics.getLabel('searchSwayamsevakLabel'),
                        ),
                      );
                    },
                    // textFieldConfiguration: TextFieldConfiguration(
                    //     controller: this.,
                    //     decoration: InputDecoration(
                    //         labelText:
                    //             Statics.getLabel('searchSwayamsevakLabel'))),
                    suggestionsCallback: (pattern) {
                      this._swValue = "";
                      return populateSwayamSevak(pattern);
                    },
                    itemBuilder: (context, suggestion) {
                      return ListTile(
                        title: Text(suggestion.fullName ?? "--"),
                        subtitle: Wrap(
                          children: [
                            Text(
                              (suggestion.daayitvaGeoUnitName ?? "--") + "-",
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              (suggestion.levelName ?? "--") + "-",
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              suggestion.daayitvaName ?? "--",
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                    // transitionBuilder: (context, suggestionsBox, controller) {
                    //   return suggestionsBox;
                    // },
                    onSelected: (suggestion) {
                      this._swController.text = suggestion.fullName ?? "--";
                      _swValue = suggestion.swayamSevakID.toString();
                    },
                  ),
                ),
                IconButton(
                    color: Colors.purple,
                    onPressed: () {
                      this._swController.text = "";
                      _swValue = "";
                    },
                    icon: Icon(Icons.cancel)),
              ],
            ),
            actions: <Widget>[
              MaterialButton(
                child: Text('Submit'),
                onPressed: () async {
                  if (_swValue == null || _swValue == "") {
                    return Statics.showToast(Statics.getLabel('MemberValidationMessage'));
                  }
                  var inputData = json.encode({"EventID": eventID, "NewOwnerSwayamsevakID": _swValue, "ModifiedBy": Statics.userDetails["userID"]});
                  var data = await Statics.changeEventOwnerForApp(inputData);
                  if (data == "Event Owner Changed Successfully ") {
                    Statics.showToast(Statics.getLabel('EventOwnerChangedSuccessfully'));
                  } else
                    Statics.showToast(Statics.getLabel('CouldnotChangeOwner'));

                  _swValue = null;
                  _swController.text = "";
                  widget.search();
                  Navigator.of(ctx).pop();
                },
              ),
              MaterialButton(
                child: Text('Cancel'),
                onPressed: () {
                  _swValue = null;
                  _swController.text = "";
                  Navigator.of(ctx).pop();
                },
              )
            ],
          ),
        );
      }
    } on Exception catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    } catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    }
  }

  static RsvpStatus? _rsvpStatusFromCode(int? pStatus) {
    switch (pStatus) {
      case 1:
        return RsvpStatus.yes;
      case 0:
        return RsvpStatus.no;
      case 2:
        return RsvpStatus.half;
      case 3:
        return RsvpStatus.notSure;
      default:
        return null;
    }
  }

  bool get _isEventCompleted {
    if (widget.tabIndex == 2 || widget.eventItem.isfuture == 0) return true;
    final dateStr = widget.eventItem.toDateStr ?? widget.eventItem.fromDateStr;
    if (dateStr != null) {
      try {
        final toDate = DateTime.parse(dateStr);
        final now = DateTime.now();
        final endOfDay = DateTime(toDate.year, toDate.month, toDate.day, 23, 59, 59);
        if (now.isAfter(endOfDay)) return true;
      } catch (_) {}
    }
    return false;
  }

  bool get _viewonly => widget.eventItem.viewonly == 1;

  @override
  Widget build(BuildContext context) {
    final eventItem = widget.eventItem;
    final bool isOwner = eventItem.isowner == 1; //eventItem.ownerSwayamsevakID.toString() == Statics.userDetails["userID"];
    final bool isOwnerAlsoPresent = eventItem.isowneralsopresent == 1;
    final bool isSharing = eventItem.issharing == 1; //eventItem.isSharing == 1;
    final bool isapekshit = eventItem.isapekshit == 1; //eventItem.isanya == 1;
    final bool isnew = eventItem.isnew == 1; //eventItem.isanya == 1;
    final bool isanya = eventItem.isanya == 1;
    final bool hasTopBadge = (!isOwner && !isanya) || isSharing;
    final savedStatus = _selectedRsvp ?? _rsvpStatusFromCode(eventItem.enableattendence == 1 ? eventItem.aStatus : eventItem.pStatus);
    final typeColors = _eventTypePillColors(eventItem.eventTypeID, eventItem.eventTypeCode);
    final bool hasCoords = Statics.parseCoordinates(eventItem.lat, eventItem.lng) != null;

    final bool isEligibleToRespond = isOwner ? isOwnerAlsoPresent : !isanya;
    final bool isActiveTab = widget.tabIndex == 0 || widget.tabIndex == 1;
    final bool showResponseSection = isEligibleToRespond && ((isActiveTab && !_isEventCompleted) || savedStatus != null);

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, hasTopBadge ? 18 : 14, 16, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFECEAEF), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: event type badge + 3-dots menu
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: typeColors.bg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          eventItem.eventTypeCode ?? "--",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: typeColors.text,
                          ),
                        ),
                      ),
                    ),
                    _buildPopupMenu(context),
                  ],
                ),
                const SizedBox(height: 10),

                // Event name
                Text(
                  eventItem.eventName ?? "--",
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),

                // Date, Time, Location card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F6F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      _buildInfoRow(Icons.event_available_outlined, eventItem.formattedDateRange),
                      if (eventItem.formattedTimeRange.isNotEmpty) _buildInfoRow(Icons.schedule_outlined, eventItem.formattedTimeRange),
                      _buildInfoRow(
                        Icons.location_on_rounded,
                        eventItem.venue?.isEmpty == true ? "--" : eventItem.venue ?? "--",
                        onTap: hasCoords ? () => Statics.openGoogleMapsDirections(lat: eventItem.lat, lng: eventItem.lng) : null,
                      ),
                    ],
                  ),
                ),

                // RSVP / Attendance + Owner Stats
                if (isOwnerAlsoPresent) _buildResponseSection(isAttend: eventItem.enableattendence == 1),
                if (isOwner || isSharing) _buildStatsRow(),
              ],
            ),
          ),

          // .badge-mine — shown when the current user is invited or co-sharing
          if (hasTopBadge)
            Positioned(
              top: -8,
              left: 16,
              child: Row(
                spacing: 6,
                children: [
                  // if (isOwner) _buildMineBadge("Apekshit"),
                  if (isSharing) _buildMineBadge("Sharing"),
                  if (isapekshit) _buildMineBadge("Apekshit"),
                  if (isnew) _buildMineBadge("NewLabel"),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ---- UI pieces as plain Widget-returning methods (no widget classes) ----

  static const ({Color bg, Color text}) _bluePill = (bg: Color(0xFFEAF2FE), text: Color(0xFF235BB4));
  static const ({Color bg, Color text}) _orangePill = (bg: Color(0xFFFFF3E6), text: Color(0xFFC2590A));
  static const ({Color bg, Color text}) _tealPill = (bg: Color(0xFFE6F7F5), text: Color(0xFF0F766E));
  static const ({Color bg, Color text}) _purplePill = (bg: Color(0xFFF5ECFE), text: Color(0xFF7E22CE));
  static const ({Color bg, Color text}) _greenPill = (bg: Color(0xFFECFDF3), text: Color(0xFF15803D));
  static const ({Color bg, Color text}) _rosePill = (bg: Color(0xFFFDF2F8), text: Color(0xFFBE185D));
  static const ({Color bg, Color text}) _indigoPill = (bg: Color(0xFFEEF2FF), text: Color(0xFF4338CA));
  static const ({Color bg, Color text}) _amberPill = (bg: Color(0xFFFEF9E7), text: Color(0xFFB45309));
  static const ({Color bg, Color text}) _cyanPill = (bg: Color(0xFFECFEFF), text: Color(0xFF0E7490));

  static const List<({Color bg, Color text})> _fallbackEventTypeColors = [
    _purplePill,
    _tealPill,
    _greenPill,
    _rosePill,
    _indigoPill,
    _amberPill,
    _cyanPill,
    _orangePill,
    _bluePill,
  ];

  static final List<(List<String> keywords, ({Color bg, Color text}) colors)> _eventTypeKeywordColors = [
    (['बैठक', 'baithak'], _bluePill),
    (['वर्ग', 'varga', 'प्रशिक्षण', 'prashikshan', 'अभ्यास', 'abhyas'], _amberPill),
    (['उत्सव', 'utsav'], _orangePill),
    (['सहल', 'sampark'], _greenPill),
    (['स्पर्धा', 'spardha', 'क्रीडा', 'krida', 'अन्य', 'anya'], _cyanPill),
    // (['शिबिर', 'शिविर', 'shibir'], _tealPill),
    // (['कार्यक्रम', 'karyakram', 'समारंभ', 'samarambh'], _indigoPill),
    // (['संमेलन', 'सम्मेलन', 'sammelan', 'सत्संग', 'satsang'], _rosePill),
    // (['अभियान', 'abhiyaan', 'abhiyan', 'संपर्क', 'sampark'], _greenPill),
    // (['जयंती', 'jayanti', 'पुण्यतिथी', 'दिन', 'divas'], _amberPill),
  ];

  ({Color bg, Color text}) _eventTypePillColors(int? eventTypeID, String? eventTypeCode) {
    final normalized = (eventTypeCode ?? '').trim().toLowerCase();
    for (final entry in _eventTypeKeywordColors) {
      if (entry.$1.any(normalized.contains)) {
        return entry.$2;
      }
    }
    if (eventTypeID != null) {
      return _fallbackEventTypeColors[eventTypeID.abs() % _fallbackEventTypeColors.length];
    }
    if (normalized.isNotEmpty) {
      return _fallbackEventTypeColors[normalized.hashCode.abs() % _fallbackEventTypeColors.length];
    }
    return _bluePill;
  }

  Widget _buildPopupMenu(BuildContext context) {
    final eventItem = widget.eventItem;

    final _isOwner = eventItem.ownerSwayamsevakID.toString() == Statics.userDetails["userID"];
    final _isSharing = eventItem.isSharing == 1;

    return PopupMenuButton(
      padding: EdgeInsets.zero,
      onSelected: (value) {
        if (value == "EditMenu" || value == "ViewMenu") {
          debugPrint("Printing the _isSharing >>>>>>>>>> $_isSharing");
          Navigator.of(context).pushNamed(EditEvent.routeName, arguments: Statics.ScreenArgumentsNew(eventItem.eventID!, value, val: _isSharing)).then((result) {
            if (result == true) {
              widget.search();
            }
          });
        } else if (value == "AddApekshitList" || value == "ViewApekshitList" || value == "AddSharingList" || value == "ViewSharingList") {
          Navigator.of(context).pushNamed(EventMembers.routeName, arguments: Statics.ScreenArguments(eventItem.eventID!, value)).then((_) {
            widget.search();
          });
        } else if (value == "ChangeOwner") {
          _changeEventOwner(context, eventItem.eventID);
        } else if (value == "EditVrutta" || value == "ViewVrutta") {
          print("value  == $value");
          Navigator.of(context).pushNamed(
            EventVrutta.routeName,
            arguments: Statics.ScreenArgumentsNew(
              eventItem.eventID!,
              value,
              val: {'lat': eventItem.lat, 'lng': eventItem.lng},
            ),
          );
        } else if (value == "attendance") {
          print("value  == $value");
          Navigator.of(context).pushNamed(EventAttendanceStatusScreen.routeName, arguments: eventItem.eventID).then((value) => widget.search());
        } else if (value == "attendanceAnalysis") {
          Navigator.of(context).pushNamed(
            EventAttendanceAnalysisScreen.routeName,
            arguments: {
              'eventID': eventItem.eventID,
              'geoUnitID': eventItem.geoUnitID,
              'geoUnitName': eventItem.geoUnitName,
              'eventName': eventItem.eventName,
            },
          );
        } else if (value == "DuplicateEvent") {
          print("value  == $value");
          showDuplicateDialog();
          // Navigator.of(context).pushNamed(EditEvent.routeName, arguments: Statics.ScreenArguments(eventItem.eventID!, value)).then((value) => widget._search());
        } else if (value == "DeleteMenu") {
          print("value  == $value");
          deleteEventFun();
          // Navigator.of(context).pushNamed(EditEvent.routeName, arguments: Statics.ScreenArguments(eventItem.eventID!, value)).then((value) => widget._search());
        }
      },
      iconColor: Color(0xFF9CA3AF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      itemBuilder: (BuildContext context) {
        return [
          if ((_isOwner || _isSharing) && eventItem.viewattend == 1) Statics.MenuItem(Statics.getLabel('attendance'), Icons.playlist_add_check_rounded, 'attendance'),
          if (_isOwner || _isSharing) Statics.MenuItem(Statics.getLabel('attendanceAnalysis'), Icons.analytics_outlined, 'attendanceAnalysis'),
          Statics.MenuItem(Statics.getLabel('Vrutta'), FontAwesomeIcons.eye, ((_isOwner || _isSharing) && !_viewonly) ? 'EditVrutta' : 'ViewVrutta'),
          Statics.MenuItem(Statics.getLabel('ApekshitList'), Icons.people, ((_isOwner || _isSharing) && !_isEventCompleted) ? 'AddApekshitList' : 'ViewApekshitList'),
          if ((_isOwner || _isSharing) && !_viewonly) Statics.MenuItem(Statics.getLabel('EditMenu'), FontAwesomeIcons.edit, 'EditMenu'),
          Statics.MenuItem(Statics.getLabel('ViewMenu'), FontAwesomeIcons.eye, 'ViewMenu'),
          Statics.MenuItem(Statics.getLabel('SharingList'), Icons.share, ((_isOwner || _isSharing) && !_viewonly) ? 'AddSharingList' : 'ViewSharingList'),
          if (_isOwner) Statics.MenuItem(Statics.getLabel('DuplicateEvent'), Icons.sticky_note_2, 'DuplicateEvent'),
          if ((_isOwner) && !_viewonly) Statics.MenuItem(Statics.getLabel('ChangeOwner'), Icons.restore, 'ChangeOwner'),
          if (_isOwner) Statics.MenuItem(Statics.getLabel('DeleteMenu'), Icons.delete_forever_rounded, 'DeleteMenu'),
        ].map((Statics.MenuItem menuItem) {
          return PopupMenuItem(
            //value: menuItem.menuVal,
            value: menuItem.menuKey,
            child: ListTile(
              leading: Icon(
                menuItem.iconVal,
                color: Colors.purple,
              ),
              title: Text(menuItem.menuVal),
            ),
          );
        }).toList();
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {VoidCallback? onTap}) {
    final row = Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Icon(icon, size: 17, color: const Color(0xFF831F9E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: onTap != null ? FontWeight.w600 : FontWeight.w500,
              color: onTap != null ? const Color(0xFF831F9E) : const Color(0xFF374151),
              decoration: onTap != null ? TextDecoration.underline : null,
              decorationColor: const Color(0xFF831F9E),
            ),
          ),
        ),
        if (onTap != null) ...[
          const SizedBox(width: 8),
          const Icon(Icons.directions_rounded, size: 19, color: Color(0xFF831F9E)),
        ],
      ],
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: row,
      ),
    );
  }

  Widget _buildStatPill(IconData icon, Color iconColor, String label, Color textColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textColor),
        ),
      ],
    );
  }

  // .stats — expected / present / half / not sure / absent pills, shown when isOwner == true.
  Widget _buildStatsRow() {
    final eventItem = widget.eventItem;
    final eventFuture = widget.tabIndex == 0;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEEFF2), width: 1)),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: [
          _buildStatPill(
            Icons.groups_rounded,
            const Color(0xFF3B82F6),
            '${eventItem.apekshitCnt ?? 0} ${Statics.getLabel("Apekshit")}',
            const Color(0xFF4B5563),
          ),
          _buildStatPill(
            Icons.check_circle_rounded,
            const Color(0xFF16A34A),
            '${eventFuture ? (eventItem.presentCnt ?? 0) : (eventItem.uppresentCnt ?? 0)} ${Statics.getLabel(eventFuture ? "Apekshit2" : "AttendancePresent")}',
            const Color(0xFF16A34A),
          ),
          _buildStatPill(
            Icons.timelapse_rounded,
            const Color(0xFFD97706),
            '${eventFuture ? (eventItem.halfCnt ?? 0) : (eventItem.uphalftimeCnt ?? 0)} ${Statics.getLabel("AttendanceHalf")}',
            const Color(0xFFB45309),
          ),
          _buildStatPill(
            Icons.cancel_rounded,
            const Color(0xFFDC2626),
            '${eventFuture ? (eventItem.absentCnt ?? 0) : (eventItem.upabscentCnt ?? 0)} ${Statics.getLabel(eventFuture ? "Absent2" : "AttendanceAbsent")}',
            const Color(0xFFDC2626),
          ),
          if (eventFuture)
            _buildStatPill(
              Icons.help_rounded,
              const Color(0xFF2563EB),
              '${eventItem.notSureCnt ?? 0} ${Statics.getLabel("AttendanceNotSureShort", returnKey: true)}',
              const Color(0xFF1D4ED8),
            ),
          if (eventFuture)
            _buildStatPill(
              Icons.error_rounded,
              const Color(0xFF6B7280),
              '${eventItem.noResponseCnt ?? 0} ${Statics.getLabel("AttendanceNoResponse", returnKey: true)}',
              const Color(0xFF4B5563),
            ),
          if (!eventFuture)
            _buildStatPill(
              Icons.star_rounded,
              const Color(0xFF2563EB),
              '${eventItem.upisneewCnt ?? 0} ${Statics.getLabel("NewLabel2", returnKey: true)}',
              const Color(0xFF1D4ED8),
            ),
        ],
      ),
    );
  }

  ({Color bg, Color border, Color text}) _rsvpButtonColors(RsvpStatus status, bool isSelected) {
    if (!isSelected) {
      return (
        bg: Colors.white,
        border: const Color(0xFFE5E7EB),
        text: const Color(0xFF374151),
      );
    }
    switch (status) {
      case RsvpStatus.yes:
        return (
          bg: const Color(0xFFECFDF3),
          border: const Color(0xFFA7F3D0),
          text: const Color(0xFF15803D),
        );
      case RsvpStatus.no:
        return (
          bg: const Color(0xFFFEF2F2),
          border: const Color(0xFFFECACA),
          text: const Color(0xFFB91C1C),
        );
      case RsvpStatus.half:
        return (
          bg: const Color(0xFFFFFBEB),
          border: const Color(0xFFFDE68A),
          text: const Color(0xFFB45309),
        );
      case RsvpStatus.notSure:
        return (
          bg: const Color(0xFFEFF6FF),
          border: const Color(0xFFBFDBFE),
          text: const Color(0xFF1D4ED8),
        );
    }
  }

  Widget _buildResponseOptions({required bool includeNotSure}) {
    final options = <(RsvpStatus, String)>[
      (RsvpStatus.yes, 'ConfirmationYes'),
      (RsvpStatus.no, 'ConfirmationNo'),
      (RsvpStatus.half, 'ConfirmationHalf'),
      if (includeNotSure) (RsvpStatus.notSure, 'ConfirmationNotSure'),
    ];

    return Row(
      spacing: 8,
      children: options.map((opt) {
        final isSelected = _selectedRsvp == opt.$1;
        final colors = _rsvpButtonColors(opt.$1, isSelected);
        return Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            onTap: _isUpdatingRsvp ? null : () => _onRsvpOptionTapped(opt.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: colors.border, width: 1),
              ),
              alignment: Alignment.center,
              child: _isUpdatingRsvp && isSelected
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: colors.text),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Statics.getLabel(opt.$2, returnKey: true),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Read-only one-line summary shown for completed events when an answer exists.
  Widget _buildConfirmedSummary() {
    final bool isNo = _selectedRsvp == RsvpStatus.no;
    final bool isHalf = _selectedRsvp == RsvpStatus.half;
    final bool isNotSure = _selectedRsvp == RsvpStatus.notSure;
    final IconData icon = isHalf
        ? Icons.timelapse_rounded
        : isNo
            ? Icons.cancel
            : isNotSure
                ? Icons.help_center_rounded
                : Icons.check_circle;
    final Color color = isHalf
        ? Colors.orange.shade700
        : isNo
            ? Colors.red.shade700
            : isNotSure
                ? const Color(0xFF00796B)
                : Colors.green.shade700;
    final String label = isNo ? '${Statics.getLabel('ReasonLabel')}: ${_reasonController.text}' : '${Statics.getLabel('ResponseLabel')}: ${_selectedRsvp?.name ?? ''}';

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEEFF2), width: 1)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Unified RSVP / Attendance section: shows question + rounded option buttons,
  // with optional reason input when "नाही" is selected.
  Widget _buildResponseSection({required bool isAttend}) {
    final eventItem = widget.eventItem;
    _selectedRsvp ??= _rsvpStatusFromCode(isAttend ? eventItem.aStatus : eventItem.pStatus);
    final savedReason = isAttend ? eventItem.areason : eventItem.reason;
    if (_reasonController.text.isEmpty && savedReason != null) {
      _reasonController.text = savedReason;
    }

    // In completed events: show response if answered (read-only), else hide.
    if (_isEventCompleted) {
      if (_selectedRsvp != null) {
        return _buildConfirmedSummary();
      }
      return const SizedBox.shrink();
    }

    final bool showReasonField = _selectedRsvp == RsvpStatus.no && (_isEditingReason || _reasonController.text.trim().isEmpty);
    final bool showSavedReason = _selectedRsvp == RsvpStatus.no && !showReasonField && _reasonController.text.trim().isNotEmpty;
    final String questionText = isAttend ? Statics.getLabel('AttendQuestion') : Statics.getLabel('RsvpQuestion');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEEFF2), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            questionText,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B5563),
            ),
          ),
          const SizedBox(height: 10),
          _buildResponseOptions(includeNotSure: !isAttend),
          if (showSavedReason) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${Statics.getLabel('ReasonLabel')}: ${_reasonController.text}',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.red.shade700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isEditingReason = true),
                  child: Text(
                    Statics.getLabel('change'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.purple.shade700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (showReasonField) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _reasonController,
              enabled: !_isUpdatingRsvp,
              minLines: 1,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              onSubmitted: (_) => _onReasonConfirmed(),
              decoration: InputDecoration(
                isDense: true,
                labelText: Statics.getLabel('ReasonLabel'),
                labelStyle: const TextStyle(fontSize: 12.5),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                suffixIcon: IconButton(
                  icon: Icon(Icons.check_circle, color: Colors.purple.shade700, size: 20),
                  onPressed: _isUpdatingRsvp ? null : _onReasonConfirmed,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMineBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.purple.shade700,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        Statics.getLabel(label, returnKey: true),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
