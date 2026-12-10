import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/new_search_swayamsevak_model.dart';
import '../providers/bals.dart';
import '../widgets/legend.dart';
import '../widgets/sharing_card.dart';

class SoochiSharing extends StatefulWidget {
  static const String routeName = '/soochi-sharing-screen';

  @override
  _SoochiSharingState createState() => _SoochiSharingState();
}

class _SoochiSharingState extends State<SoochiSharing> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  Statics.ScreenArguments? args;
  var soochiId;
  var viewType;
  Future<List<dynamic>>? _sharingList;
  List<MenuChoices> choices = [];
  List<String> strEmail = [];
  List<String> strMobile = [];
  final Map<dynamic, dynamic> _selectedSharings = {};
  List<dynamic>? _loadedSharings;

  dynamic _getSharingId(dynamic sharing) {
    if (sharing is Map) {
      return sharing["SoochiSharingID"] ?? sharing["SwayamsevakID"] ?? sharing["MobileNumber"] ?? sharing["SwayamsevakFullName"];
    }
    return sharing;
  }

  void _syncEmailAndMobile() {
    strEmail = _selectedSharings.values
        .map((m) => m["Email"]?.toString().trim() ?? '')
        .where((e) => e.isNotEmpty && e != 'null' && e != 'N/A')
        .toSet()
        .toList();
    strMobile = _selectedSharings.values
        .map((m) => m["MobileNumber"]?.toString().trim() ?? '')
        .where((m) => m.isNotEmpty && m != 'null')
        .toSet()
        .toList();
  }

  void _syncSelectAll() {
    if (_loadedSharings != null && _loadedSharings!.isNotEmpty) {
      _isSelectAll = _loadedSharings!.every((m) {
        final id = _getSharingId(m);
        return id != null && _selectedSharings.containsKey(id);
      });
    } else {
      _isSelectAll = false;
    }
  }
  TextEditingController _swController = TextEditingController();
  String? _swValue = "";
  TextEditingController _soochiController = TextEditingController();
  String? _soochiValue = "";

  var _isLoading = false;
  var _isFirstCall = true;
  var _canEdit = true;

  bool _isSelectAll = false;

  bool _isfetingData = false;

  @override
  void initState() {
    super.initState();
    populateChoice();
    setState(() {
      print("dswnfs");
      _sharingList = _getSharingList();
      //Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall == true) {
      args = ModalRoute.of(context)!.settings.arguments as Statics.ScreenArguments;
      soochiId = args!.itemID;
      viewType = args!.viewType;
      _sharingList = _getSharingList();
    }
    _isFirstCall = false;
  }

  @override
  void dispose() {
    super.dispose();
    _swController.dispose();
    _soochiController.dispose();
  }

  void onSaveDetails() {
    setState(() {
      _sharingList = _getSharingList();
      _selectedSharings.clear();
      _syncEmailAndMobile();
      _isSelectAll = false;
    });
  }

  void populateChoice() {
    setState(() {
      choices = [new MenuChoices("SendMail", Icons.mail, Statics.getLabel('SendMail')), new MenuChoices("SendSMS", Icons.sms, Statics.getLabel('SendSMS'))];
    });
  }

  void onCheckCard(dynamic itemOrEmail, [dynamic mobileNum]) {
    dynamic item;
    if (itemOrEmail is Map) {
      item = itemOrEmail;
    } else if (_loadedSharings != null) {
      item = _loadedSharings!.firstWhere(
        (m) => m["Email"] == itemOrEmail || m["MobileNumber"] == mobileNum,
        orElse: () => null,
      );
    }
    if (item != null) {
      final id = _getSharingId(item);
      if (id != null) {
        _selectedSharings[id] = item;
      }
    }
    setState(() {
      _syncEmailAndMobile();
      _syncSelectAll();
    });
  }

  void onUnCheckCard(dynamic itemOrEmail, [dynamic mobileNum]) {
    dynamic item;
    if (itemOrEmail is Map) {
      item = itemOrEmail;
    } else if (_loadedSharings != null) {
      item = _loadedSharings!.firstWhere(
        (m) => m["Email"] == itemOrEmail || m["MobileNumber"] == mobileNum,
        orElse: () => null,
      );
    }
    if (item != null) {
      final id = _getSharingId(item);
      if (id != null) {
        _selectedSharings.remove(id);
      }
    }
    setState(() {
      _syncEmailAndMobile();
      _syncSelectAll();
    });
  }

  void onSelectAll(dynamic value) {
    final bool select = value == true;
    setState(() {
      _isSelectAll = select;
      _selectedSharings.clear();
      if (select && _loadedSharings != null) {
        for (var sharing in _loadedSharings!) {
          final id = _getSharingId(sharing);
          if (id != null) {
            _selectedSharings[id] = sharing;
          }
        }
      }
      _syncEmailAndMobile();
    });
  }

  void onMenuSelected(MenuChoices choice) async {
    _syncEmailAndMobile();
    if (choice.menuType == "SendMail") {
      if (strEmail.isEmpty) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      UrlLauncher.launchUrl(Uri.parse("mailto:" + strEmail.join(',')));
    } else if (choice.menuType == "SendSMS") {
      if (strMobile.isEmpty) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      UrlLauncher.launchUrl(Uri.parse("sms:" + strMobile.join(',')));
    }
  }

  Future<List<dynamic>> _getSharingList() async {
    print("_getSharingList_getSharingList running");
    setState(() {
      _isfetingData = true;
    });
    bool isConnected = await Statics.isInternetConnected();
    if (isConnected) {
      final list = await Statics.getSoochiSharing(soochiId);
      if (mounted) {
        setState(() {
          _isfetingData = false;
          _loadedSharings = list;
          _syncSelectAll();
        });
      }
      return list;
    } else {
      if (mounted) {
        setState(() {
          _isfetingData = false;
        });
      }
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return [];
    }
  }

  void _getCsv() async {
    List<dynamic> dataList;
    if (_loadedSharings != null && _loadedSharings!.isNotEmpty) {
      dataList = _loadedSharings!;
    } else {
      setState(() {
        _isfetingData = true;
      });
      dataList = await _getSharingList();
      setState(() {
        _isfetingData = false;
      });
    }

    if (dataList.isEmpty) {
      Statics.showToast(Statics.getLabel('noDataFoundTryAnotherSearch'));
      return;
    }

    // nothing selected -> everything; otherwise only the selected rows
    final bool selectedOnly = _selectedSharings.isNotEmpty;
    final List<dynamic> exportList = selectedOnly
        ? dataList.where((d) => _selectedSharings.containsKey(_getSharingId(d))).toList()
        : dataList;

    final total = exportList.length;
    if (total == 0) return;

    // ── Summary + confirmation (similarly as in search_main_tab) ──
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
            Row(
              children: [
                Icon(Icons.table_chart_rounded, size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 8),
                Text(
                  '${Statics.getLabel('totalDisplayed')}: ',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Text(
                  '$total',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ],
            ),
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

    setState(() {
      _isfetingData = true;
    });

    try {
      List<List<dynamic>> rows = [];
      List<dynamic> header = [];
      header.add("Full Name");
      header.add("Mobile Number");
      header.add("E-mail");
      header.add("Bhaag Name");
      header.add("Shahar Name");
      header.add("Nagar Name");
      header.add("Mandal Name");
      header.add("Graam Name");
      header.add("Vasti Name");
      header.add("Shaakhaa Name");
      header.add("Daayitva GeoUnit Name");
      header.add("Level Name");
      header.add("Daayitva Name");
      rows.add(header);

      for (int i = 0; i < exportList.length; i++) {
        var data = exportList[i];

        List<dynamic> row = [];
        row.add((data["SwayamsevakFullName"] ?? "").toString());
        row.add((data["MobileNumber"] ?? "").toString());
        row.add((data["Email"] ?? "").toString());
        row.add((data["BhaagName"] ?? "").toString());
        row.add((data["ShaharName"] ?? "").toString());
        row.add((data["NagarName"] ?? "").toString());
        row.add((data["MandalName"] ?? "").toString());
        row.add((data["GraamName"] ?? "").toString());
        row.add((data["VastiName"] ?? "").toString());
        row.add((data["ShaakhaaName"] ?? "").toString());
        row.add((data["DaayitvaGeoUnitName"] ?? "").toString());
        row.add((data["DaayitvaLevelName"] ?? "").toString());
        row.add((data["DaayitvaName"] ?? "").toString());
        rows.add(row);
      }
      if (rows.length > 1) {
        await Statics.convertToCsv(rows, "SoochiSharingList" + "_" + DateFormat('ddmmyyyyHHmmss').format(DateTime.now()), context);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isfetingData = false;
        });
      }
    }
  }

  Future<List<SwayamsevakNewData>> populateSwayamSevak(String pattern) async {
    bool isConnected = await Statics.isInternetConnected();

    if (pattern.length < 2) return [];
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
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return [];
    }
  }

  Future<List<dynamic>> populateSoochi(String pattern) async {
    bool isConnected = await Statics.isInternetConnected();

    if (pattern.length < 4) return [];
    if (isConnected) {
      debugPrint("CALLED HERE >>>>>>>>>>>>>>>>>>> SHARING");
      return Statics.getSoochiList(pattern, true, true);
    } else {
      return [];
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      // Invalid!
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
        await saveSoochiSharing();
      }
    } on Exception catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      print("error == > $error");
    } catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      print("error1 == > $error");
    }

    setState(() {
      _isLoading = false;
    });
  }

  saveSoochiSharing() async {
    var inputData = json.encode({
      "SoochiSharingID": 0,
      "PraantID": 1,
      "SoochiID": soochiId,
      "SwayamsevakID": (_swValue == "" || _swValue == null) ? null : _swValue,
      "SourceSoochiID": (_soochiValue == "" || _soochiValue == null) ? null : _soochiValue,
      "CanEdit": _canEdit,
      "ModifiedBy": Statics.userDetails["userID"]
    });

    var data = await Statics.saveSoochiSharing(inputData);
    print("data ==>  $data");

    if (data == "-1") {
      Statics.showToast(Statics.getLabel('SharingExits'));
    }
    setState(() {
      _sharingList = _getSharingList();
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    });
    _swController.text = "";
    _soochiController.text = "";
    _swValue = null;
    _soochiValue = null;
    _canEdit = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Statics.getLabel('searchSoochiScreenLabel'),
          style: TextStyle(fontSize: 24),
        ),
        actions: <Widget>[
          PopupMenuButton<MenuChoices>(
            onSelected: onMenuSelected,
            icon: Icon(FontAwesomeIcons.ellipsisV),
            itemBuilder: (BuildContext context) {
              return choices.map((MenuChoices choice) {
                return PopupMenuItem<MenuChoices>(
                  value: choice,
                  child: ListTile(leading: Icon(choice.icon), title: Text(choice.menuText!)),
                );
              }).toList();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: "btn3",
        tooltip: Statics.getLabel("ExportToExcel"),
        onPressed: _getCsv,
        child: Icon(Icons.download_sharp),
        backgroundColor: Colors.green,
      ),
      body: ModalProgressHUD(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(20),
              width: Statics.getDeviceSize(context).width,
              child: Form(
                key: _formKey,
                child: Column(children: <Widget>[
                  if (viewType != "ViewSharing")
                    Column(
                      children: [
                        Legend(legendString: 'AddSharing', fontsize: 18),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Container(
                              width: Statics.getDeviceSize(context).width * 0.75,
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
                                      ));
                                },
                                // textFieldConfiguration: TextFieldConfiguration(
                                //     controller: this._swController,
                                //     decoration: InputDecoration(
                                //         labelText: Statics.getLabel(
                                //             'searchSwayamsevakLabel'))),
                                suggestionsCallback: (pattern) {
                                  this._swValue = "";
                                  return populateSwayamSevak(pattern);
                                },
                                itemBuilder: (context, suggestion) {
                                  return ListTile(
                                    title: Text(suggestion.fullName ?? '--'),
                                    subtitle: Text(
                                      suggestion.daayitvaGeoUnitName ?? '--' + " - " + (suggestion.levelName ?? '--') + " - " + (suggestion.daayitvaName ?? '--'),
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  );
                                },
                                // validator: (value) {
                                //   if ((value.isEmpty ||
                                //           _swValue == null ||
                                //           _swValue.isEmpty) &&
                                //       (_soochiValue == null ||
                                //           _soochiValue.isEmpty)) {
                                //     return Statics.getLabel(
                                //         'MemberValidationMessage');
                                //   }
                                //   return null;
                                // },
                                // transitionBuilder:
                                //     (context, suggestionsBox, controller) {
                                //   return suggestionsBox;
                                // },
                                onSelected: (suggestion) {
                                  this._swController.text = suggestion.fullName ?? "";
                                  _swValue = suggestion.swayamSevakID.toString();
                                },
                              ),
                            ),
                            IconButton(
                                color: Colors.purple,
                                onPressed: () {
                                  setState(() {
                                    this._swController.text = "";
                                    _swValue = "";
                                  });
                                },
                                icon: Icon(Icons.cancel)),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Container(
                              width: Statics.getDeviceSize(context).width * 0.75,
                              child: TypeAheadField(
                                controller: _soochiController,
                                builder: (context, controller, focusNode) {
                                  return TextField(
                                      controller: controller,
                                      focusNode: focusNode,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        border: UnderlineInputBorder(),
                                        labelText: Statics.getLabel('searchSoochiScreenLabel'),
                                      ));
                                },
                                // textFieldConfiguration: TextFieldConfiguration(
                                //     controller: this._soochiController,
                                //     decoration: InputDecoration(
                                //         labelText: Statics.getLabel(
                                //             'searchSoochiScreenLabel'))),
                                suggestionsCallback: (pattern) {
                                  this._soochiValue = "";
                                  return populateSoochi(pattern);
                                },
                                itemBuilder: (context, suggestion) {
                                  return ListTile(
                                    title: Text(suggestion["SoochiName"] + (suggestion["SoochiMemberCount"] == null ? '' : (' (' + suggestion["SoochiMemberCount"].toString() + ')'))),
                                    subtitle: Wrap(
                                      children: [
                                        SizedBox(
                                          height: 5,
                                        ),
                                        Text(suggestion["OwnerSwayamsevakFullName"]),
                                        SizedBox(
                                          height: 5,
                                        ),
                                        Text(suggestion["Remark"]),
                                      ],
                                    ),
                                  );
                                },
                                // validator: (value) {
                                //   if ((value.isEmpty ||
                                //           _soochiValue == null ||
                                //           _soochiValue.isEmpty) &&
                                //       (_swValue == null || _swValue.isEmpty)) {
                                //     return Statics.getLabel(
                                //         'SoochiNameValidationMessage');
                                //   } else if (_soochiValue == soochiId) {
                                //     return Statics.getLabel(
                                //         'SameSoochiValidationMessage');
                                //   }
                                //   return null;
                                // },
                                // transitionBuilder:
                                //     (context, suggestionsBox, controller) {
                                //   return suggestionsBox;
                                // },
                                onSelected: (suggestion) {
                                  if (suggestion["SoochiID"].toString() == soochiId) {
                                    Statics.showErrorDialog(context, Statics.getLabel("SameSoochiValidationMessage"));
                                    this._soochiController.text = "";
                                    _soochiValue = null;
                                  } else {
                                    this._soochiController.text = suggestion["SoochiName"];
                                    _soochiValue = suggestion["SoochiID"].toString();
                                  }
                                },
                              ),
                            ),
                            IconButton(
                                color: Colors.purple,
                                onPressed: () {
                                  setState(() {
                                    this._soochiController.text = "";
                                    _soochiValue = "";
                                  });
                                },
                                icon: Icon(Icons.cancel)),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        CheckboxListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 0),
                            title: Text(Statics.getLabel('CanEdit'), style: TextStyle(fontSize: 15)),
                            checkColor: Colors.white,
                            activeColor: Colors.purple,
                            value: _canEdit,
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (value) {
                              setState(() {
                                _canEdit = value!;
                              });
                            }),
                        SizedBox(
                          height: 10,
                        ),
                        if (_isLoading)
                          CircularProgressIndicator()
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
                        SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  Legend(legendString: 'Sharedwith', fontsize: 18),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 0),
                    title: Text(Statics.getLabel('SelectAll'), style: TextStyle(fontSize: 15)),
                    checkColor: Colors.white,
                    activeColor: Colors.purple,
                    value: _isSelectAll,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) {
                      onSelectAll(value);
                    },
                  ),
                  if (_selectedSharings.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, size: 16, color: Theme.of(context).primaryColor),
                                const SizedBox(width: 6),
                                Text(
                                  '${_selectedSharings.length} ${Statics.getLabel("Selected")}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  FutureBuilder<List<dynamic>>(
                    future: _sharingList,
                    builder: (ctx, dataSnapshot) {
                      if (dataSnapshot.connectionState != ConnectionState.done) {
                        return Center(child: CircularProgressIndicator());
                      }
                      if (dataSnapshot.hasError) {
                        return Center(
                            child: Text(
                          Statics.getLabel('serverErrorTryAgain'),
                          style: TextStyle(color: Colors.red),
                        ));
                      }
                      final list = dataSnapshot.data ?? [];
                      if (_loadedSharings == null || _loadedSharings != list) {
                        _loadedSharings = list;
                      }
                      return list.isNotEmpty
                          ? Column(
                              children: list.map((sharing) {
                                final id = _getSharingId(sharing);
                                final isChecked = id != null && _selectedSharings.containsKey(id);
                                return SoochiSharingCard(
                                  sharing,
                                  onSaveDetails,
                                  onCheckCard,
                                  onUnCheckCard,
                                  viewType,
                                  isChecked,
                                );
                              }).toList(),
                            )
                          : Center(child: Text(Statics.getLabel('noDataFoundTryAnotherSearch')));
                    },
                  ),
                ]),
              ),
            ),
          ),
          inAsyncCall: _isfetingData),
    );
  }
}
