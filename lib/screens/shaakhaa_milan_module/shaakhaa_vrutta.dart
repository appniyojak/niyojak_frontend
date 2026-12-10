import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:horizontal_data_table/horizontal_data_table.dart';
import 'package:intl/intl.dart';

import '../../helpers/database_helper.dart';
import '../../helpers/static_data.dart' as Statics;
import '../../providers/bals.dart';
import '../../widgets/legend.dart';
import 'edit_shaakhaa_vrutta.dart';

class ShaakhaaVrutta extends StatefulWidget {
  static const String routeName = '/shaakhaa-vrutta-screen';

  @override
  _ShaakhaaVruttaState createState() => _ShaakhaaVruttaState();
}

class _ShaakhaaVruttaState extends State<ShaakhaaVrutta> {
  Statics.ScreenArguments? args;
  final GlobalKey<FormState> _formKey = GlobalKey();
  var shaakhaaID;
  var viewType;
  List<Widget>? _headerRow;
  List<ShaakhaaVruttaBAL> lstShaakhaaVrutta = [];
  List<StaticMasterBAL?> _frequency = [];

  var vayogatCode = '', shaakhaaName = '';
  int? freqId;

  // List<String> lst1 = ['Bhaag', 'भाग/जिल्हा', 'Nagar', 'नगर/तालुका'];
  List<String> lst2 = [
    'Kaaryavaah',
    'कार्यवाह',
    'Saha-Kaaryavaah',
    'सह कार्यवाह',
    'Kaaryaalay Pramukh',
    'कार्यालय प्रमुख',
    'Mandal Samiti Sadasya',
    'मंडल समिती सदस्य',
    'App Sanyojak',
    'एप संयोजक',
    'सह कार्यालय प्रमुख',
    'शाखा कार्यवाह',
    'साप्ताहिक मिलन प्रमुख',
    'साप्ताहिक मिलन सह प्रमुख',
    'मासिक मिलन प्रमुख',
    'मासिक मिलन सह प्रमुख',
    'Baal Vidyaarthi Pramukh',
    'बाल विद्यार्थी प्रमुख',
    'बाल विद्यार्थी प्रमुख',
    'Mahaavidyaalayeen Vidyaarthi Pramukh',
    'महाविद्यालयीन प्रमुख',
    'महाविद्यालयीन प्रमुख',
    'Vyavasaayee Pramukh',
    'व्यवसायी प्रमुख',
    'व्यवसायी प्रमुख',
    'Vyavasaayee Saha-Pramukh',
    'व्यवसायी सह प्रमुख',
    'व्यवसायी सह प्रमुख'
  ];
  List<String> lst3 = [
    'Mukhya Shikshak',
    'मुख्य शिक्षक',
    'Kaaryavaah',
    'कार्यवाह',
    'Milan Pramukh',
    'मिलन प्रमुख',
    'Milan Saha-Pramukh',
    'मिलन सह प्रमुख',
    'सह कार्यालय प्रमुख',
    'शाखा कार्यवाह',
    'साप्ताहिक मिलन प्रमुख',
    'साप्ताहिक मिलन सह प्रमुख',
    'मासिक मिलन प्रमुख',
    'मासिक मिलन सह प्रमुख',
    'Baal Vidyaarthi Pramukh',
    'बाल विद्यार्थी प्रमुख',
    'बाल विद्यार्थी प्रमुख',
    'Mahaavidyaalayeen Vidyaarthi Pramukh',
    'महाविद्यालयीन प्रमुख',
    'महाविद्यालयीन प्रमुख',
    'Vyavasaayee Pramukh',
    'व्यवसायी प्रमुख',
    'व्यवसायी प्रमुख',
    'Vyavasaayee Saha-Pramukh',
    'व्यवसायी सह प्रमुख',
    'व्यवसायी सह प्रमुख'
  ];
  List<String> lst4 = [
    'Prachaarak',
    'प्रचारक',
    'Saha-Prachaarak',
    'सह प्रचारक',
    'सह कार्यालय प्रमुख',
    'शाखा कार्यवाह',
    'साप्ताहिक मिलन प्रमुख',
    'साप्ताहिक मिलन सह प्रमुख',
    'मासिक मिलन प्रमुख',
    'मासिक मिलन सह प्रमुख' 'Baal Vidyaarthi Pramukh',
    'बाल विद्यार्थी प्रमुख',
    'बाल विद्यार्थी प्रमुख',
    'Mahaavidyaalayeen Vidyaarthi Pramukh',
    'महाविद्यालयीन प्रमुख',
    'महाविद्यालयीन प्रमुख',
    'Vyavasaayee Pramukh',
    'व्यवसायी प्रमुख',
    'व्यवसायी प्रमुख',
    'Vyavasaayee Saha-Pramukh',
    'व्यवसायी सह प्रमुख',
    'व्यवसायी सह प्रमुख'
  ];

  bool _isFetchingData = false;

  var _isFirstCall = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => _initData());
  }

  _initData() async {
    final data3 = await Statics.getStaticLDB('ShaakhaaFrequency');
    setState(() {
      _frequency = data3;
    });
    await _getVruttaList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall == true) {
      args = ModalRoute.of(context)!.settings.arguments as Statics.ScreenArguments;
      shaakhaaID = args!.itemID;
      viewType = args!.viewType;

      // _getVruttaList();
      print("DaayitvaName -> ${Statics.userDetails['DaayitvaName']} == LevelName -> ${Statics.userDetails['LevelName']}");
    }
    _isFirstCall = false;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _getVruttaList() async {
    if (!mounted) return;
    setState(() {
      _isFetchingData = true;
      _headerRow = null;
      lstShaakhaaVrutta = [];
    });

    log(shaakhaaID.toString());
    var data = await Statics.getShaakhaaVruttaListForApp(context, shaakhaaID);

    log("data.length >>>> ${data?.length}");

    await populateShaakhaVayogat(shaakhaaID.toString());
    if (data != null && data.length > 0) {
      lstShaakhaaVrutta.addAll(data);
      data.forEach((e) => log(jsonEncode(e?.toJson())));
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${_frequency.isNotEmpty}");
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${lstShaakhaaVrutta[0].FrequencyID}");
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${freqId}");
      _frequency.forEach((e) => log(jsonEncode(e?.toJson())));
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID))}");
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${_frequency.any((e) => e?.code == "Monthly")}");
      log("_frequency and lstShaakhaaVrutta bool >>>>>> ${_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code == "Monthly")}");
      await getDetailsColumnsandRows(data);
    } else {
      if (!mounted) return;
      // setState(() {
      //   _detailscolumns = null;
      // });
    }
    if (!mounted) return;
    setState(() {
      _isFetchingData = false;
    });
  }

  Widget _shaakhaaVruttaFirstColumn(BuildContext context, int index) {
    final _data = lstShaakhaaVrutta[index];
    return Statics.createWidgetFromString(context,
        DateFormat('dd-MMM-yyyy').format(DateFormat("dd/MM/yyyy").parse(_data.vruttaDate!)) + (_data.isdraft == 1 ? " (${Statics.getLabel("DraftLabel")})" : ""), 100, 52, Alignment.centerLeft,
        isTotalRow: false);
  }

  Widget _shaakhaaVruttaOtherColumns(BuildContext context, int index) {
    var widgetArray = <Widget>[
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].shishuCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newshishuCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].baalVidyaarthiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newbaalVidyaarthiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].tarunVidyaarthiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newtarunVidyaarthiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].tarunVyavasaayeeCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newtarunVyavasaayeeCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].proudhaVyavasaayeeCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
      Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newproudhaVyavasaayeeCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false),
    ];
    if (_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code == "Monthly")) {
      widgetArray.add(Statics.createWidgetFromString(context, (lstShaakhaaVrutta[0].matruskatiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].newmatruskatiCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false));
    }

    widgetArray.add(Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].pravasiKaryakartaCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false));
    widgetArray.add(Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].anyaPravasiKaryakartaCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false));
    widgetArray.add(Statics.createWidgetFromString(context, (lstShaakhaaVrutta[index].abhyaagatCount ?? 0).toString(), 60, 52, Alignment.center, isTotalRow: false));

    if (_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code != "Monthly")) {
      if (vayogatCode == 'Proudh Vyavasaayee') {
        widgetArray.add(lstShaakhaaVrutta[index].isDoneDeepBreathing == true
            ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
            : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
      } else if (vayogatCode == "Baal") {
        widgetArray.add(lstShaakhaaVrutta[index].isDoneUrdhvapad == true
            ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
            : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
      } else {
        widgetArray.add(lstShaakhaaVrutta[index].isDoneDandaPrahaar == true
            ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
            : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
        widgetArray.add(lstShaakhaaVrutta[index].isDoneSooryaNamaskaar == true
            ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
            : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
        widgetArray.add(lstShaakhaaVrutta[index].isDoneSanchalanAbhyaas == true
            ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
            : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
      }

      widgetArray.add(lstShaakhaaVrutta[index].isDoneBoodhKatha == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));

      /*widgetArray.add((lstShaakhaaVrutta[index].SelectedBoudhikDaysId!=null &&lstShaakhaaVrutta[index].SelectedBoudhikDaysId!.isNotEmpty)?
    Statics.createWidgetFromIcon(context, Icons.check, 70, 52, Alignment.center, isTotalRow: false):
    Statics.createWidgetFromString(context, '-', 70, 52, Alignment.center, isTotalRow: false));

    widgetArray.add((lstShaakhaaVrutta[index].AnyaBoudhikDays!=null &&lstShaakhaaVrutta[index].AnyaBoudhikDays!.isNotEmpty)
        ?    Statics.createWidgetFromIcon(context, Icons.check, 70, 52, Alignment.center, isTotalRow: false)
        :Statics.createWidgetFromString(context, '-', 70, 52, Alignment.center, isTotalRow: false));*/

      widgetArray.add(lstShaakhaaVrutta[index].isDoneBoudhikDays == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(lstShaakhaaVrutta[index].isDoneSewaDays == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));

      widgetArray.add(lstShaakhaaVrutta[index].isDoneSaanghikGeet == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 80, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 80, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(lstShaakhaaVrutta[index].isDoneAmrutaVachan == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 70, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 70, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(lstShaakhaaVrutta[index].isDoneSubhaashit == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 60, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 60, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(lstShaakhaaVrutta[index].isOptionalShaaririk == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 100, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 100, 52, Alignment.center, isTotalRow: false));
      widgetArray.add(lstShaakhaaVrutta[index].isOptionalOther == true
          ? Statics.createWidgetFromIcon(context, Icons.check, 100, 52, Alignment.center, isTotalRow: false)
          : Statics.createWidgetFromString(context, '-', 100, 52, Alignment.center, isTotalRow: false));
    }
    /*if (

        // (lst1.contains(Statics.userDetails['LevelName']) &&
        // lst2.contains(Statics.userDetails['DaayitvaName'])) ||
        (Statics.userDetails['LevelName'] == 'Shaakhaa' || Statics.userDetails['LevelName'] == 'शाखा' && lst3.contains(Statics.userDetails['DaayitvaName'])) ||
            lst4.contains(Statics.userDetails['DaayitvaName'])) {*/
    widgetArray.add(Container(
        width: 70,
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.edit),
              iconSize: 20,
              color: Colors.purple,
              onPressed: () => _onEditVrutta(lstShaakhaaVrutta[index].shaakhaaVruttaID.toString(), lstShaakhaaVrutta[index].shaakhaaID.toString(),
                  DateFormat("dd/MM/yyyy").format(DateFormat("dd/MM/yyyy").parse(lstShaakhaaVrutta[index].vruttaDate.toString())).toString()),
            ),
          ],
        )));
    widgetArray.add(Container(
        width: 70,
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.delete),
              iconSize: 20,
              color: Colors.purple,
              onPressed: () => lstShaakhaaVrutta[index].isdraft == 1 ? _deleteDraft(lstShaakhaaVrutta[index].toJson()) : _onDeleteVrutta(lstShaakhaaVrutta[index].shaakhaaVruttaID.toString()),
            ),
          ],
        )));
    //}
    return Row(
      children: widgetArray,
    );
  }

  populateShaakhaVayogat(shaakhaaID) async {
    print("populateShaakhaVayogat : -- $shaakhaaID");
    var data = await Statics.getShaakhaaByID(shaakhaaID);
    var vayogatList = await Statics.getStaticLDB('ShaakhaaVayogat');
    if (data != null) {
      ShaakhaaMasterBAL shaakhaa = data;
      var vCode = vayogatList[vayogatList.indexWhere((e) => e.staticID == shaakhaa.vayogatID)].code;
      setState(() {
        vayogatCode = vCode!;
        freqId = data.frequencyID;
        shaakhaaName = shaakhaa.geoUnitName!;
      });
    }
  }

  getDetailsColumnsandRows(List<dynamic> dataList) async {
    List<Widget> headerRow = [];
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('date'), 100, 56, Alignment.centerLeft, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('Shishu'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewShishu'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('Baal'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewBaal'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColTV'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewTV'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColTVyav'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewTVyav'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColProudha'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewProudha'), 60, 56, Alignment.center, isTotalRow: false));

    if (_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code == "Monthly")) {
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColMatru'), 60, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColNewMatru'), 60, 56, Alignment.center, isTotalRow: false));
    }
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColPravasi'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColAnyaPravasi'), 60, 56, Alignment.center, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColAbhyaagat'), 60, 56, Alignment.center, isTotalRow: false));

    if (_frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code != "Monthly")) {
      if (vayogatCode == 'Proudh Vyavasaayee') {
        headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColDeepBreathing'), 80, 56, Alignment.centerLeft, isTotalRow: false));
      } else if (vayogatCode == "Baal") {
        headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColUrdhvapad'), 80, 56, Alignment.centerLeft, isTotalRow: false));
      } else {
        headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColDandaPrahaar'), 80, 56, Alignment.centerLeft, isTotalRow: false));
        headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColSooryaNamaskaar'), 80, 56, Alignment.centerLeft, isTotalRow: false));
        headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColSanchalanAbhyaas'), 80, 56, Alignment.centerLeft, isTotalRow: false));
      }

      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColBoodhKatha'), 80, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('BoudhikDays'), 80, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('SewaDays'), 80, 56, Alignment.center, isTotalRow: false));

      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('SaanghikGeet'), 80, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('AmrutaVachan'), 70, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('Subhaashit'), 60, 56, Alignment.center, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('OptionalShaaririkVishay'), 100, 56, Alignment.centerLeft, isTotalRow: false));
      headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('vruttaColOtherOptional'), 100, 56, Alignment.centerLeft, isTotalRow: false));
    }

    /* if ((
            // lst1.contains(Statics.userDetails['LevelName']) &&
            lst2.contains(Statics.userDetails['DaayitvaName'])) ||
        (Statics.userDetails['LevelName'] == 'Shaakhaa' || Statics.userDetails['LevelName'] == 'शाखा' && lst3.contains(Statics.userDetails['DaayitvaName'])) ||
        lst4.contains(Statics.userDetails['DaayitvaName']))
    if (![2, 3].contains(userLevelId))*/
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('Edit'), 70, 56, Alignment.centerLeft, isTotalRow: false));
    headerRow.add(Statics.createWidgetFromString(context, Statics.getLabel('Delete'), 70, 56, Alignment.centerLeft, isTotalRow: false));

    if (!mounted) return;
    setState(() {
      _headerRow = headerRow;
    });
  }

  void _onEditVrutta(vruttaID, shaakhaaid, vruttadate) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => EditShaakhaaVrutta(
                  shaakhaaID: shaakhaaid.toString(),
                  vruttaID: vruttaID,
                  onSaveDetails: _getVruttaList,
                  viewType: "EditVrutta",
                  vruttadate: vruttadate,
                )));
  }

  Future<void> _deleteDraft(Map<String, dynamic> row, {bool isnew = false}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Statics.getLabel('deletedrafttitle')),
        content: Text(Statics.getLabel('deletedraftsubtitle')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(Statics.getLabel('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(Statics.getLabel('Delete'))),
        ],
      ),
    );
    if (confirmed != true) return;

    await DatabaseHelper.deleteOne(
      tableName: 'VruttaDraftMaster',
      keyColumns: ['UniqueKey'],
      keyValues: [row['UniqueKey']],
    );
    await _initData();
  }

  void _onDeleteVrutta(vruttaID) async {
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('noInternetNoDelete'));
      } else {
        var inputData = json.encode({"ShaakhaaVruttaID": vruttaID, "ModifiedBy": int.tryParse(Statics.userDetails['userID']) ?? null});
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(Statics.getLabel('AskConfirmation')),
            content: Text(Statics.getLabel('AreyouSureYouWantToDeleteVrutta')),
            actions: <Widget>[
              MaterialButton(
                child: Text(Statics.getLabel('ConfirmationYes')),
                onPressed: () async {
                  var data = await Statics.deleteShaakhaaVrutta(inputData);
                  if (data == "Shaakhaa Vrutta Deleted Successfully ") {
                    Statics.showToast(Statics.getLabel('ShaakhaaVruttaDeletedSuccessfully'));

                    _getVruttaList();
                  } else
                    Statics.showToast(Statics.getLabel('CouldnotDeleteVrutta'));

                  Navigator.of(ctx).pop();
                },
              ),
              MaterialButton(
                child: Text(Statics.getLabel('ConfirmationNo')),
                onPressed: () {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Statics.getLabel('Vrutta'),
          style: TextStyle(fontSize: 24),
        ),
        actions: <Widget>[
          /*if ((
                  // lst1.contains(Statics.userDetails['LevelName']) &&
                  lst2.contains(Statics.userDetails['DaayitvaName'])) ||
              (Statics.userDetails['LevelName'] == 'Shaakhaa' || Statics.userDetails['LevelName'] == 'शाखा' && lst3.contains(Statics.userDetails['DaayitvaName'])) ||
              lst4.contains(Statics.userDetails['DaayitvaName']))
          if (![1, 2, 3].contains(userLevelId))*/
          IconButton(
            padding: EdgeInsets.all(8),
            icon: const Icon(Icons.add),
            onPressed: () => _onEditVrutta("0", shaakhaaID, null),
          ),
        ],
      ),
      body: Container(
        padding: EdgeInsets.all(20),
        width: Statics.getDeviceSize(context).width,
        child: Column(
          children: <Widget>[
            Legend(legendString: 'VruttaDetails', extraString: shaakhaaName, fontsize: 18),
            SizedBox(height: 10),
            Expanded(
              child: _isFetchingData == true
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : _headerRow != null
                      ? HorizontalDataTable(
                          leftHandSideColumnWidth: 100,
                          rightHandSideColumnWidth: _frequency.any((e) => e?.staticID == (freqId ?? lstShaakhaaVrutta[0].FrequencyID) && e?.code == "Monthly")
                              ? 1040
                              : (vayogatCode == 'Proudh Vyavasaayee' || vayogatCode == "Baal")
                                  ? 1660
                                  : 1820,
                          isFixedHeader: true,
                          headerWidgets: _headerRow,
                          leftSideItemBuilder: _shaakhaaVruttaFirstColumn,
                          rightSideItemBuilder: _shaakhaaVruttaOtherColumns,
                          itemCount: (lstShaakhaaVrutta == null ? 0 : lstShaakhaaVrutta.length),
                          rowSeparatorWidget: const Divider(
                            color: Colors.black54,
                            height: 1.0,
                            thickness: 0.0,
                          ),
                          leftHandSideColBackgroundColor: Color(0xFFFFFFFF),
                          rightHandSideColBackgroundColor: Color(0xFFFFFFFF),
                        )
                      : Center(
                          child: Text(
                            Statics.getLabel('NoDataFound'),
                            style: TextStyle(fontWeight: FontWeight.normal),
                          ),
                        ),
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }
}
