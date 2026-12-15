import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:niyojak_prod/screens/search_swayamsevak_transfer.dart';
import 'package:provider/provider.dart';

import '../../helpers/static_data.dart' as Statics;
import '../../providers/bals.dart';
import '../../utils/stable_geounit_class.dart';

class SwayamsevakTransferDetails extends StatefulWidget {
  final dynamic swayamsevakTransferID;
  final dynamic swayamsevakID;
  final dynamic onSaveDetails;
  final dynamic viewType;

  const SwayamsevakTransferDetails({
    Key? key,
    this.swayamsevakTransferID,
    this.swayamsevakID,
    this.onSaveDetails,
    this.viewType,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => SwayamsevakTransferDetailState();
}

class SwayamsevakTransferDetailState extends State<SwayamsevakTransferDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _remarkCtrl = TextEditingController();
  final GeoHierarchyController _geoController = createGeoController(startLevel: GeoLevel.Bhaag);

  bool _isLoading = false;
  List<StaticMasterBAL>? _statusList;
  SwayamsevakTransferBAL? _swayamsevakTransfer;
  String? _statusValue;

  Future<SwayamsevakTransferBAL?>? _transferRecord;

  int? _lSwayamsevakTransferID;
  int? _lSwayamsevakID;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => _initData());
  }

  _initData() async {
    _lSwayamsevakTransferID = int.tryParse(widget.swayamsevakTransferID?.toString() ?? '');
    _lSwayamsevakID = int.tryParse(widget.swayamsevakID?.toString() ?? '');
    _transferRecord = _getTransferRecord(_lSwayamsevakTransferID, _lSwayamsevakID);
    setState(() {});
  }

  @override
  void dispose() {
    _remarkCtrl.dispose();
    _geoController.dispose();
    super.dispose();
  }

  Future<SwayamsevakTransferBAL?> _getTransferRecord(int? theId, int? swId) async {
    final data = await Statics.getSwayamsevakTransferByID(
      (theId == null || theId == 0) ? '0' : theId.toString(),
      (swId == null || swId == 0) ? '0' : swId.toString(),
    );

    if (data is! SwayamsevakTransferBAL) {
      _swayamsevakTransfer = null;
      return null;
    }

    _swayamsevakTransfer = data;
    _statusList = await Statics.getStaticLDB('SwayamsevakTransferStatus');
    _statusValue = data.statusID?.toString();
    _remarkCtrl.text = data.remark ?? '';

    final initialGeoId = data.destinationLinkedGeoUnitID ?? data.graamID ?? data.mandalID ?? data.nagarID ?? data.destinationBhaagID;
    // final initialGeoId = _resolveInitialGeoUnitId(data);
    // GeoHierarchyTrail? _trail;
    log("Printing the initialGeoId >>>>>>>>>> $initialGeoId");
    if (initialGeoId != null) {
      final _trail = await _geoController.setHierarchyFromGeoUnitId(geoUnitId: initialGeoId.toString());
      if (_trail == null) await _geoController.loadLevel(GeoLevel.Bhaag);
    }

    return data;
  }

  void _syncGeoSelectionToModel() {
    final transfer = _swayamsevakTransfer;
    if (transfer == null) return;

    final bhaagId = _geoController.getSelectedValue(GeoLevel.Bhaag);
    final vastiId = _geoController.getSelectedValue(GeoLevel.Vasti);
    final graamId = _geoController.getSelectedValue(GeoLevel.Graam);

    transfer.destinationBhaagID = int.tryParse(bhaagId ?? '');
    transfer.vastiID = int.tryParse(vastiId ?? '');
    transfer.graamID = int.tryParse(graamId ?? '');

    final linkedId = (graamId != null && graamId.isNotEmpty) ? graamId : vastiId;
    transfer.destinationLinkedGeoUnitID = int.tryParse(linkedId ?? '');
  }

  Future<void> _saveSwayamsevakTransfer() async {
    final transfer = _swayamsevakTransfer!;
    final inputData = json.encode({
      "SwayamsevakTransferID": transfer.swayamsevakTransferID,
      "SwayamsevakID": transfer.swayamsevakID,
      "SourceBhaagID": transfer.sourceBhaagID,
      "SourceLinkedGeoUnitID": transfer.sourceLinkedGeoUnitID,
      "DestinationBhaagID": transfer.destinationBhaagID,
      "DestinationLinkedGeoUnitID": transfer.destinationLinkedGeoUnitID,
      "StatusID": transfer.statusID,
      "Remark": transfer.remark,
    });

    final outputTransferID = await Statics.saveSwayamsevakTransferDetails(inputData);
    transfer.swayamsevakTransferID = int.parse(outputTransferID);
    if (!mounted) return;
    setState(() {
      _lSwayamsevakTransferID = transfer.swayamsevakTransferID;
      widget.onSaveDetails?.call(outputTransferID);
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
      Navigator.of(context).pushReplacementNamed(SearchSwayamsevakTransfer.routeName);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();
    _syncGeoSelectionToModel();

    final vastiId = _geoController.getSelectedValue(GeoLevel.Vasti);
    final graamId = _geoController.getSelectedValue(GeoLevel.Graam);
    final isVastiEmpty = vastiId == null || vastiId.isEmpty;
    final isGraamEmpty = graamId == null || graamId.isEmpty;

    if (_statusValue == "220" && isVastiEmpty && isGraamEmpty) {
      Statics.showMessageDialog(context, Statics.getLabel('VastiGraamValidation'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final isConnected = await Statics.isInternetConnected();
      if (!mounted) return;
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        await _saveSwayamsevakTransfer();
      }
    } catch (_) {
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildGeoDropdowns() {
    return ChangeNotifierProvider.value(
      value: _geoController,
      child: Consumer<GeoHierarchyController>(
        builder: (_, ctrl, __) {
          return Column(
            children: ctrl.hierarchy.where((node) => node.level != GeoLevel.Shaakhaa).map((node) {
              final isRoot = node.level == ctrl.hierarchy.first.level;
              if (!isRoot && !ctrl.hasItems(node.level)) {
                return const SizedBox.shrink();
              }

              final isBhaag = node.level == GeoLevel.Bhaag;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GeoDropdownWidget(
                  level: node.level,
                  title: node.levelName,
                  controller: ctrl,
                  isDisabled: false,
                  isRequired: isBhaag,
                  validator: isBhaag
                      ? (value) {
                          if (value == null || value.toString().isEmpty) {
                            return Statics.getLabel('SelectBhaagValidationMessage');
                          }
                          return null;
                        }
                      : null,
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildTransferForm(SwayamsevakTransferBAL transfer) {
    final completeDate = transfer.completeDate ?? '';

    return Column(
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${transfer.swayamsevakName ?? ''} , ${transfer.mobileNumber ?? ''}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${Statics.getLabel('sourceBhaagLabel')}: ${transfer.sourceBhaagName ?? ''}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${Statics.getLabel('destinationBhaagLabel')}: ${transfer.destinationBhaagName ?? ''}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${Statics.getLabel('initiatedDate')}: ${transfer.initiatedDate ?? ''}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        if (completeDate.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${Statics.getLabel('completeDate')}: $completeDate',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        const SizedBox(height: 10),
        _buildGeoDropdowns(),
        if (_statusList != null)
          DropdownButtonFormField<String>(
            decoration: InputDecoration(labelText: Statics.getLabel('Status')),
            isExpanded: true,
            value: (_statusValue != null && _statusValue!.isNotEmpty && _statusList!.any((s) => s.staticID.toString() == _statusValue)) ? _statusValue : null,
            items: _statusList!
                .map((bg) => DropdownMenuItem<String>(
                      value: bg.staticID.toString(),
                      child: Text(bg.codeForDisplay ?? ''),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                _statusValue = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return Statics.getLabel('StatusValidationMessage');
              }
              return null;
            },
            onSaved: (value) {
              _swayamsevakTransfer?.statusID = int.tryParse(value ?? '');
            },
          ),
        const SizedBox(height: 10),
        TextFormField(
          textInputAction: TextInputAction.next,
          controller: _remarkCtrl,
          decoration: InputDecoration(labelText: Statics.getLabel('Remark')),
          keyboardType: TextInputType.text,
          onSaved: (value) {
            _swayamsevakTransfer?.remark = value;
          },
        ),
        const SizedBox(height: 10),
        if (_isLoading)
          const CircularProgressIndicator()
        else if (widget.viewType == "ViewMenu" || transfer.statusCode == 'Complete')
          Text(Statics.getLabel('canNotMakeChanges'))
        else
          MaterialButton(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            color: Theme.of(context).primaryColor,
            textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
            onPressed: _submit,
            child: Text(
              Statics.getLabel('Submit'),
              style: const TextStyle(fontSize: 25),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _isLoading,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            width: Statics.getDeviceSize(context).width,
            child: AbsorbPointer(
              absorbing: widget.viewType == "ViewMenu",
              child: Form(
                key: _formKey,
                child: FutureBuilder<SwayamsevakTransferBAL?>(
                  future: _transferRecord,
                  builder: (ctx, dataSnapshot) {
                    late final List<Widget> fbChildren;
                    if (dataSnapshot.connectionState != ConnectionState.done) {
                      fbChildren = const [Center(child: CircularProgressIndicator())];
                    } else if (dataSnapshot.hasError) {
                      fbChildren = [
                        Center(
                          child: Text(
                            Statics.getLabel('serverErrorTryAgain'),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ];
                    } else if (dataSnapshot.hasData && dataSnapshot.data != null) {
                      fbChildren = [_buildTransferForm(dataSnapshot.data!)];
                    } else {
                      fbChildren = [
                        Center(child: Text(Statics.getLabel('noDataFoundTryAnotherSearch'))),
                      ];
                    }

                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: fbChildren,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
