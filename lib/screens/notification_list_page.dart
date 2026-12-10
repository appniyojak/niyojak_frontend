import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../helpers/static_data.dart' as Statics;
import '../helpers/static_data.dart';
import '../models/response_model/notification_list_model.dart';
import 'edit_join_rss.dart';
import 'search_event.dart';
import 'shaakhaa_milan_module/shaakha_main_tab_screen.dart';

class NotificationListPage extends StatefulWidget {
  final String userId;

  const NotificationListPage({Key? key, required this.userId}) : super(key: key);

  @override
  _NotificationListPageState createState() => _NotificationListPageState();
}

class _NotificationListPageState extends State<NotificationListPage> {
  List<NotificationsList> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    setState(() {
      isLoading = true;
    });

    final notificationList = await getNotificationDataList(widget.userId);

    if (notificationList != null && notificationList.notificationslist != null) {
      setState(() {
        notifications = notificationList.notificationslist!;
      });
    } else {
      setState(() {
        notifications = [];
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Statics.getLabel('Notifications')),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? Center(child: Text(Statics.getLabel('noNotificationsFound')))
              : ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    final isEventMsg = notification.activity == "event_msg";

                    return GestureDetector(
                      onTap: () {
                        if (notification.activity == "ShakhaaVrutta") Navigator.of(context).pushNamed(ShaakhaMainTabScreen.routeName);
                        handleCardClick(notification);
                      },
                      child: Card(
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        elevation: 3,
                        shape: isEventMsg ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)) : null,
                        color: isEventMsg ? Colors.orange.shade200 : null,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      notification.msgTitle ?? Statics.getLabel('noTitleLabel'),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ),
                                  if (notification.isSeen != 1)
                                    Text(
                                      Statics.getLabel('new'),
                                      style: TextStyle(color: Colors.purple),
                                    )
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                notification.msgText ?? Statics.getLabel('noDescriptionLabel'),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                ),
                                // overflow: TextOverflow.ellipsis,
                                // maxLines: 2,
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    notification.createdDate ?? '',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> handleCardClick(NotificationsList notification) async {
    print('Notification ID: ${notification.toJson()}');

    final _notifi = notifications.firstWhere((notif) => notif.pkID == notification.pkID);

    // try {

    if (_notifi.isSeen != 1) {
      var response = await http.post(
        Uri.parse(changenotificationstatus),
        headers: jHeaders,
        body: json.encode({
          "swayamsevakid": notification.pkID,
        }),
      );

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('Response body: ${response.body}');
        var decodedResponse = jsonDecode(response.body);
        print('Decoded Response: $decodedResponse');

        setState(() {
          _notifi.isSeen = 1;
        });
      } else {
        print('Request failed with status: ${response.statusCode}');
      }
    }

    if (notification.activity?.toLowerCase() == "join") {
      // var joinResponse = await http.post(
      //   Uri.parse(getJoinRSSGridForAppbyid),
      //   headers: jHeaders,
      //   body: json.encode({
      //     "AppUserID": Statics.userDetails["userID"],
      //     "JoinRSSID": swjoinRssID,
      //   }),
      // );

      // if (joinResponse.statusCode == 200) {
      //   print('Join Response: ${joinResponse.body}');
      //   var joinData = jsonDecode(joinResponse.body);
      //   JoinRssDetailByIDModel model = JoinRssDetailByIDModel.fromJson(joinData);

      Navigator.of(context).pushNamed(
        EditJoinRss.routeName,
        arguments: Statics.ScreenArguments(int.tryParse(notification.refID ?? "0") ?? 0, ""),
      );
      // } else {
      //   print('Join request failed with status: ${joinResponse.statusCode}');
      // }
    } else if (notification.activity?.toLowerCase() == "event" || notification.activity?.toLowerCase() == "event_msg") {
      final eventId = int.tryParse(notification.refID ?? "0") ?? 0;
      final swayamsevakId = int.tryParse(widget.userId) ?? int.tryParse(Statics.userDetails['userID']?.toString() ?? "0") ?? 0;

      int? isfuture;
      if (eventId > 0) {
        Statics.showLoaderDialog(context);
        try {
          final resp = await Statics.checkEventStatus(
            eventID: eventId,
            swayamsevakID: swayamsevakId,
          );
          isfuture = resp;
        } catch (e, st) {
          log('[NotificationListPage] checkEventStatus error: $e', error: e, stackTrace: st);
        } finally {
          if (mounted) {
            Navigator.of(context, rootNavigator: true).pop();
          }
        }
      }

      if (mounted) {
        Navigator.of(context).pushNamed(
          SearchEvent.routeName,
          arguments: {
            'eventID': eventId,
            'isfuture': isfuture,
          },
        );
      }
    }
    // } catch (e) {
    //   print('Error: $e');
    // }
  }
}

Future<NotificationListModel?> getNotificationDataList(String? userID) async {
  Map<String, String> jHeaders = {'Content-Type': 'application/json', 'Accept': '*/*'};

  var response = await http.post(
    Uri.parse(getofflinenotificationlist),
    headers: jHeaders,
    body: json.encode({
      "SwayamsevakID": userID,
    }),
  );

  print(json.encode({
    "SwayamsevakID": userID,
  }));

  if (response.statusCode == 200) {
    var responseBody = json.decode(response.body);
    log("getNotificationDataList 22 ==>>  ${responseBody}");
    return NotificationListModel.fromJson(responseBody);
  } else {
    log("Error: ${response.statusCode}");
    return null;
  }
}
