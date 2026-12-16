import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../helpers/file_picker_helper.dart';
import '../helpers/static_data.dart' as Statics;
import '../models/response_model/event_master_list_resp_model.dart';
import '../providers/bals.dart';
import '../utils/globals.dart';
import '../utils/stable_geounit_class.dart';
import '../utils/user_session.dart';
import '../widgets/legend.dart';
import 'map_location_picker_screen.dart';
import 'shakha_pustika/download_play_cell_widget.dart';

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
  List<Datafiles> _eventFiles = [];
  bool _isDownloadingFile = false;

  EventMasterBAL? event;
  int? eventIdNEW;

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
  String? _lat;
  String? _lng;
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
      final session = UserSession.instance;
      final ownerName = session.isLoaded ? session.fullName : (Statics.userDetails["FullName"]?.toString() ?? "");
      setState(() {
        event = new EventMasterBAL(null, 1, null, "", "", "", "", "", "", null, Statics.userDetails["UserID"], ownerName, "", "", "");

        _ownerCtrl.text = ownerName;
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
      final _list = dataList.listEventMaster;
      if (_list == null || _list.isEmpty) {
        setState(() {
          _isfetingData = false;
        });
        return;
      }
      var data = EventMasterBAL(
        _list[0].eventID,
        _list[0].praantID,
        _list[0].eventTypeID,
        _list[0].eventName,
        _list[0].description,
        _list[0].fromDateStr,
        _list[0].toDateStr,
        _list[0].fromTimeStr,
        _list[0].toTimeStr,
        _list[0].geoUnitID,
        _list[0].ownerSwayamsevakID,
        _list[0].ownerSwayamsevakName,
        _list[0].ownerSwayamsevakMobileNumber,
        _list[0].preparationDetail,
        _list[0].venue,
        lat: _list[0].lat,
        lng: _list[0].lng,
      );

      event = data;
      _eventFiles = List<Datafiles>.from(dataList.eventFiles ?? []);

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
          _lat = event!.lat;
          _lng = event!.lng;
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
    FocusManager.instance.primaryFocus?.unfocus();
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
    FocusManager.instance.primaryFocus?.unfocus();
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
    FocusManager.instance.primaryFocus?.unfocus();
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
    FocusManager.instance.primaryFocus?.unfocus();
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

    if (!mounted) return;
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
      "EventID": eventIdNEW ?? widget.eventId,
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
      "lat": _lat,
      "lng": _lng,
      "PreparationDetail": event!.preparationDetail,
      "Description": event!.description,
      "ModifiedBy": Statics.userDetails["userID"]
    });

    var data = await Statics.saveEventDetails(inputData);
    if (data == '-1') {
      Statics.showToast(Statics.getLabel('unableToSaveData'));
    } else {
      setState(() {
        eventIdNEW = int.tryParse(data.toString()) ?? widget.eventId;
        widget.onSaveDetails(eventIdNEW);
        _isLoading = false;
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      });
      log("LOGGING >>>>>>>>>>> ${eventIdNEW ?? widget.eventId}");
      if (!mounted) return;
      if (eventIdNEW != null && eventIdNEW! > 0 && widget.viewType != "EditMenu") {
        await _showEventFilesDialog();
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _openMapPicker() async {
    FocusScope.of(context).unfocus();
    final initial = Statics.parseCoordinates(_lat, _lng);
    final result = await Navigator.of(context).push<PickedMapLocation>(
      MaterialPageRoute(
        builder: (_) => MapLocationPickerScreen(
          initialLocation: initial,
          initialAddress: _venueCtrl.text.trim(),
        ),
      ),
    );
    if (result == null || !mounted) return;

    final existingVenue = _venueCtrl.text.trim();
    final selectedAddress = result.address.trim();
    var shouldReplaceVenue = existingVenue.isEmpty;

    if (existingVenue.isNotEmpty && selectedAddress.isNotEmpty && existingVenue != selectedAddress) {
      final choice = await showVenueReplaceConfirmationDialog(
        context: context,
        existingVenue: existingVenue,
        selectedAddress: selectedAddress,
      );
      if (!mounted || (choice != 'keep' && choice != 'replace')) {
        return;
      }
      shouldReplaceVenue = choice == 'replace';
    }

    setState(() {
      _lat = result.latitude.toStringAsFixed(6);
      _lng = result.longitude.toStringAsFixed(6);
      if (shouldReplaceVenue && selectedAddress.isNotEmpty) {
        _venueCtrl.text = selectedAddress;
      }
      event?.lat = _lat;
      event?.lng = _lng;
      event?.venue = _venueCtrl.text;
    });
  }

  Widget _buildVenueSection(bool isViewOnly) {
    final hasCoords = Statics.parseCoordinates(_lat, _lng) != null;
    final primary = Theme.of(context).primaryColor;

    final venueField = TextFormField(
      textInputAction: TextInputAction.next,
      controller: _venueCtrl,
      minLines: 1,
      maxLines: null,
      readOnly: isViewOnly,
      decoration: InputDecoration(
        label: RichText(
          text: TextSpan(children: [
            TextSpan(text: Statics.getLabel('Venue'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
            TextSpan(text: "  *", style: TextStyle(color: Colors.red)),
          ]),
        ),
        suffixIcon: isViewOnly
            ? (hasCoords
                ? IconButton(
                    icon: const Icon(Icons.directions_rounded, color: Colors.purple),
                    tooltip: Statics.getLabel('OpenInGoogleMaps', returnKey: true),
                    onPressed: () => Statics.openGoogleMapsDirections(lat: _lat, lng: _lng),
                  )
                : null)
            : IconButton(
                icon: const Icon(Icons.add_location_alt_rounded, color: Colors.purple),
                tooltip: Statics.getLabel('PickLocationOnMap', returnKey: true),
                onPressed: _openMapPicker,
              ),
      ),
      keyboardType: TextInputType.text,
      onSaved: (value) {
        event!.venue = value == "" ? null : value;
      },
      validator: (value) {
        if (value == null || value.isEmpty) return (Statics.getLabel('EventVenueValidationMessage'));
        return null;
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isViewOnly && hasCoords)
          GestureDetector(
            onTap: () => Statics.openGoogleMapsDirections(lat: _lat, lng: _lng),
            child: AbsorbPointer(
              absorbing: true,
              child: venueField,
            ),
          )
        else
          AbsorbPointer(
            absorbing: isViewOnly,
            child: venueField,
          ),
        if (hasCoords) ...[
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: isViewOnly ? () => Statics.openGoogleMapsDirections(lat: _lat, lng: _lng) : _openMapPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primary.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isViewOnly ? Icons.directions_rounded : Icons.location_on_rounded,
                    size: 16,
                    color: primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      isViewOnly ? Statics.getLabel('OpenInGoogleMaps', returnKey: true) : '${Statics.getLabel('CoordinatesCaptured', returnKey: true)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ),
                  if (!isViewOnly) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _lat = null;
                          _lng = null;
                          event?.lat = null;
                          event?.lng = null;
                        });
                      },
                      child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade700),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isViewOnly = widget.viewType == "ViewMenu";
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: ModalProgressHUD(
            child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.all(20),
                width: Statics.getDeviceSize(context).width,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      AbsorbPointer(
                        absorbing: isViewOnly,
                        child: Column(
                          children: <Widget>[
                            TextFormField(
                              textInputAction: TextInputAction.next,
                              controller: _eventnameCtrl,
                              decoration: InputDecoration(
                                  label: RichText(
                                text: TextSpan(children: [
                                  TextSpan(text: Statics.getLabel('EventName'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                  TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                ]),
                              )),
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
                              minLines: 1,
                              maxLines: null,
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
                                        decoration: InputDecoration(
                                            label: RichText(
                                          text: TextSpan(children: [
                                            TextSpan(text: Statics.getLabel('FromEventDate'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                            TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                          ]),
                                        )),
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
                                        decoration: InputDecoration(
                                            label: RichText(
                                          text: TextSpan(children: [
                                            TextSpan(text: Statics.getLabel('FromTime'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                            TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                          ]),
                                        )),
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
                                        decoration: InputDecoration(
                                            label: RichText(
                                          text: TextSpan(children: [
                                            TextSpan(text: Statics.getLabel('ToEventDate'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                            TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                          ]),
                                        )),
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
                                        decoration: InputDecoration(
                                            label: RichText(
                                          text: TextSpan(children: [
                                            TextSpan(text: Statics.getLabel('ToTime'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                            TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                          ]),
                                        )),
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
                                decoration: InputDecoration(
                                    label: RichText(
                                  text: TextSpan(children: [
                                    TextSpan(text: Statics.getLabel('EventType'), style: TextStyle(color: Colors.grey.shade800, fontSize: 18)),
                                    TextSpan(text: "  *", style: TextStyle(color: Colors.red))
                                  ]),
                                )),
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
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      _buildVenueSection(isViewOnly),
                      SizedBox(
                        height: 10,
                      ),
                      AbsorbPointer(
                        absorbing: isViewOnly,
                        child: TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _prepDescriptionCtrl,
                          minLines: 1,
                          maxLines: null,
                          decoration: InputDecoration(labelText: Statics.getLabel('PreparationDetail')),
                          keyboardType: TextInputType.text,
                          onSaved: (value) {
                            event!.preparationDetail = value == "" ? null : value;
                          },
                        ),
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      _buildFormMediaSection(),
                      SizedBox(
                        height: 20,
                      ),
                      AbsorbPointer(
                        absorbing: isViewOnly,
                        child: Column(
                          children: [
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
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      if (_isLoading)
                        CircularProgressIndicator()
                      else if (isViewOnly)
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
            inAsyncCall: _isfetingData),
      ),
    );
  }

  Future<void> _refreshEventFiles() async {
    if ((eventIdNEW ?? widget.eventId) == null || (eventIdNEW ?? widget.eventId!) <= 0) return;
    final dataList = await Statics.getEventList(eventID: eventIdNEW ?? widget.eventId);
    if (!mounted) return;
    final _list = dataList.listEventMaster;
    if (_list != null && _list.isNotEmpty) {
      setState(() {
        _eventFiles = List<Datafiles>.from(dataList.eventFiles ?? []);
      });
    }
  }

  String _resolveFileUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = Statics.baseUrl.endsWith('/') ? Statics.baseUrl : '${Statics.baseUrl}/';
    final rel = path.startsWith('/') ? path.substring(1) : path;
    return '$base$rel';
  }

  bool _isAudio(String path) {
    const audioExt = ['.mp3', '.wav', '.m4a', '.aac', '.ogg'];
    final lower = path.toLowerCase();
    return audioExt.any((ext) => lower.endsWith(ext));
  }

  bool _isImage(String path) {
    const imageExt = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
    final lower = path.toLowerCase();
    return imageExt.any((ext) => lower.endsWith(ext));
  }

  IconData _getFileIcon(String pathOrExt) {
    final lower = pathOrExt.toLowerCase();
    if (_isImage(lower) || ['jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'].contains(lower)) return Icons.image_rounded;
    if (_isAudio(lower) || ['mp3', 'wav', 'm4a', 'aac', 'ogg'].contains(lower)) return Icons.audiotrack_rounded;
    if (lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.avi') || lower.endsWith('.mkv') || ['mp4', 'mov', 'avi', 'mkv'].contains(lower)) {
      return Icons.videocam_rounded;
    }
    if (lower.endsWith('.pdf') || lower == 'pdf') return Icons.picture_as_pdf_rounded;
    return Icons.insert_drive_file_rounded;
  }

  String _getFileTypeDisplayName(String pathOrExt) {
    final lower = pathOrExt.toLowerCase();
    if (_isAudio(lower) || ['mp3', 'wav', 'm4a', 'aac', 'ogg'].contains(lower)) {
      return Statics.getLabel('AudioFile', returnKey: true);
    } else if (_isImage(lower) || ['jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'].contains(lower)) {
      return Statics.getLabel('Image', returnKey: true);
    } else if (lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.avi') || lower.endsWith('.mkv') || ['mp4', 'mov', 'avi', 'mkv'].contains(lower)) {
      return Statics.getLabel('Video', returnKey: true);
    } else if (lower.endsWith('.pdf') || lower == 'pdf') {
      return "PDF ${Statics.getLabel('Document', returnKey: true)}";
    } else if (lower.endsWith('.doc') || lower.endsWith('.docx') || lower.endsWith('.xls') || lower.endsWith('.xlsx') || ['doc', 'docx', 'xls', 'xlsx'].contains(lower)) {
      return Statics.getLabel('Document', returnKey: true);
    }
    return Statics.getLabel('File', returnKey: true);
  }

  Future<void> _openAnyaFile(String url, String filenameSave) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      Statics.showToast(Statics.getLabel('ProblemMassage'));
      return;
    }

    final filename = "${filenameSave}_${url.split("/").last}";

    if (_isImage(uri.path)) {
      _showGalleryDialog(url, filename);
      return;
    }

    setState(() => _isDownloadingFile = true);
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Directory dir = await getApplicationDocumentsDirectory();
        final String savePath = "${dir.path}/$filename";
        await File(savePath).writeAsBytes(response.bodyBytes);
        await OpenFilex.open(savePath);
      } else {
        Statics.showToast(Statics.getLabel('DownloadFailed'));
      }
    } catch (e) {
      log("Error downloading file: $e");
      Statics.showToast(Statics.getLabel('DownloadFailed'));
    } finally {
      if (mounted) {
        setState(() => _isDownloadingFile = false);
      }
    }
  }

  void _showGalleryDialog(String baseUrl, String filename) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(builder: (context, set) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Statics.getLabel("DoDownload"),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      onPressed: _isDownloadingFile
                          ? null
                          : () async {
                              set(() => _isDownloadingFile = true);
                              await MyAppGlobals.downloadFile(baseUrl, filename);
                              set(() => _isDownloadingFile = false);
                            },
                      icon: _isDownloadingFile ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download, color: Colors.purple),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: CachedNetworkImage(
                    imageUrl: baseUrl,
                    errorWidget: (_, __, ___) => SizedBox(
                      width: double.infinity,
                      height: 150,
                      child: Center(child: Text(Statics.getLabel("errorOccurred"))),
                    ),
                    progressIndicatorBuilder: (_, __, ___) => const SizedBox(
                      width: double.infinity,
                      height: 150,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Future<bool> _showUploadConfirmationDialog(AppPickedFile picked) async {
    final isImg = _isImage(picked.name.isNotEmpty ? picked.name : picked.extension);
    final sizeKb = picked.sizeInBytes / 1024;
    final sizeStr = sizeKb > 1024 ? "${(sizeKb / 1024).toStringAsFixed(2)} MB" : "${sizeKb.toStringAsFixed(1)} KB";

    bool isUploading = false;
    bool uploaded = false;
    final primary = Theme.of(context).primaryColor;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.cloud_upload_rounded, color: primary, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('UploadMedia'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isImg && picked.file.existsSync())
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              picked.file,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getFileIcon(picked.extension),
                              size: 32,
                              color: primary,
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                picked.name.isNotEmpty ? picked.name : _getFileTypeDisplayName(picked.extension),
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$sizeStr${picked.wasCompressed ? ' (Compressed)' : ''}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    Statics.getLabel('UploadMediaConfirm'),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                  ),
                  if (isUploading) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: primary),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          Statics.getLabel('UploadingMedia', returnKey: true),
                          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isUploading ? null : () => Navigator.of(dialogCtx).pop(),
                  child: Text(
                    Statics.getLabel('Cancel', returnKey: true),
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isUploading
                      ? null
                      : () async {
                          log("LOGGING 4444444 >>>>>>>>>>> ${eventIdNEW ?? widget.eventId}");
                          bool isConnected = await Statics.isInternetConnected();
                          if (!isConnected) {
                            if (context.mounted) {
                              Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
                            }
                            return;
                          }

                          setDialogState(() => isUploading = true);

                          try {
                            final result = await Statics.saveEventFiles(
                              eventID: int.parse((eventIdNEW ?? widget.eventId).toString()),
                              modifiedBy: int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0"),
                              mahiti: "",
                              base64: picked.base64DataUrl,
                              filepath: "",
                            );

                            if (!mounted) return;

                            if (result.success) {
                              uploaded = true;
                              Statics.showToast(Statics.getLabel('MediaUploadedSuccess'));
                              try {
                                await _refreshEventFiles();
                              } catch (e, stack) {
                                log("Refresh event files error: $e\n$stack");
                              }
                              if (dialogCtx.mounted) {
                                Navigator.of(dialogCtx).pop();
                              }
                            } else {
                              setDialogState(() => isUploading = false);
                              Statics.showToast(result.message.isNotEmpty ? result.message : Statics.getLabel('unableToCompleteProcess'));
                            }
                          } catch (e, stack) {
                            log("Upload event file error: $e\n$stack");
                            if (mounted) {
                              setDialogState(() => isUploading = false);
                              Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
                            }
                          }
                        },
                  child: Text(Statics.getLabel('Submit', returnKey: true)),
                ),
              ],
            );
          },
        );
      },
    );

    return uploaded;
  }

  Future<void> _pickAndUploadEventFile(BuildContext parentDialogCtx, void Function(void Function()) setParentDialogState) async {
    try {
      final picked = await AppFilePicker.pickFile(
        context: parentDialogCtx,
        mode: FilePickMode.any,
        maxImageSizeMb: 5.0,
        maxNonImageSizeMb: 10.0,
      );
      if (picked != null && mounted) {
        log("LOGGING 3333333 >>>>>>>>>>> ${eventIdNEW ?? widget.eventId}");
        final uploaded = await _showUploadConfirmationDialog(picked);
        if (uploaded && parentDialogCtx.mounted) {
          setParentDialogState(() {});
        }
      }
    } catch (e) {
      log("Error picking event file: $e");
      Statics.showToast(Statics.getLabel('couldNotPickFileMsg'));
    }
  }

  Future<void> _confirmAndDeleteEventFile(Datafiles file, void Function(void Function()) setParentDialogState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: Colors.red.shade700, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  Statics.getLabel('Delete'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            Statics.getLabel('DeleteMediaConfirm'),
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade800),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(
                Statics.getLabel('Cancel', returnKey: true),
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(Statics.getLabel('Delete')),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      if (mounted) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      }
      return;
    }

    try {
      final result = await Statics.deleteEventMedia(
        eventID: eventIdNEW ?? widget.eventId,
        mediaPkId: file.pkid,
      );

      if (!mounted) return;

      if (result.success) {
        _eventFiles.removeWhere((item) => (item.pkid != null && file.pkid != null && item.pkid == file.pkid) || (item.filepath != null && item.filepath == file.filepath));
        setParentDialogState(() {});
        Statics.showToast(Statics.getLabel('MediaDeletedSuccess'));
        await _refreshEventFiles();
        if (mounted) setParentDialogState(() {});
      } else {
        Statics.showToast(result.message.isNotEmpty ? result.message : Statics.getLabel('unableToCompleteProcess'));
      }
    } catch (e, stack) {
      log("Delete event file error: $e\n$stack");
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      }
    }
  }

  Widget _buildFormMediaSection() {
    final bool isExistingEvent = (eventIdNEW ?? widget.eventId) != null && (eventIdNEW ?? widget.eventId)! > 0;
    final bool canEdit = widget.viewType != "ViewMenu";
    final primary = Theme.of(context).primaryColor;

    if (!isExistingEvent) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                Statics.getLabel('MediaOptionalAddLaterNote'),
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.attachment_rounded, size: 18, color: primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  Statics.getLabel('eventMedia'),
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                ),
              ),
              if (_eventFiles.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_eventFiles.length}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                ),
            ],
          ),
          const Divider(height: 14),
          if (_eventFiles.isNotEmpty)
            ...List.generate(
              _eventFiles.length,
              (index) => _buildEventFileCard(
                _eventFiles[index],
                index,
                setState,
                _isLoading,
                canDelete: canEdit,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                Statics.getLabel('NoMediaAttached'),
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
              ),
            ),
          if (canEdit) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary.withValues(alpha: 0.6)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              ),
              onPressed: _isLoading ? null : () => _pickAndUploadEventFile(context, setState),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: Text(
                _eventFiles.isEmpty ? Statics.getLabel('AddMedia') : Statics.getLabel('AddMoreMedia'),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventFileCard(
    Datafiles file,
    int index,
    void Function(void Function()) setParentState,
    bool isBusy, {
    bool canDelete = true,
  }) {
    final filePath = file.filepath ?? '';
    final fileUrl = _resolveFileUrl(filePath);
    final fileName = filePath.isNotEmpty ? filePath.split('/').last : 'Media ${index + 1}';
    final hasAudio = _isAudio(filePath);
    final hasImage = _isImage(filePath);
    final primary = Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          if (hasAudio) ...[
            Expanded(
              child: DownloadPlayCell(
                pkid: file.pkid ?? eventIdNEW ?? widget.eventId ?? 0,
                tablename: 'eventfiles',
                remoteRelativePath: filePath,
                resolvedUrlForDiskCheck: fileUrl,
                title: fileName,
                showDeleteIcon: false,
                hasDatabaseTable: false,
              ),
            ),
          ] else if (hasImage) ...[
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _showGalleryDialog(fileUrl, fileName),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: fileUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(Icons.image, size: 32, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Statics.getLabel("Document", returnKey: true) + " ${index + 1}", //fileName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primary,
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Statics.getLabel("tapToViewImage"),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.open_in_new, size: 16, color: primary),
                  ],
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openAnyaFile(
                  fileUrl,
                  "EventFile_${eventIdNEW ?? widget.eventId}_${file.pkid ?? index}",
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(_getFileIcon(filePath), size: 20, color: primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Statics.getLabel("Document", returnKey: true) + " $index", //fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: primary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getFileTypeDisplayName(filePath),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.open_in_new, size: 16, color: primary),
                  ],
                ),
              ),
            ),
          ],
          if (canDelete) ...[
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 20),
              onPressed: isBusy ? null : () => _confirmAndDeleteEventFile(file, setParentState),
              tooltip: Statics.getLabel('Delete'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showEventFilesDialog() async {
    final primary = Theme.of(context).primaryColor;
    bool isBusy = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.attachment_rounded, color: primary, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('eventMedia'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (_eventFiles.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_eventFiles.length}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                      ),
                    ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      Statics.getLabel('AttachEventFilesPrompt'),
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Statics.getLabel('MediaOptionalAddLaterNote'),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 12),
                    if (_eventFiles.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 260),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              _eventFiles.length,
                              (index) => _buildEventFileCard(_eventFiles[index], index, setDialogState, isBusy),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          Statics.getLabel('NoMediaAttached'),
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                        ),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: BorderSide(color: primary.withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      ),
                      onPressed: isBusy
                          ? null
                          : () async {
                              log("LOGGING 222222 >>>>>>>>>>> ${eventIdNEW ?? widget.eventId}");
                              setDialogState(() => isBusy = true);
                              try {
                                await _pickAndUploadEventFile(ctx, setDialogState);
                              } finally {
                                if (ctx.mounted) {
                                  setDialogState(() => isBusy = false);
                                }
                              }
                            },
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                      label: Text(
                        _eventFiles.isEmpty ? Statics.getLabel('AddMedia') : Statics.getLabel('AddMoreMedia'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (_eventFiles.isEmpty)
                  TextButton(
                    onPressed: isBusy ? null : () => Navigator.of(dialogCtx).pop(),
                    child: Text(
                      Statics.getLabel('Skip'),
                      style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: isBusy ? null : () => Navigator.of(dialogCtx).pop(),
                    child: Text(Statics.getLabel('Done')),
                  ),
              ],
            );
          },
        );
      },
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

/// Prompts the user to either keep [existingVenue] or replace it with
/// [selectedAddress] when a map location is picked over an already-filled venue.
/// Returns `'keep'`, `'replace'`, or `null` if dismissed/cancelled.
Future<String?> showVenueReplaceConfirmationDialog({
  required BuildContext context,
  required String existingVenue,
  required String selectedAddress,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) {
      Widget optionCard({
        required IconData icon,
        required String label,
        required String value,
        required String choiceKey,
      }) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(dialogCtx).pop(choiceKey),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200),
              color: Colors.purple.shade50.withValues(alpha: 0.35),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF8E24AA), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF8E24AA)),
              ],
            ),
          ),
        );
      }

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          Statics.getLabel('replaceVenueTitle'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Statics.getLabel('replaceVenueMsg'),
                style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              optionCard(
                icon: Icons.edit_note_rounded,
                label: Statics.getLabel('keepCurrentVenue'),
                value: existingVenue,
                choiceKey: 'keep',
              ),
              const SizedBox(height: 10),
              optionCard(
                icon: Icons.location_on_rounded,
                label: Statics.getLabel('replaceWithSelectedLocation'),
                value: selectedAddress,
                choiceKey: 'replace',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(null),
            child: Text(
              Statics.getLabel('Cancel'),
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      );
    },
  );
}
