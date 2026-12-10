import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/new_search_swayamsevak_model.dart';
import '../providers/bals.dart';
import '../widgets/event_member_card.dart';
import '../widgets/legend.dart';
import 'swayamsevak_module/edit_module/edit_swayamsevak_soochi.dart';

class EventMembers extends StatefulWidget {
  static const String routeName = '/event-members-screen';

  @override
  _EventMembersState createState() => _EventMembersState();
}

class _EventMembersState extends State<EventMembers> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _dialogFormKey = GlobalKey<FormState>();

  Statics.ScreenArguments? args;
  var eventID;
  var viewType;
  bool isSharing = false;
  Future<List<dynamic>>? _memberList;
  List<MenuChoices> choices = [];
  List<String> strEmail = [];
  List<String> strMobile = [];
  List<String> selectedSwayamsevakIDs = [];

  bool _isSelectAll = false;

  final TextEditingController _msgController = TextEditingController();

  TextEditingController _swController = TextEditingController();
  String? _swValue = "";
  final List<SwayamsevakNewData> _stagedMembers = [];

  TextEditingController _soochiController = TextEditingController();
  String? _soochiValue = "";

  var _isLoading = false;
  var _isFirstCall = true;
  bool _isfetingData = false;
  List<dynamic>? _loadedMembers;

  @override
  void initState() {
    super.initState();
    populateChoice();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall == true) {
      args = ModalRoute.of(context)!.settings.arguments as Statics.ScreenArguments;
      eventID = args!.itemID;
      viewType = args!.viewType;
      if (viewType == "AddApekshitList" || viewType == "ViewApekshitList")
        isSharing = false;
      else
        isSharing = true;

      _memberList = _getMembersList();
    }
    _isFirstCall = false;
  }

  @override
  void dispose() {
    super.dispose();
    _swController.dispose();
    _soochiController.dispose();
    _msgController.dispose();
  }

  void populateChoice() {
    setState(() {
      choices = [new MenuChoices("SendMail", Icons.mail, Statics.getLabel('SendMail')), new MenuChoices("SendSMS", Icons.sms, Statics.getLabel('SendSMS'))];
    });
  }

  void onSaveDetails() {
    setState(() {
      strEmail.clear();
      strMobile.clear();
      selectedSwayamsevakIDs.clear();
      _isSelectAll = false;
      _memberList = _getMembersList();
    });
  }

  void _showSendNotificationDialog() {
    bool _isSending = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Row(
                children: [
                  Icon(Icons.notifications_active, color: Theme.of(context).primaryColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('SendNotification', returnKey: true),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Form(
                key: _dialogFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${Statics.getLabel("SelectedMembers")}: ${selectedSwayamsevakIDs.length}",
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: _msgController,
                      maxLength: 200,
                      maxLines: 4,
                      minLines: 2,
                      enabled: !_isSending,
                      decoration: InputDecoration(
                        labelText: Statics.getLabel('MessageOnly'),
                        hintText: Statics.getLabel('MessageOnlyHint'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return Statics.getLabel('enterMessageValidation');
                        }
                        if (value.trim().characters.length > 200) {
                          return Statics.getLabel('enterMessageValidation200');
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: _isSending
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: Text(
                    Statics.getLabel('Cancel', returnKey: true),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isSending
                      ? null
                      : () async {
                          if (!_dialogFormKey.currentState!.validate()) {
                            return;
                          }
                          final messageText = _msgController.text.trim();
                          setDialogState(() {
                            _isSending = true;
                          });

                          final modifiedBy = int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0") ?? 0;
                          final swIDs = selectedSwayamsevakIDs.join(',');
                          final parsedEventID = int.tryParse(eventID?.toString() ?? "0") ?? 0;

                          final result = await Statics.sendEventNotiToSwayamsevak(
                            modifiedBy: modifiedBy,
                            swayamsevakids: swIDs,
                            text: messageText,
                            eventID: parsedEventID,
                          );

                          setDialogState(() {
                            _isSending = false;
                          });

                          Navigator.pop(dialogContext);

                          if (result.success) {
                            Statics.showToast(Statics.getLabel("notificationSuccess"));
                          } else {
                            Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
                          }
                        },
                  child: _isSending
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          Statics.getLabel('Send', returnKey: true),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void onCheckCard(var emailID, var mobileNum, [var swayamsevakID]) {
    setState(() {
      if (emailID != null && !strEmail.contains(emailID)) {
        strEmail.add(emailID);
      }
      if (mobileNum != null && !strMobile.contains(mobileNum)) {
        strMobile.add(mobileNum);
      }
      if (swayamsevakID != null) {
        final idStr = swayamsevakID.toString();
        if (idStr.isNotEmpty && idStr != "0" && !selectedSwayamsevakIDs.contains(idStr)) {
          selectedSwayamsevakIDs.add(idStr);
        }
      }
    });
  }

  void onUnCheckCard(var emailID, var mobileNum, [var swayamsevakID]) {
    setState(() {
      if (emailID != null && strEmail.contains(emailID)) {
        strEmail.remove(emailID);
      }
      if (mobileNum != null && strMobile.contains(mobileNum)) {
        strMobile.remove(mobileNum);
      }
      if (swayamsevakID != null) {
        final idStr = swayamsevakID.toString();
        selectedSwayamsevakIDs.remove(idStr);
      }
    });
  }

  void onSelectAll(value) {
    _memberList!.then((dataList) {
      setState(() {
        _isSelectAll = value ?? false;
        if (value == true) {
          for (var data in dataList) {
            final email = data["Email"];
            final mobile = data["MobileNumber"];
            final swID = data["SwayamsevakID"]?.toString();
            if (email != null && !strEmail.contains(email)) {
              strEmail.add(email);
            }
            if (mobile != null && !strMobile.contains(mobile)) {
              strMobile.add(mobile);
            }
            if (swID != null && swID.isNotEmpty && swID != "0" && !selectedSwayamsevakIDs.contains(swID)) {
              selectedSwayamsevakIDs.add(swID);
            }
          }
        } else {
          strEmail.clear();
          strMobile.clear();
          selectedSwayamsevakIDs.clear();
        }
      });
    });
  }

  void onMenuSelected(MenuChoices choice) async {
    if (choice.menuType == "SendMail") {
      if (strEmail.length == 0) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      UrlLauncher.launch("mailto:" + strEmail.join(','));
    } else if (choice.menuType == "SendSMS") {
      if (strMobile.length == 0) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      UrlLauncher.launch("sms:" + strMobile.join(','));
    } else if (choice.menuType == "SendNotification") {
      if (selectedSwayamsevakIDs.isEmpty) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      _showSendNotificationDialog();
    } else if (choice.menuType == "AddinSoochi") {
      if (selectedSwayamsevakIDs.isEmpty) {
        Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
        return;
      }
      Navigator.of(context).pushNamed(
        EditSwayamsevakSoochiInfo.routeName,
        arguments: Statics.ScreenArgumentsForSoochi(
          selectedSwayamsevakIDs.join(','),
          'addinSoochi',
        ),
      );
    }
  }

  Future<List<dynamic>> _getMembersList() async {
    bool isConnected = await Statics.isInternetConnected();
    if (isConnected) {
      final list = await Statics.getEventMembers(eventID, null, isSharing == true ? "Sharing" : "Apekshit");
      _loadedMembers = list;
      return list;
    } else {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return [];
    }
  }

  Future<void> _getCsv() async {
    List<dynamic> dataList;
    if (_loadedMembers != null && _loadedMembers!.isNotEmpty) {
      dataList = _loadedMembers!;
    } else {
      setState(() {
        _isfetingData = true;
      });
      dataList = await _getMembersList();
      if (mounted) {
        setState(() {
          _isfetingData = false;
        });
      }
    }

    if (dataList.isEmpty) {
      Statics.showToast(Statics.getLabel('noDataFoundTryAnotherSearch'));
      return;
    }

    final bool selectedOnly = selectedSwayamsevakIDs.isNotEmpty;
    final List<dynamic> exportList = selectedOnly
        ? dataList.where((d) {
            final swId = d["SwayamsevakID"]?.toString();
            return swId != null && selectedSwayamsevakIDs.contains(swId);
          }).toList()
        : dataList;

    final total = exportList.length;
    if (total == 0) {
      Statics.showToast(Statics.getLabel('noDataFoundTryAnotherSearch'));
      return;
    }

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
      final List<List<dynamic>> rows = [
        ["Full Name", "Mobile Number", "E-mail"],
      ];
      for (final data in exportList) {
        rows.add([
          (data["SwayamsevakName"] ?? data["SwayamsevakFullName"] ?? "").toString(),
          (data["MobileNumber"] ?? "").toString(),
          (data["Email"] ?? "").toString(),
        ]);
      }
      if (rows.length > 1) {
        final prefix = isSharing ? "EventSharingMembersList_" : "EventApekshitMembersList_";
        await Statics.convertToCsv(rows, prefix + DateFormat('ddMMyyyyHHmmss').format(DateTime.now()), context);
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

    if (pattern.length < 2) return [];
    if (isConnected) {
      debugPrint("CALLED HERE >>>>>>>>>>>>>>>>>>>");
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
    if (_stagedMembers.isEmpty && (_swValue == null || _swValue!.isEmpty) && (_soochiValue == null || _soochiValue!.isEmpty)) {
      Statics.showToast(Statics.getLabel('MemberValidationMessage'));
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
        await saveEventMembers();
      }
    } catch (error, stack) {
      log(error.toString());
      log(stack.toString());
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    }

    setState(() {
      _isLoading = false;
    });
  }

  saveEventMembers() async {
    int successCount = 0;
    int duplicateCount = 0;

    // 1. Save all staged members if any
    if (_stagedMembers.isNotEmpty) {
      for (final member in _stagedMembers) {
        var inputData = json.encode({
          "PraantID": 1,
          "EventID": int.parse(eventID.toString()),
          "SwayamsevakID": member.swayamSevakID,
          "SoochiID": null,
          "ApekshitOrSharing": isSharing == true ? "Sharing" : "Apekshit",
          "ModifiedBy": Statics.userDetails["userID"]
        });

        var data = await Statics.saveEventMembers(inputData);
        if (data == "-1") {
          duplicateCount++;
        } else {
          successCount++;
        }
      }
    } else if (_swValue != null && _swValue!.isNotEmpty) {
      // Fallback if single member selected
      var inputData = json.encode({
        "PraantID": 1,
        "EventID": int.parse(eventID.toString()),
        "SwayamsevakID": _swValue,
        "SoochiID": null,
        "ApekshitOrSharing": isSharing == true ? "Sharing" : "Apekshit",
        "ModifiedBy": Statics.userDetails["userID"]
      });

      var data = await Statics.saveEventMembers(inputData);
      if (data == "-1") {
        duplicateCount++;
      } else {
        successCount++;
      }
    }

    // 2. Save Soochi if selected
    if (_soochiValue != null && _soochiValue!.isNotEmpty) {
      var inputData = json.encode({
        "PraantID": 1,
        "EventID": int.parse(eventID.toString()),
        "SwayamsevakID": null,
        "SoochiID": _soochiValue,
        "ApekshitOrSharing": isSharing == true ? "Sharing" : "Apekshit",
        "ModifiedBy": Statics.userDetails["userID"]
      });

      var data = await Statics.saveEventMembers(inputData);
      if (data == "-1") {
        duplicateCount++;
      } else {
        successCount++;
      }
    }

    if (successCount > 0) {
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      setState(() {
        _memberList = _getMembersList();
      });
    } else if (duplicateCount > 0) {
      Statics.showToast(Statics.getLabel('MemberExits'));
    }

    setState(() {
      _stagedMembers.clear();
      _swController.text = "";
      _swValue = "";
      _soochiController.text = "";
      _soochiValue = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          (isSharing ? Statics.getLabel('SharingList') : Statics.getLabel('ApekshitList')),
          style: TextStyle(fontSize: 24),
        ),
        actions: <Widget>[
          if (selectedSwayamsevakIDs.isNotEmpty)
            PopupMenuButton<MenuChoices>(
              onSelected: onMenuSelected,
              icon: Icon(FontAwesomeIcons.ellipsisV),
              itemBuilder: (BuildContext context) {
                List<MenuChoices> menuList = [
                  new MenuChoices("SendMail", Icons.mail, Statics.getLabel('SendMail')),
                  new MenuChoices("SendSMS", Icons.sms, Statics.getLabel('SendSMS')),
                  new MenuChoices(
                    "SendNotification",
                    Icons.notifications,
                    Statics.getLabel('SendNotification', returnKey: true),
                  ),
                  new MenuChoices(
                    "AddinSoochi",
                    Icons.list,
                    Statics.getLabel('addinSoochi'),
                  ),
                ];
                return menuList.map((MenuChoices choice) {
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
        heroTag: "btn3",
        tooltip: Statics.getLabel("ExportToExcel"),
        onPressed: _getCsv,
        child: Icon(Icons.download_sharp),
        backgroundColor: Colors.green,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _isfetingData,
        child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(20),
          width: Statics.getDeviceSize(context).width,
          child: Form(
            key: _formKey,
            child: Column(children: <Widget>[
              if (viewType != "ViewApekshitList" && viewType != "ViewSharingList")
                Column(
                  children: [
                    Legend(legendString: 'AddMembers', fontsize: 18),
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
                                    labelText: Statics.getLabel('MemberName'),
                                  ));
                            },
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
                                      (Statics.getLabel(suggestion.levelName ?? "--", returnKey: true)) + "-",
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
                            onSelected: (suggestion) {
                              if (_stagedMembers.any((m) => m.swayamSevakID == suggestion.swayamSevakID)) {
                                Statics.showToast(Statics.getLabel('MemberExits'));
                              } else {
                                setState(() {
                                  _stagedMembers.add(suggestion);
                                });
                              }
                              _swController.text = "";
                              _swValue = "";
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
                    if (_stagedMembers.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: _stagedMembers.map((member) {
                              return Chip(
                                backgroundColor: const Color(0xFFF1EEF6),
                                label: Text(
                                  member.fullName ?? "--",
                                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                                ),
                                deleteIcon: const Icon(Icons.close, size: 16, color: Colors.purple),
                                onDeleted: () {
                                  setState(() {
                                    _stagedMembers.removeWhere((m) => m.swayamSevakID == member.swayamSevakID);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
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
                            //   }
                            //   return null;
                            // },
                            // transitionBuilder:
                            //     (context, suggestionsBox, controller) {
                            //   return suggestionsBox;
                            // },
                            onSelected: (suggestion) {
                              this._soochiController.text = suggestion["SoochiName"];
                              _soochiValue = suggestion["SoochiID"].toString();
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
              Legend(legendString: isSharing == true ? 'SharingList' : 'ApekshitList', fontsize: 18),
              CheckboxListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 0),
                title: Text(Statics.getLabel('SelectAll'), style: TextStyle(fontSize: 15)),
                checkColor: Colors.white,
                activeColor: Colors.purple,
                value: _isSelectAll,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (value) {
                  setState(() {
                    _isSelectAll = value!;
                    onSelectAll(value);
                  });
                },
              ),
              FutureBuilder<List<dynamic>>(
                future: _memberList,
                builder: (ctx, dataSnapshot) {
                  //print(dataSnapshot.connectionState.toString());
                  //print(dataSnapshot.hasData.toString());
                  //print(_isSearching.toString());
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
                  return dataSnapshot.hasData && dataSnapshot.data!.length > 0
                      ? Column(
                          children: dataSnapshot.data!.map((members) {
                            final isChecked = _isSelectAll || (members["SwayamsevakID"] != null && selectedSwayamsevakIDs.contains(members["SwayamsevakID"].toString()));
                            return EventMembersCard(
                              members,
                              onSaveDetails,
                              onCheckCard,
                              onUnCheckCard,
                              viewType,
                              isSharing,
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
      ),
    );
  }
}
