import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/static_data.dart' as Statics;
import '../providers/bals.dart';
import '../utils/user_session.dart';
import '../widgets/app_drawer.dart';
import '../widgets/legend.dart';
import 'home_screen/home_screen.dart';

class ProfileSettings extends StatefulWidget {
  static const String routeName = '/profile-settings';

  @override
  _ProfileSettingsState createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  final GlobalKey<FormState> _formKey = GlobalKey();

  StaticMasterBAL? _prfrdLangvalue = null;
  int? _selprfrdLangvalue = null;
  String? _selprfrdLangCode = "";
  var _isLoading = false;
  var _isChanged = false;

  List<StaticMasterBAL>? _prfrdLang;

  String _otpUser = '';

  @override
  void initState() {
    super.initState();
    populateDropdown();
  }

  void populateDropdown() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    _otpUser = pref.getString("otpuser") ?? '';
    print("_otpUser $_otpUser");
    var data = await Statics.getStaticLDB("PreferredLanguage");
    setState(() {
      _prfrdLang = data;
      populateDetails();
    });
  }

  void populateDetails() async {
    final currentLang = Statics.userDetails["languagePreference"]?.toString() ?? "Marathi";
    final idx = _prfrdLang?.indexWhere((p) => p.code?.toLowerCase() == currentLang.toLowerCase() && p.entityType == "PreferredLanguage") ?? -1;
    setState(() {
      if (idx != -1) {
        _prfrdLangvalue = _prfrdLang![idx];
        _selprfrdLangvalue = _prfrdLangvalue?.staticID;
        _selprfrdLangCode = _prfrdLangvalue?.code;
      } else if (_prfrdLang != null && _prfrdLang!.isNotEmpty) {
        _prfrdLangvalue = _prfrdLang!.first;
        _selprfrdLangvalue = _prfrdLangvalue?.staticID;
        _selprfrdLangCode = _prfrdLangvalue?.code;
      }
    });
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
      await saveProfileDetails();
    } on Exception catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    } catch (error) {
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    }

    setState(() {
      _isLoading = false;
      _isChanged = true;
    });
  }

  saveProfileDetails() async {
    var data = await Statics.updateProfileData("PreferredLanguageID", _selprfrdLangvalue.toString(), _selprfrdLangCode ?? "");
    if (data == "Cannot Update Settings") {
      Statics.showToast(data);
    } else {
      if (_selprfrdLangCode != null && _selprfrdLangCode!.isNotEmpty) {
        SharedPreferences pref = await SharedPreferences.getInstance();
        await pref.setString("languagePreference", _selprfrdLangCode!);
        Statics.userDetails['languagePreference'] = _selprfrdLangCode!;
        Statics.userDetails['PreferredLanguageCode'] = _selprfrdLangCode!;
        Statics.userDetails['PreferredLanguageID'] = _selprfrdLangvalue;
        UserSession.instance.setLanguage(_selprfrdLangCode!, _selprfrdLangvalue);
      }
      setState(() {
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      });
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (Navigator.of(context).canPop()) {
          print("sdjhs:--- ${Navigator.of(context).canPop()} ____________ $_isChanged");
          Navigator.of(context).pop(_isChanged);
        } else {
          Navigator.popAndPushNamed(context, HomeScreen.routeName, result: _isChanged);
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Statics.getLabel('ChangeLanguage'),
            style: TextStyle(fontSize: 24),
          ),
        ),
        drawer: _otpUser == "true" ? null : AppDrawer(),
        body: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(20),
            width: Statics.getDeviceSize(context).width,
            child: Form(
              key: _formKey,
              child: Column(
                children: <Widget>[
                  AnimatedBuilder(
                    animation: UserSession.instance,
                    builder: (context, _) {
                      final session = UserSession.instance;
                      final displayName = session.isLoaded ? session.fullName : (Statics.userDetails['FullName']?.toString() ?? '');
                      final displayGeoUnit = session.isLoaded ? session.daayitvaGeoUnitName : (Statics.userDetails['DaayitvaGeoUnitName']?.toString() ?? '');
                      final displayLevel = session.isLoaded ? session.levelName : (Statics.userDetails['LevelName']?.toString() ?? '');
                      final displayDaayitva = session.isLoaded ? session.daayitvaName : (Statics.userDetails['DaayitvaName']?.toString() ?? '');
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Legend(legendString: 'PersonalDetails'),
                          Text(displayName, style: TextStyle(fontSize: 24)),
                          RichText(
                              text: TextSpan(children: [
                            TextSpan(text: displayGeoUnit, style: const TextStyle(color: Colors.black, fontSize: 18)),
                            TextSpan(text: " " + displayLevel + " ", style: const TextStyle(color: Colors.black, fontSize: 18)),
                            TextSpan(text: displayDaayitva, style: const TextStyle(color: Colors.black, fontSize: 18)),
                          ])),
                          /* Wrap(
                            spacing: 5,
                            children: [
                              Text(
                                displayGeoUnit,
                                style: TextStyle(fontSize: 18),
                              ),
                              Text(
                                displayLevel,
                                style: TextStyle(fontSize: 18),
                              ),
                              Text(
                                displayDaayitva,
                                style: TextStyle(fontSize: 18),
                              ),
                            ],
                          ),*/
                          SizedBox(height: 10),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 10),
                  Legend(legendString: 'ChangeLanguage'),
                  if (_prfrdLang != null)
                    DropdownButtonFormField<StaticMasterBAL>(
                      decoration: InputDecoration(labelText: Statics.getLabel('SelectPreferredLanguage')),
                      isExpanded: true,
                      value: _prfrdLangvalue == null ? null : _prfrdLangvalue,
                      items: _prfrdLang!.map((bg) => DropdownMenuItem(value: bg, child: Text(bg.localizedCodeForDisplay))).toList(),
                      onChanged: (value) {
                        setState(() {
                          _prfrdLangvalue = value;
                          _selprfrdLangvalue = value?.staticID;
                          _selprfrdLangCode = value?.code;
                        });
                      },
                      validator: (value) {
                        if (value == null) return Statics.getLabel('PreferredLanguageValidationMessage');

                        return null;
                      },
                      onSaved: (value) {
                        if (value != null) {
                          _selprfrdLangvalue = value.staticID;
                          _selprfrdLangCode = value.code!;
                        } else {
                          _selprfrdLangvalue = _selprfrdLangCode = null;
                        }
                      },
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
