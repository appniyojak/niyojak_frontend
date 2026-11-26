import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../providers/bals.dart';
import '../utils/globals.dart';
import '../utils/stable_geounit_class.dart';
import '../widgets/legend.dart';

class EventDetails extends StatefulWidget {
  int? eventId;
  var onSaveDetails;
  var viewType;
  bool? isSharing;

  EventDetails({Key? key, this.eventId, this.onSaveDetails, this.viewType, this.isSharing}) : super(key: key);

  @override
  _EventDetailsState createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  var _isLoading = false;
  bool _isfetingData = false;

  final _controller = createGeoController();
  late final Future<void> _initFuture;
  String? _controllerGeoUnitId;
  int? _apiGeoUnitId;
  bool _isGeoUnitMismatch = false;
  bool _isTargetGeoLocked = false;

  EventMasterBAL? event;

  List<StaticMasterBAL>? _eventType;
  String? _eventTypeValue;

  var _eventnameCtrl = TextEditingController();
  DateTime? _fromDate, _toDate;
  var _fromDateCntrl = TextEditingController();
  var _toDateCntrl = TextEditingController();

  TimeOfDay? _fromTime;
  var _fromTimeCntrl = TextEditingController();

  TimeOfDay? _toTime;
  var _toTimeCntrl = TextEditingController();

  String? _ownerID;

  var _ownerCtrl = TextEditingController();
  var _descriptionCtrl = TextEditingController();
  var _venueCtrl = TextEditingController();
  var _prepDescriptionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initFuture = initData();
    int? eventID = widget.eventId;
    if (eventID != null && eventID > 0) {
      getEventDetails(eventID);
    } else {
      if (!mounted) return;
      setState(() {
        event = new EventMasterBAL(null, 1, null, "", "", "", "", "", "", null, Statics.userDetails["UserID"], Statics.userDetails["FullName"], "", "", "");

        _ownerCtrl.text = Statics.userDetails["FullName"];
        _ownerID = Statics.userDetails["userID"];
      });
    }
  }

  Future<void> initData() async {
    final dm = await MyAppGlobals.getLevelLDB();

    await _controller.initialize(dm);
    _controllerGeoUnitId = _controller.deepestSelectedGeoUnitId;

    populateDropdown();
    if (mounted) setState(() {});
  }

  void populateDropdown() async {
    var data = await Statics.getStaticLDB("EventType");
    if (!mounted) return;
    setState(() {
      _eventType = data;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _eventnameCtrl.dispose();
    _ownerCtrl.dispose();
    _fromDateCntrl.dispose();
    _toDateCntrl.dispose();
    _fromTimeCntrl.dispose();
    _toTimeCntrl.dispose();
    _descriptionCtrl.dispose();
    _venueCtrl.dispose();
    _prepDescriptionCtrl.dispose();
  }

  void getEventDetails(int? theId) async {
    setState(() {
      _isfetingData = true;
    });
    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
    } else {
      var dataList = await Statics.getEventList(eventID: theId, fromDate: null, toDate: null, searchPattern: null);
      if (!mounted) return;
      if (dataList.isEmpty) {
        setState(() {
          _isfetingData = false;
        });
        return;
      }
      var data = EventMasterBAL(
          dataList[0].eventID,
          dataList[0].praantID,
          dataList[0].eventTypeID,
          dataList[0].eventName,
          dataList[0].description,
          dataList[0].fromDateStr,
          dataList[0].toDateStr,
          dataList[0].fromTimeStr,
          dataList[0].toTimeStr,
          dataList[0].geoUnitID,
          dataList[0].ownerSwayamsevakID,
          dataList[0].ownerSwayamsevakName,
          dataList[0].ownerSwayamsevakMobileNumber,
          dataList[0].preparationDetail,
          dataList[0].venue);

      event = data;

      await _initFuture;
      if (!mounted) return;

      _apiGeoUnitId = data.geoUnitID;
      final String? apiGeoIdStr = (data.geoUnitID != null && data.geoUnitID != 0) ? data.geoUnitID.toString() : null;
      final bool isGeoMismatch = (widget.isSharing == true) && widget.viewType != "ViewMenu" && apiGeoIdStr != _controllerGeoUnitId;

      if (data.geoUnitID != null && data.geoUnitID != 0) {
        final _trail = await _controller.getTrailFromGeoUnitId(data.geoUnitID!.toString());

        if (_trail != null) await _controller.setHierarchyFromTrail(trail: _trail, setMahanagar: false);
      }

      if (!mounted) return;
      _isGeoUnitMismatch = isGeoMismatch;
      _isTargetGeoLocked = isGeoMismatch;
      debugPrint("Printing the _isSharing >>>>>>>>>> $_isGeoUnitMismatch $_isTargetGeoLocked");
      debugPrint("Printing the _isSharing >>>>>>>>>> ${widget.isSharing}");
      debugPrint("Printing the _isSharing >>>>>>>>>> ${widget.viewType != "ViewMenu"}");
      debugPrint("Printing the _isSharing >>>>>>>>>> ${apiGeoIdStr != _controllerGeoUnitId}");

      if (event != null) {
        setState(() {
          _eventnameCtrl.text = event!.eventName == null ? "" : event!.eventName!;
          _descriptionCtrl.text = event!.description == null ? "" : event!.description!;

          // if(widget.viewType!="DuplicateEvent"){
          final rawFromDate = event!.fromDate;
          _fromDate = (rawFromDate != null && rawFromDate.isNotEmpty) ? (DateTime.tryParse(rawFromDate) ?? (rawFromDate.contains('-') ? DateFormat('dd-MM-yyyy').tryParse(rawFromDate) : null)) : null;
          _fromDateCntrl.text = _fromDate != null ? DateFormat('dd-MMM-yyyy').format(_fromDate!) : '';

          final rawToDate = event!.toDate;
          _toDate = (rawToDate != null && rawToDate.isNotEmpty) ? (DateTime.tryParse(rawToDate) ?? (rawToDate.contains('-') ? DateFormat('dd-MM-yyyy').tryParse(rawToDate) : null)) : null;
          _toDateCntrl.text = _toDate != null ? DateFormat('dd-MMM-yyyy').format(_toDate!) : '';

          final rawFromTime = event!.fromTime;
          if (rawFromTime != null && rawFromTime.isNotEmpty) {
            try {
              _fromTime = TimeOfDay.fromDateTime(DateFormat("hh:mm a").parse(rawFromTime.trim()));
            } catch (_) {
              try {
                _fromTime = TimeOfDay.fromDateTime(DateFormat("HH:mm").parse(rawFromTime.trim()));
              } catch (_) {}
            }
            _fromTimeCntrl.text = rawFromTime;
          }

          final rawToTime = event!.toTime;
          if (rawToTime != null && rawToTime.isNotEmpty) {
            try {
              _toTime = TimeOfDay.fromDateTime(DateFormat("hh:mm a").parse(rawToTime.trim()));
            } catch (_) {
              try {
                _toTime = TimeOfDay.fromDateTime(DateFormat("HH:mm").parse(rawToTime.trim()));
              } catch (_) {}
            }
            _toTimeCntrl.text = rawToTime;
          }
          // }
          _eventTypeValue = event!.eventTypeID == null ? null : event!.eventTypeID.toString();

          _venueCtrl.text = event!.venue == null ? "" : event!.venue!;
          _prepDescriptionCtrl.text = event!.preparationDetail == null ? "" : event!.preparationDetail!;

          _ownerID = event!.ownerSwayamsevakID.toString();
          _ownerCtrl.text = event!.ownerSwayamsevakName.toString();
        });
        // var _geoUnitID = event!.geoUnitID == null ? null : event!.geoUnitID.toString();
        //
        // if (_geoUnitID != null) {
        //   final controller = context.read<GeoHierarchyController>();
        //
        //   final trail = await controller.getTrailFromGeoUnitId(_geoUnitID.toString());
        // }
        setState(() {});
      }
    }
    setState(() {
      _isfetingData = false;
    });
  }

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
    if (date != null && _fromDate != null && _fromDate!.isAfter(date)) {
      Statics.showToast(Statics.getLabel('ToDateCanNotBeBeforeFromDate'));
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
      if (_fromDate != null && _toDate != null && _toTime != null) {
        bool isSameDay = _fromDate!.year == _toDate!.year && _fromDate!.month == _toDate!.month && _fromDate!.day == _toDate!.day;
        if (isSameDay) {
          int fromMinutes = time.hour * 60 + time.minute;
          int toMinutes = _toTime!.hour * 60 + _toTime!.minute;
          if (toMinutes < fromMinutes) {
            Statics.showToast(Statics.getLabel('ToTimeCanNotBeBeforeFromTime'));
            return;
          }
        }
      }
      setState(() {
        _fromTime = time;
        _fromTimeCntrl.text = time.format(context);
      });
    }
  }

  _pickToTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _toTime == null ? TimeOfDay.now() : _toTime!,
    );

    if (time != null) {
      if (_fromDate != null && _toDate != null && _fromTime != null) {
        bool isSameDay = _fromDate!.year == _toDate!.year && _fromDate!.month == _toDate!.month && _fromDate!.day == _toDate!.day;
        if (isSameDay) {
          int fromMinutes = _fromTime!.hour * 60 + _fromTime!.minute;
          int toMinutes = time.hour * 60 + time.minute;
          if (toMinutes < fromMinutes) {
            Statics.showToast(Statics.getLabel('ToTimeCanNotBeBeforeFromTime'));
            return;
          }
        }
      }
      setState(() {
        _toTime = time;
        _toTimeCntrl.text = time.format(context);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      // Invalid!
      return;
    }
    // final geoUnitId = context.read<GeoHierarchyController>().deepestSelectedGeoUnitId;
    // if (geoUnitId == null || geoUnitId.isEmpty || geoUnitId == '0') {
    //   Statics.showToast(Statics.getLabel('GeoUnitValidationMessage'));
    //   return;
    // }
    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
    });
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        await saveEventDetails();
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

  saveEventDetails() async {
    if (_fromDate!.isAfter(_toDate!)) {
      Statics.showErrorDialog(context, Statics.getLabel('ToDateCanNotBeBeforeFromDate'));
      return;
    }

    bool isSameDay = _fromDate!.year == _toDate!.year && _fromDate!.month == _toDate!.month && _fromDate!.day == _toDate!.day;

    if (isSameDay && _fromTime != null && _toTime != null) {
      int fromMinutes = _fromTime!.hour * 60 + _fromTime!.minute;
      int toMinutes = _toTime!.hour * 60 + _toTime!.minute;
      if (toMinutes < fromMinutes) {
        Statics.showErrorDialog(context, Statics.getLabel('ToTimeCanNotBeBeforeFromTime'));
        return;
      }
    }
    var inputData = json.encode({
      "EventID": widget.eventId,
      "PraantID": 1,
      "EventName": event!.eventName,
      "OwnerSwayamsevakID": _ownerID,
      "EventTypeID": event!.eventTypeID,
      "GeoUnitID": _isTargetGeoLocked ? _apiGeoUnitId?.toString() : _controller.deepestSelectedGeoUnitId,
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
      "Venue": event!.venue,
      "PreparationDetail": event!.preparationDetail,
      "Description": event!.description,
      "ModifiedBy": Statics.userDetails["userID"]
    });

    var data = await Statics.saveEventDetails(inputData);
    if (data == '-1') {
      Statics.showToast(Statics.getLabel('unableToSaveData'));
    } else {
      setState(() {
        widget.eventId = int.tryParse(data.toString()) ?? widget.eventId;
        widget.onSaveDetails(widget.eventId);
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      });
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModalProgressHUD(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(20),
              width: Statics.getDeviceSize(context).width,
              child: AbsorbPointer(
                absorbing: widget.viewType == "ViewMenu" ? true : false,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        controller: _eventnameCtrl,
                        decoration: InputDecoration(labelText: Statics.getLabel('EventName')),
                        keyboardType: TextInputType.text,
                        validator: (value) {
                          if (value!.isEmpty) return (Statics.getLabel('EventNameValidationMessage'));
                          return null;
                        },
                        onSaved: (value) {
                          event!.eventName = value;
                        },
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        controller: _descriptionCtrl,
                        decoration: InputDecoration(labelText: Statics.getLabel('Description')),
                        keyboardType: TextInputType.text,
                        onSaved: (value) {
                          event!.description = value == "" ? null : value;
                        },
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          SizedBox(
                            width: Statics.getDeviceSize(context).width * 0.7,
                            child: GestureDetector(
                              onTap: _pickFromDate,
                              child: AbsorbPointer(
                                absorbing: true,
                                child: TextFormField(
                                  controller: _fromDateCntrl,
                                  decoration: InputDecoration(labelText: Statics.getLabel('FromEventDate')),
                                  textInputAction: TextInputAction.done,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return (Statics.getLabel('FromEventDateValidationMessage'));
                                    return null;
                                  },
                                ),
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
                      SizedBox(height: 10),
                      Row(
                        children: [
                          SizedBox(
                            width: Statics.getDeviceSize(context).width * 0.7,
                            child: GestureDetector(
                              onTap: _pickFrmTime,
                              child: AbsorbPointer(
                                absorbing: true,
                                child: TextFormField(
                                  controller: _fromTimeCntrl,
                                  decoration: InputDecoration(labelText: Statics.getLabel('FromTime')),
                                  textInputAction: TextInputAction.done,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return (Statics.getLabel('FromTimeValidationMessage'));
                                    return null;
                                  },
                                ),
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
                      SizedBox(height: 10),
                      Row(
                        children: [
                          SizedBox(
                            width: Statics.getDeviceSize(context).width * 0.7,
                            child: GestureDetector(
                              onTap: _pickToDate,
                              child: AbsorbPointer(
                                absorbing: true,
                                child: TextFormField(
                                  controller: _toDateCntrl,
                                  decoration: InputDecoration(labelText: Statics.getLabel('ToEventDate')),
                                  textInputAction: TextInputAction.done,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return (Statics.getLabel('ToEventDateValidationMessage'));
                                    return null;
                                  },
                                ),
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
                      SizedBox(height: 10),
                      Row(
                        children: [
                          SizedBox(
                            width: Statics.getDeviceSize(context).width * 0.7,
                            child: GestureDetector(
                              onTap: _pickToTime,
                              child: AbsorbPointer(
                                absorbing: true,
                                child: TextFormField(
                                  controller: _toTimeCntrl,
                                  decoration: InputDecoration(labelText: Statics.getLabel('ToTime')),
                                  textInputAction: TextInputAction.done,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return (Statics.getLabel('ToTimeValidationMessage'));
                                    if (_fromDate != null && _toDate != null && _fromTime != null && _toTime != null) {
                                      bool isSameDay = _fromDate!.year == _toDate!.year && _fromDate!.month == _toDate!.month && _fromDate!.day == _toDate!.day;
                                      if (isSameDay) {
                                        int fromMinutes = _fromTime!.hour * 60 + _fromTime!.minute;
                                        int toMinutes = _toTime!.hour * 60 + _toTime!.minute;
                                        if (toMinutes < fromMinutes) {
                                          return Statics.getLabel('ToTimeCanNotBeBeforeFromTime');
                                        }
                                      }
                                    }
                                    return null;
                                  },
                                ),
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
                      if (_eventType != null)
                        DropdownButtonFormField(
                          decoration: InputDecoration(labelText: Statics.getLabel('EventType')),
                          isExpanded: true,
                          value: _eventTypeValue == "" ? null : _eventTypeValue,
                          items: _eventType!.map((bg) => DropdownMenuItem(value: bg.staticID.toString(), child: Text(bg.localizedCodeForDisplay))).toList(),
                          onChanged: (value) {
                            setState(() {
                              _eventTypeValue = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) return (Statics.getLabel('EventTypeValidationMessage'));
                            return null;
                          },
                          onSaved: (value) {
                            if (value != null && value.isNotEmpty)
                              event!.eventTypeID = int.parse(value);
                            else
                              event!.eventTypeID = null;
                          },
                        ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        controller: _venueCtrl,
                        decoration: InputDecoration(labelText: Statics.getLabel('Venue')),
                        keyboardType: TextInputType.text,
                        onSaved: (value) {
                          event!.venue = value == "" ? null : value;
                        },
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        controller: _prepDescriptionCtrl,
                        decoration: InputDecoration(labelText: Statics.getLabel('PreparationDetail')),
                        keyboardType: TextInputType.text,
                        onSaved: (value) {
                          event!.preparationDetail = value == "" ? null : value;
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Legend(legendString: 'TargetGeoUnit', fontsize: 18),
                      if (_isGeoUnitMismatch) _buildTargetGeoUnitConfirmBanner(),
                      dropdownSection(),

                      ///
                      SizedBox(height: 10),
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        enabled: false,
                        controller: _ownerCtrl,
                        decoration: InputDecoration(labelText: Statics.getLabel('EventOwner')),
                        keyboardType: TextInputType.text,
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      if (_isLoading)
                        CircularProgressIndicator()
                      else if (widget.viewType == "ViewMenu")
                        Text(Statics.getLabel('canNotMakeChanges'))
                      else
                        MaterialButton(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          color: Theme.of(context).primaryColor,
                          textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                          onPressed: _submit,
                          child: Text(
                            Statics.getLabel('Submit'),
                            style: TextStyle(fontSize: 25),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          inAsyncCall: _isfetingData),
    );
  }

  Future<void> _onConfirmUpdateTargetGeoUnit() async {
    setState(() {
      _isTargetGeoLocked = false;
      _isfetingData = true;
    });
    try {
      await _controller.loadHierarchyForUser();
    } finally {
      if (mounted) {
        setState(() {
          _isfetingData = false;
        });
      }
    }
  }

  Future<void> _onRevertTargetGeoUnit() async {
    setState(() {
      _isTargetGeoLocked = true;
      _isfetingData = true;
    });
    try {
      if (_apiGeoUnitId != null && _apiGeoUnitId != 0) {
        final trail = await _controller.getTrailFromGeoUnitId(_apiGeoUnitId!.toString());
        if (trail != null) {
          await _controller.setHierarchyFromTrail(trail: trail, setMahanagar: false);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isfetingData = false;
        });
      }
    }
  }

  Widget _buildTargetGeoUnitConfirmBanner() {
    if (_isTargetGeoLocked) {
      return Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline, color: Colors.orange.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Statics.getLabel('TargetGeoUnitUpdateNote'),
                    style: TextStyle(fontSize: 13, color: Colors.orange.shade900, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: _onConfirmUpdateTargetGeoUnit,
                child: Text(Statics.getLabel('ConfirmationYes')),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_open_outlined, color: Colors.green.shade800, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              Statics.getLabel('TargetGeoUnitUnlockedNote'),
              style: TextStyle(fontSize: 13, color: Colors.green.shade900, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton(
            onPressed: _onRevertTargetGeoUnit,
            child: Text(Statics.getLabel('KeepOriginal')),
          ),
        ],
      ),
    );
  }

  Widget dropdownSection() {
    return AbsorbPointer(
      absorbing: _isTargetGeoLocked,
      child: Opacity(
        opacity: _isTargetGeoLocked ? 0.6 : 1.0,
        child: ChangeNotifierProvider.value(
          value: _controller,
          child: Consumer<GeoHierarchyController>(builder: (_, ctrl, __) {
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 20,
                      width: 80,
                      child: MaterialButton(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          color: Theme.of(context).primaryColor,
                          textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                          onPressed: () {
                            setState(() {});
                            ctrl.loadHierarchyForUser();
                          },
                          child: Text(
                            Statics.getLabel('clear'),
                            style: TextStyle(fontSize: 12),
                          )),
                    ),
                  ],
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

                if (ctrl.hasItems(GeoLevel.Mandal))
                  GeoDropdownWidget(
                    level: GeoLevel.Mandal,
                    title: 'Mandal',
                    controller: ctrl,
                  ),

                if (ctrl.hasItems(GeoLevel.Graam))
                  GeoDropdownWidget(
                    level: GeoLevel.Graam,
                    title: 'Graam',
                    controller: ctrl,
                  ),

                if (ctrl.hasItems(GeoLevel.Vasti))
                  GeoDropdownWidget(
                    level: GeoLevel.Vasti,
                    title: 'Vasti',
                    controller: ctrl,
                  ),

                if (ctrl.hasItems(GeoLevel.Shaakhaa))
                  GeoDropdownWidget(
                    level: GeoLevel.Shaakhaa,
                    title: 'Shaakhaa',
                    controller: ctrl,
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
