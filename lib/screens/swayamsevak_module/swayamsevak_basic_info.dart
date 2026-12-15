import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../../helpers/static_data.dart' as Statics;
import '../../models/response_model/dropdown_level_responsemodel.dart';
import '../../providers/bals.dart';
import '../../providers/swayamsevak_provider.dart';
import '../../utils/globals.dart';
import '../../utils/stable_geounit_class.dart';
import '../../widgets/contact_picker_button.dart';
import '../../widgets/legend.dart';

class SwayamsevakBasicInfo extends StatefulWidget {
  var swId;
  var onSaveSwDetails;
  final String viewType;
  final String? preFilledName;
  final String? preFilledMobile;
  final String? preFilledEmail;

  SwayamsevakBasicInfo({
    Key? key,
    required this.swId,
    required this.onSaveSwDetails,
    required this.viewType,
    this.preFilledName,
    this.preFilledMobile,
    this.preFilledEmail,
  }) : super(key: key);

  State<StatefulWidget> createState() {
    return new SwayamsevakBasicInfoState();
  }
}

class SwayamsevakBasicInfoState extends State<SwayamsevakBasicInfo> {
  final _homeGeoController = createGeoController(startLevel: GeoLevel.Bhaag);
  final _linkedGeoController = createGeoController(startLevel: GeoLevel.Bhaag);

  TextEditingController nameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController birthDateController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey();
  var _isLoading = false;

  bool _isfetingData = false;

  bool _isShaakhaaPresent = false;
  String? shaakhaaSelected;

  SwayamsevakBAL? swDetails;

  DateTime? _birthDate;

  bool _canUseApp = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => _dmData());
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) => initData());
  }

  _dmData() async {
    DropDownModel dm = await MyAppGlobals.getLevelLDB();

    userLevelId = dm.levelID;
    userGeoUnitId = dm.geoUnitID;
    ddm = dm;

    shaakhaaSelected = null;
    _isShaakhaaPresent = false;

    await _homeGeoController.initialize(dm);
    await _linkedGeoController.initialize(dm, fetchMode: GeoHierarchyFetchMode.shaakhaaOnly);
    setState(() {});
    initData();
  }

  Future<void> initData() async {
    int swID = int.parse(widget.swId.toString());

    // set pre-filled values first
    nameController.text = widget.preFilledName ?? '';
    mobileController.text = widget.preFilledMobile ?? '';
    emailController.text = widget.preFilledEmail ?? '';

    if (swID > 0) {
      if (widget.viewType != "JoinRss") getSwDetails(widget.swId);
    }

    if (!mounted) return;
    setState(() {
      // always have a non-null object, even for JoinRss / failed fetch
      swDetails ??= SwayamsevakBAL(swID, 1, "", "", "", "", null, "", null, "", null, "", false, false);
    });
  }

  // Future<void> initData() async {
  //
  //   int swID = int.parse(widget.swId.toString());
  //   if (swID > 0) {
  //     if (widget.viewType != "JoinRss") getSwDetails(widget.swId);
  //     // if (widget.viewType != "JoinRss") WidgetsBinding.instance.addPostFrameCallback((timeStamp) => getSwDetails(widget.swId));
  //   } else {
  //     if (!mounted) return;
  //     if (mounted)
  //       setState(() {
  //         swDetails = new SwayamsevakBAL(swID, 1, "", "", "", "", null, "", null, "", null, "", false, false);
  //       });
  //   }
  //   print("viewType ${widget.viewType} -- name ${widget.preFilledName} -- email ${widget.preFilledEmail} -- mobile ${widget.preFilledMobile}");
  //   // Initialize controllers with pre-filled data
  //   nameController = TextEditingController(text: widget.preFilledName ?? '');
  //   mobileController = TextEditingController(text: widget.preFilledMobile ?? '');
  //   emailController = TextEditingController(text: widget.preFilledEmail ?? '');
  //   setState(() {});
  //
  //   //await populateAllDropdowns(userLevelId!, dm);
  // }

  void getSwDetails(var theId) async {
    await Future.wait([_homeGeoController.loadHierarchyForUser(), _linkedGeoController.loadHierarchyForUser(fetchMode: GeoHierarchyFetchMode.shaakhaaOnly)]);
    if (mounted)
      setState(() {
        _isfetingData = true;
      });
    var data;
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        data = await SwayamsevakProvider().getSwayamSevakByID(theId.toString(), "BasicInfo");
        if (!mounted) return;
        if (mounted)
          setState(() {
            swDetails = data;
            if (swDetails != null) {
              nameController.text = (swDetails?.fullName ?? "").toString();
              mobileController.text = (swDetails?.mobileNumber ?? "").toString();
              emailController.text = (swDetails?.email ?? "").toString();

              _birthDate = ((swDetails?.birthDate != null && swDetails?.birthDate != "") ? (DateFormat('dd/MM/yyyy').parse(swDetails!.birthDate!.split(" ").first)) : null);
              birthDateController.text = ((swDetails?.birthDate != null && swDetails?.birthDate != "") ? DateFormat('dd/MM/yyyy').format(_birthDate!).toString() : '');

              _canUseApp = swDetails?.canUseApp ?? true;
            }
          });

        final _geoUnitID = swDetails?.linkedGeoUnitID == null ? null : swDetails?.linkedGeoUnitID.toString();

        if (_geoUnitID != null) {
          final _trail = await _homeGeoController.getTrailFromGeoUnitId(_geoUnitID);

          if (_trail != null) await _homeGeoController.setHierarchyFromTrail(trail: _trail);
        }

        shaakhaaSelected = swDetails?.linkedShaakhaaID == null ? null : swDetails?.linkedShaakhaaID.toString();

        if (shaakhaaSelected != null) {
          final _trail = await _linkedGeoController.getTrailFromGeoUnitId(shaakhaaSelected!);

          if (_trail != null) await _linkedGeoController.setHierarchyFromTrail(trail: _trail, fetchMode: GeoHierarchyFetchMode.shaakhaaOnly);
        }
      }
    } catch (e, st) {
      log("Erro >>>>>>>>>> $e", error: e, stackTrace: st);
    } finally {
      if (mounted)
        setState(() {
          _isfetingData = false;
        });
    }
  }

  _pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _birthDate == null ? DateTime.now() : _birthDate!,
      firstDate: DateTime((DateTime.now().year) - 150),
      lastDate: DateTime.now(),
      locale: const Locale('en', 'GB'),
    );

    if (date != null) {
      if (mounted)
        setState(() {
          _birthDate = date;
          birthDateController.text = DateFormat('dd/MM/yyyy').format(date);
        });
    }
  }

  Future<void> saveSwDetails() async {
    final name = nameController.text.trim();
    final mobile = mobileController.text.trim();
    final email = emailController.text.trim();
    var inputData = json.encode({
      "BasicInfo": {
        "SwayamsevakID": int.parse(widget.swId.toString()),
        "PraantID": 1,
        "FullName": name.isEmpty ? null : name,
        "MobileNumber": mobile.isEmpty ? null : mobile,
        "Email": email.isEmpty ? null : email,
        "BirthDateStr": (_birthDate != null ? DateFormat('dd-MM-yyyy').format(_birthDate!) : null),
        "LinkedGeoUnitID": _homeGeoController.deepestSelectedGeoUnitId ?? swDetails?.linkedGeoUnitID,
        "LinkedShaakhaaID": shaakhaaSelected, //_linkedGeoController.deepestSelectedLevelId != 1 ? null : _linkedGeoController.deepestSelectedGeoUnitId,
        "CanUseApp": _canUseApp,
      },
      "ModifiedBy": Statics.userDetails["userID"].toString()
    });
    print("Save Swayamsevak - $inputData");
    var data = await SwayamsevakProvider().saveSwayamsevakDetails(inputData);
    // var inputData = json.encode({
    //   "BasicInfo": {
    //     "SwayamsevakID": int.parse(widget.swId.toString()),
    //     "PraantID": 1,
    //     "FullName": swDetails?.fullName,
    //     "MobileNumber": swDetails?.mobileNumber,
    //     "Email": swDetails?.email,
    //     "BirthDateStr": (_birthDate != null ? DateFormat('dd-MM-yyyy').format(_birthDate!) : null),
    //     "LinkedGeoUnitID": _homeGeoController.deepestSelectedGeoUnitId ?? swDetails?.linkedGeoUnitID,
    //     "LinkedShaakhaaID": _linkedGeoController.deepestSelectedGeoUnitId ?? swDetails?.linkedShaakhaaID,
    //     "CanUseApp": _canUseApp,
    //   },
    //   "ModifiedBy": Statics.userDetails["userID"].toString()
    // });

    // print("Save Swayamsevak - " + inputData);
    // return;

    //  var data = await SwayamsevakProvider().saveSwayamsevakDetails(inputData);
    if (mounted)
      setState(() {
        if (data == '-11') {
          Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
        } else if (data == '-12') {
          Statics.showToast(Statics.getLabel('uniqueMobileNumberViolation'));
        } else {
          widget.swId = data;
          widget.onSaveSwDetails(widget.swId);
          Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        }
      });
    if (data != '-11' && data != '-12') getSwDetails(widget.swId);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) {
      // Invalid!
      return;
    }
    _formKey.currentState!.save();
    if (((_homeGeoController.deepestSelectedGeoUnitId ?? swDetails?.linkedGeoUnitID) == null) || (_homeGeoController.deepestSelectedLevelId ?? 0) > 3) {
      // Invalid!
      Statics.showMessageDialog(context, Statics.getLabel('SelectLinkedGeoUnit'));
      return;
    }
    if (((_homeGeoController.deepestSelectedGeoUnitId ?? swDetails?.linkedGeoUnitID) == null) || (_homeGeoController.deepestSelectedLevelId ?? 0) > 3) {
      // Invalid!
      Statics.showMessageDialog(context, Statics.getLabel('SelectLinkedGeoUnit'));
      return;
    }
    if (shaakhaaSelected == null && _isShaakhaaPresent && _linkedGeoController.deepestSelectedLevelId != 1) {
      // Invalid!
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(Statics.getLabel('AskConfirmation')),
          content: Text(Statics.getLabel('SelectLinkedShaakhaConfirmation')),
          actions: [
            TextButton(
              child: Text(Statics.getLabel('clear')),
              onPressed: () async {
                Navigator.of(ctx).pop();
                shaakhaaSelected = null;
                _isShaakhaaPresent = false;
                _linkedGeoController.loadHierarchyForUser(fetchMode: GeoHierarchyFetchMode.shaakhaaOnly);
              },
            ),
            TextButton(
              child: Text(Statics.getLabel('submitwithoutshakhaa')),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await saveSwDetails();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(Statics.getLabel('selectshakhaa'), style: TextStyle(color: Colors.white)),
              onPressed: () async {
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      );
      return;
    }
    if (mounted)
      setState(() {
        _isLoading = true;
      });
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        await saveSwDetails();
      }
    } on Exception catch (error) {
      var msg = error.toString();
      if (mounted) {
        if (msg != '') Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      } else
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    } catch (error) {
      print(error);
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      }
    }
    if (mounted) {
      if (mounted)
        setState(() {
          _isLoading = false;
        });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    birthDateController.dispose();

    _homeGeoController.dispose();
    _linkedGeoController.dispose();
    shaakhaaSelected = null;
    _isShaakhaaPresent = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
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
                    Legend(legendString: 'BasicInfo', fontsize: 18),
                    TextFormField(
                      textInputAction: TextInputAction.next,
                      controller: nameController,
                      decoration: _textFieldDecor(Statics.getLabel('FullName')),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value!.isEmpty) return (Statics.getLabel('FullNameValidationMessage'));
                        return null;
                      },
                      onSaved: (value) {
                        swDetails?.fullName = value!.trim();
                      },
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(children: [
                      Expanded(
                          child: TextFormField(
                        textInputAction: TextInputAction.next,
                        controller: mobileController,
                        decoration: _textFieldDecor(Statics.getLabel('Mobile')),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(10),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        maxLength: 10,
                        validator: (value) {
                          if (value!.isEmpty || value.trim().length < 10) {
                            return Statics.getLabel('MobileValidationMessage');
                          }
                          return null;
                        },
                        onSaved: (value) {
                          swDetails?.mobileNumber = value!.trim();
                        },
                      )),
                      const SizedBox(width: 10),
                      ContactPickerButton(
                        mobileController: mobileController,
                        nameController: nameController,
                        selectNameOrNumber: true,
                        allowBoth: true,
                      ),
                    ]),
                    SizedBox(
                      height: 10,
                    ),
                    /*TextFormField(
                      textInputAction: TextInputAction.next,
                      controller: emailController,
                      decoration: InputDecoration(labelText: Statics.getLabel('Email')),
                      keyboardType: TextInputType.emailAddress,
                      maxLength: 100,
                      validator: (value) {
                        if (value!.isNotEmpty) {
                          if (!value.contains('@')) return (Statics.getLabel('EmailValidationMessage'));
                        }
                        return null;
                      },
                      onSaved: (value) {
                        if (value!.isNotEmpty)
                          swDetails!.email = value.trim();
                        else
                          swDetails!.email = null;
                      },
                    ),
                    SizedBox(
                      height: 10,
                    ),*/
                    Row(
                      children: [
                        SizedBox(
                          width: Statics.getDeviceSize(context).width * 0.7,
                          child: TextFormField(
                            readOnly: true,
                            controller: birthDateController,
                            decoration: _textFieldDecor(Statics.getLabel('BirthDate')),
                            textInputAction: TextInputAction.next,
                            // controller: widget.viewType == 'JoinRss' ? emailController : _emailCntrl,
                            // maxLength: 100,
                            validator: (value) {
                              if (value == null || value.toString().trim().isEmpty || value.trim() == "") {
                                return (Statics.getLabel('DobValidationMessage'));
                              }
                              return null;
                            },
                            onSaved: (value) {
                              if (value!.isNotEmpty)
                                swDetails?.birthDate = value.trim();
                              else
                                swDetails?.birthDate = null;
                            },
                          ),
                        ),
                        IconButton(
                          color: Colors.purple,
                          icon: FaIcon(FontAwesomeIcons.solidCalendarAlt),
                          onPressed: _pickDate,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 40,
                    ),
                    _card(
                      header: Legend(legendString: 'LinkedGeoUnit', fontsize: 18),
                      onResetTap: _homeGeoController.loadHierarchyForUser,
                      body: _buildDropDownExpasion(controller: _homeGeoController),
                    ),
                    _card(
                      header: Legend(legendString: 'LinkedShaakhaa', fontsize: 18),
                      onResetTap: () {
                        setState(() {
                          shaakhaaSelected = null;
                          _isShaakhaaPresent = false;
                        });
                        _linkedGeoController.loadHierarchyForUser(fetchMode: GeoHierarchyFetchMode.shaakhaaOnly);
                      },
                      body: _buildDropDownExpasion(controller: _linkedGeoController, showShaakhaa: true),
                    ),
                    SizedBox(height: 12),
                    /*CheckboxListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 0),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(Statics.getLabel('CanUseApp'), style: TextStyle(fontSize: 15)),
                        checkColor: Colors.white,
                        activeColor: Colors.purple,
                        value: _canUseApp == null ? false : _canUseApp,
                        onChanged: (value) {
                          setState(() {
                            _canUseApp = value!;
                          });
                        }),*/
                    SizedBox(
                      height: 10,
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
        inAsyncCall: _isfetingData);
  }

  Widget _buildDropDownExpasion({required GeoHierarchyController controller, void Function(dynamic)? onDropdownChanged, bool showShaakhaa = false}) {
    if (controller.ctrlUserLevelId == 1) return SizedBox.shrink();

    return ChangeNotifierProvider.value(
      value: controller,
      child: Consumer<GeoHierarchyController>(
        builder: (_, ctrl, __) {
          return Column(
            children: (showShaakhaa ? ctrl.hierarchy : ctrl.hierarchy.where((e) => e.level != GeoLevel.Shaakhaa)).map((node) {
              // Show root unconditionally, or child levels only if they have items
              final isRoot = node.level == ctrl.hierarchy.first.level;
              if (!isRoot && !ctrl.hasItems(node.level)) {
                return const SizedBox.shrink();
              }

              return GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: GeoDropdownWidget(
                  level: node.level,
                  title: node.levelName,
                  controller: ctrl,
                  isRequired: !showShaakhaa,
                  onChanged: showShaakhaa
                      ? (p0) {
                          // shaakhaaSelected = _linkedGeoController.deepestSelectedLevelId != 1 ? null : _linkedGeoController.deepestSelectedGeoUnitId;
                          shaakhaaSelected = _linkedGeoController.getSelectedValue(GeoLevel.Shaakhaa);
                        }
                      : ![GeoLevel.Vasti, GeoLevel.Graam].contains(node.level)
                          ? null
                          : shaakhaaSelected != null
                              ? null
                              : (p0) async {
                                  _isShaakhaaPresent = await Statics.isShaakhaaPresent(_homeGeoController.deepestSelectedGeoUnitId);
                                  setState(() {});
                                  if (_isShaakhaaPresent) _linkedGeoController.setHierarchyFromGeoUnitId(geoUnitId: controller.deepestSelectedGeoUnitId, fetchMode: GeoHierarchyFetchMode.shaakhaaOnly);
                                },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _card({required Widget header, required Widget body, required void Function()? onResetTap}) {
    return Container(
      margin: EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            // decoration: BoxDecoration(border: Border(bottom: BorderSide(color: NC.dividerSoft, width: 1))),
            child: header,
          ),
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
                  onPressed: onResetTap,
                  child: Text(Statics.getLabel("clear"), style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(14),
            child: body,
          ),
        ],
      ),
    );
  }

  InputDecoration _textFieldDecor(String label, {bool isRequired = true}) {
    return InputDecoration(
      label: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: TextStyle(
                color: Colors.grey[700],
              ),
            ),
            if (isRequired)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
