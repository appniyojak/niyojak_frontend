import 'package:flutter/material.dart';

import '../helpers/static_data.dart' as Statics;
import '../screens/event_details.dart';

class EditEvent extends StatefulWidget {
  static const routeName = '/edit-event-screen';

  @override
  _EditEventState createState() => _EditEventState();
}

class _EditEventState extends State<EditEvent> {
  // Statics.ScreenArgumentsNew? args;
  int? theId;
  var viewType;
  bool? _isSharing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rawArgs = ModalRoute.of(context)?.settings.arguments;
    if (rawArgs is Statics.ScreenArgumentsNew) {
      theId = rawArgs.itemID;
      viewType = rawArgs.viewType;
      _isSharing = rawArgs.val is bool ? rawArgs.val as bool : null;
    } else if (rawArgs is Statics.ScreenArguments) {
      theId = rawArgs.itemID;
      viewType = rawArgs.viewType;
      _isSharing = null;
    }
  }

  void onSaveDetails(outputID) {
    setState(() {
      theId = outputID;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Statics.getLabel('EventDetails')),
      ),
      body: EventDetails(
        eventId: theId,
        onSaveDetails: onSaveDetails,
        viewType: viewType,
        isSharing: _isSharing,
      ),
    );
  }
}
