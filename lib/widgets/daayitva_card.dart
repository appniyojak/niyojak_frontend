import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../helpers/static_data.dart' as Statics;
import '../screens/edit_daayitva.dart';

class DaayitvaCard extends StatelessWidget {
  final _daayitvaItem;
  final String _viewType;
  final onSaveSwDetails;
  final swID;
  final getSwDetails;

  DaayitvaCard(this.swID, this._daayitvaItem, this._viewType, this.onSaveSwDetails, this.getSwDetails);

  void _deleteDaayitva(var context, var daayitvaID, var daayitvaFor) async {
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        var inputData = json.encode({
          "SwayamsevakDaayitvaID": ((daayitvaFor == 'SanghaPreritSansthaa' || daayitvaFor == 'OtherSocialOrganization') ? null : daayitvaID),
          "SwayamsevakOtherDaayitvaID": ((daayitvaFor == 'SanghaPreritSansthaa' || daayitvaFor == 'OtherSocialOrganization') ? daayitvaID : null),
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(Statics.getLabel('AskConfirmation')),
            content: Text(Statics.getLabel('AreyouSureYouWantToDeleteDaayitva')),
            actions: <Widget>[
              MaterialButton(
                child: Text(Statics.getLabel('ConfirmationYes')),
                onPressed: () async {
                  var data = await Statics.deleteSWDaayitva(inputData);
                  if (data.contains("Deleted Successfully")) {
                    Statics.showToast(Statics.getLabel('DaayitvaDeletedSuccessfully'));

                    this.getSwDetails(swID);
                  } else
                    Statics.showToast(Statics.getLabel('CouldnotDeleteDaayitva'));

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

  final List<Statics.MenuItem> menuItem = [];

  @override
  Widget build(BuildContext context) {
    final bool isCurrent = _daayitvaItem["iscurrent"] == 1 ||
        _daayitvaItem["iscurrent"] == "1" ||
        _daayitvaItem["iscurrent"] == true ||
        _daayitvaItem["IsCurrent"] == 1 ||
        _daayitvaItem["IsCurrent"] == "1" ||
        _daayitvaItem["IsCurrent"] == true;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          elevation: isCurrent ? 5 : 2,
          color: isCurrent ? const Color(0xFFF1F8E9) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isCurrent ? const BorderSide(color: Colors.green, width: 1.5) : BorderSide(color: Colors.grey.shade300, width: 0.5),
          ),
          child: ListTile(
            dense: true,
            onTap: () {
              print("object");
            },
            title: Padding(
              padding: EdgeInsets.only(top: isCurrent ? 8.0 : 0),
              child: Text(
                _daayitvaItem["StringValue"]?.toString() ?? '',
                style: TextStyle(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  color: isCurrent ? Colors.green.shade900 : Colors.black87,
                ),
              ),
            ),
            trailing: Container(
              height: 50,
              width: 0.1 * Statics.getDeviceSize(context).width,
              child: PopupMenuButton(
                onSelected: (value) {
                  if (value == 'Delete') {
                    _deleteDaayitva(context, _daayitvaItem["DaayitvaDataID"], _daayitvaItem["DaayitvaForCode"]);
                  } else
                    Navigator.of(context)
                        .pushNamed(EditDaayitva.routeName,
                            arguments: Statics.ScreenArguments2(
                                swID, value, onSaveSwDetails, _daayitvaItem["DaayitvaForID"].toString(), _daayitvaItem["DaayitvaForCode"], _daayitvaItem["DaayitvaDataID"].toString(),
                                val: isCurrent))
                        .then(
                      (value) {
                        if (value == true) this.getSwDetails(swID);
                      },
                    );
                },
                icon: Icon(
                  FontAwesomeIcons.ellipsisV,
                  color: Colors.grey,
                ),
                itemBuilder: (BuildContext context) {
                  return [
                    if (_viewType == "EditMenu") Statics.MenuItem(Statics.getLabel('EditMenu'), FontAwesomeIcons.edit, 'EditMenu'),
                    Statics.MenuItem(Statics.getLabel('ViewMenu'), FontAwesomeIcons.eye, 'ViewMenu'),
                    if (_viewType == "EditMenu") Statics.MenuItem(Statics.getLabel('Delete'), Icons.delete, 'Delete')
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
              ),
            ),
            subtitleTextStyle: TextStyle(
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
              color: isCurrent ? Colors.green.shade900 : Colors.black87,
            ),
            subtitle: Container(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  Statics.getLabel(_daayitvaItem["DaayitvaForCodeDisplay"].toString(), returnKey: true),
                  // style: TextStyle(
                  //   fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  //   color: isCurrent ? Colors.green.shade900 : Colors.black87,
                  // ),
                )),
          ),
        ),
        if (isCurrent)
          Positioned(
            left: -10,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 12, color: Colors.green.shade700),
                  const SizedBox(width: 3),
                  Text(
                    Statics.getLabel('isactive'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ),
          )
      ],
    );
  }
}
