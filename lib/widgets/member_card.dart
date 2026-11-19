import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/static_data.dart' as Statics;
import '../screens/swayamsevak_module/edit_module/edit_swayamsevak_screen.dart';

class SoochiMembersCard extends StatefulWidget {
  final dynamic memberItem;
  final dynamic onSaveDetails;
  final dynamic onCheckCard;
  final dynamic onUnCheckCard;
  final dynamic viewType;
  final bool _isChecked;

  SoochiMembersCard(this.memberItem, this.onSaveDetails, this.onCheckCard, this.onUnCheckCard, this.viewType, this._isChecked);

  @override
  _SoochiMembersCardState createState() => _SoochiMembersCardState();
}

class _SoochiMembersCardState extends State<SoochiMembersCard> {
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget._isChecked;
  }

  @override
  void didUpdateWidget(covariant SoochiMembersCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget._isChecked != widget._isChecked) {
      _checked = widget._isChecked;
    }
  }
  void _deleteMember(var context, var soochiID, var soochiMemberID) async {
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        var inputData = json.encode({"SoochiID": soochiID, "SoochiMemberID": soochiMemberID, "ModifiedBy": Statics.userDetails["userID"]});
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(Statics.getLabel('AskConfirmation')),
            content: Text(Statics.getLabel('AreyouSureYouWantToDeleteMember')),
            actions: <Widget>[
              MaterialButton(
                child: Text(Statics.getLabel('ConfirmationYes')),
                onPressed: () async {
                  var data = await Statics.deleteSoochiMembers(inputData);
                  if (data == "Soochi Member Deleted Successfully ") {
                    Statics.showToast(Statics.getLabel('SoochiMemberDeletedSuccessfully'));

                    widget.onSaveDetails();
                  } else
                    Statics.showToast(Statics.getLabel('CouldnotDeleteSoochiMember'));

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

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(5),
      elevation: 5,
      child: ListTile(
        // contentPadding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        title: Text(widget.memberItem["SwayamsevakFullName"]),
        leading: Checkbox(
            checkColor: Colors.white,
            activeColor: Colors.purple,
            value: _checked,
            onChanged: (value) {
              final val = value ?? false;
              setState(() {
                _checked = val;
              });
              if (val) {
                widget.onCheckCard(widget.memberItem);
              } else {
                widget.onUnCheckCard(widget.memberItem);
              }
            }),
        trailing: Column(
          spacing: 8,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.of(context).pushNamed(EditSwayamsevakScreen.routeName, arguments: Statics.ScreenArgumentsNew(widget.memberItem["SwayamsevakID"], "ViewMenu")),
              child: Icon(Icons.remove_red_eye),
            ),
            if (widget.viewType != "ViewMembers")
              InkWell(
                onTap: () => _deleteMember(context, widget.memberItem["SoochiID"], widget.memberItem["SoochiMemberID"]),
                child: Icon(Icons.delete, color: Colors.red),
              ),
          ],
        ),
        subtitle: Container(
            width: 0.75 * Statics.getDeviceSize(context).width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 5,
                ),
                GestureDetector(
                    onTap: () {
                      _makePhoneCall(widget.memberItem["MobileNumber"]);
                    },
                    child: Text(
                      "${widget.memberItem["MobileNumber"]}",
                      style: TextStyle(color: Colors.blueAccent),
                    )),
                SizedBox(
                  height: 5,
                ),
                Text("${widget.memberItem["Email"] == '' ? "N/A" : widget.memberItem["Email"]}"),
                SizedBox(
                  height: 5,
                ),
                Text((widget.memberItem["DaayitvaGeoUnitName"] ?? "").trim() +
                    "\t\t\t" +
                    (widget.memberItem["DaayitvaLevelName"] ?? "").trim() +
                    "\t\t\t" +
                    (widget.memberItem["DaayitvaName"] ?? "").trim()),
              ],
            )),
      ),
    );
  }
}
