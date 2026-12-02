import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;

import '../helpers/static_data.dart' as Statics;
import '../screens/edit_join_rss.dart';
import '../screens/swayamsevak_module/edit_module/edit_swayamsevak_screen.dart';

class JoinRSSCard extends StatelessWidget {
  final joinRSSItem;
  Future<void> Function(dynamic outputType) searchNew;

  JoinRSSCard(this.joinRSSItem, this.searchNew);

  void _deleteEntry(var context, var joinRssID) async {
    try {
      bool isConnected = await Statics.isInternetConnected();
      if (!isConnected) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      } else {
        var inputData = json.encode({
          "JoinRSSID": joinRssID,
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(Statics.getLabel('AskConfirmation')),
            content: Text(Statics.getLabel('AreyouSureYouWantToDeleteJoinRSS')),
            actions: <Widget>[
              MaterialButton(
                child: Text(Statics.getLabel('ConfirmationYes')),
                onPressed: () async {
                  print("inputDataaaaa :----- $inputData");

                  var data = await Statics.deleteJoinRSS(inputData);
                  print("Dataaa :----- $data");
                  if (data.contains("Deleted Successfully")) {
                    searchNew('search');
                    Statics.showToast(Statics.getLabel('JoinRSSDeletedSuccessfully'));
                  } else
                    Statics.showToast(Statics.getLabel('CouldNotDeleteJoinRSS'));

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
    final List<Statics.MenuItem> menuItem = [
      if (Statics.levelId > 5 && Statics.levelId != 13 && joinRSSItem["isSwayamsevak"] == 0) Statics.MenuItem(Statics.getLabel('EditMenu'), FontAwesomeIcons.edit, 'EditMenu'),
      Statics.MenuItem(Statics.getLabel('ViewMenu'), FontAwesomeIcons.eye, 'ViewMenu'),
      if (Statics.levelId > 5 && Statics.levelId != 13 && joinRSSItem["isSwayamsevak"] == 0) Statics.MenuItem(Statics.getLabel('DeleteMenu'), FontAwesomeIcons.remove, 'DeleteMenu'),
      if (Statics.levelId > 5 && Statics.levelId != 13 && joinRSSItem["isSwayamsevak"] == 0) Statics.MenuItem(Statics.getLabel('AddSwayamsevak'), FontAwesomeIcons.add, 'AddSwayamsevak'),
    ];

    return Card(
      margin: EdgeInsets.all(5),
      elevation: 5,
      color: joinRSSItem["isSwayamsevak"] == 1 ? Colors.orange.shade200 : null,
      child: ListTile(
        title: Text(joinRSSItem["Name"]),
        trailing: Container(
          height: 50,
          width: 0.1 * Statics.getDeviceSize(context).width,
          child: Stack(
            children: [
              Positioned(
                right: 0.0,
                top: 0.0,
                child: (Statics.levelId > 5 && Statics.levelId != 13 && joinRSSItem["isSwayamsevak"] == 0)
                    ? PopupMenuButton(
                        onSelected: (value) {
                          if (value == 'DeleteMenu') {
                            _deleteEntry(context, joinRSSItem["JoinRSSID"]);
                          } else if (value == 'AddSwayamsevak') {
                            Navigator.of(context).pushNamed(
                              EditSwayamsevakScreen.routeName,
                              arguments: Statics.ScreenArgumentsNew(
                                joinRSSItem["JoinRSSID"],
                                "JoinRss",
                                name: joinRSSItem["Name"],
                                email: joinRSSItem['Email'],
                                mobile: joinRSSItem["MobileNumber"],
                              ),
                            );
                            print("viewType  JoinRss -- name ${joinRSSItem["Name"]} -- email ${joinRSSItem['Email']} -- mobile ${joinRSSItem["MobileNumber"]}");
                          } else {
                            Navigator.of(context).pushNamed(EditJoinRss.routeName, arguments: Statics.ScreenArguments(joinRSSItem["JoinRSSID"], value)).then((value) {
                              if (value == true) searchNew('search');
                            });
                          }
                        },
                        icon: Icon(
                          FontAwesomeIcons.ellipsisV,
                          color: Colors.grey,
                        ),
                        itemBuilder: (BuildContext context) {
                          return menuItem.map((Statics.MenuItem menuItem) {
                            return PopupMenuItem(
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
                      )
                    : IconButton(
                        onPressed: () => Navigator.of(context).pushNamed(EditJoinRss.routeName, arguments: Statics.ScreenArguments(joinRSSItem["JoinRSSID"], "ViewMenu")),
                        icon: Icon(Icons.remove_red_eye, color: Colors.purple),
                      ),
              ),
            ],
          ),
        ),
        subtitle: Container(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 5,
            ),
            Wrap(
              spacing: 1,
              children: [
                Text('${Statics.getLabel("JoiningDate")}: '),
                Text('${joinRSSItem["JoiningDateStr"].toString()}, '),
                Text('${Statics.getLabel("Age")}: '),
                Text('${joinRSSItem["Age"]}, '),
                Text('${Statics.getLabel("Status")}: '),
                Text('${joinRSSItem["StatusCode"].toString()}, '),
                Text('${Statics.getLabel("StatusDate")}: '),
                Text('${joinRSSItem["StatusDateStr"]}, '),
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Wrap(spacing: 2, children: [
              RichText(
                  text: TextSpan(
                text: 'M: ${joinRSSItem["MobileNumber"].toString()}',
                style: TextStyle(color: Colors.blue),
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    UrlLauncher.launch("tel://" + joinRSSItem["MobileNumber"].toString());
                  },
              )),
              if (joinRSSItem['Email'].toString().isNotEmpty)
                RichText(
                  text: TextSpan(
                      text: 'E: ${joinRSSItem["Email"].toString()}',
                      style: TextStyle(color: Colors.blue),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          UrlLauncher.launch("mailto:" + joinRSSItem["Email"].toString());
                        }),
                )
            ]),
          ],
        )),
      ),
    );
  }
}
