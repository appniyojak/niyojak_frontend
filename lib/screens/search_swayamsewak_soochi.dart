// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:niyojak_prod/screens/soochi_members.dart';
// import 'package:niyojak_prod/screens/soochi_sharing.dart';
// import '../screens/edit_soochi.dart';
// import '../widgets/sooochi_card.dart';
//
// import '../helpers/static_data.dart' as Statics;
// import '../widgets/app_drawer.dart';
//
// class SearchSwayamsewakSoochiScreen extends StatefulWidget {
//   static const routeName = '/search-swayamsewak-soochi-screen';
//
//
//   @override
//   _SearchSwayamsewakSoochiScreenState createState() => _SearchSwayamsewakSoochiScreenState();
// }
//
// class _SearchSwayamsewakSoochiScreenState extends State<SearchSwayamsewakSoochiScreen> {
//   Statics.ScreenArguments? args;
//   var swID;
//   var viewType;
//   final _searchController = TextEditingController();
//   bool _isSearching = false;
//   bool _isExpanded = false;
//   bool _includeOwnedSoochi = true;
//   bool _includeSharedSoochi = true;
//   bool isSoochiAvailable = false;
//
//   Future<List<dynamic>>? _soochiList;
//
//   Future<List<dynamic>> _getSoochiList(String searchString, bool includeOwnedSoochi, bool includeSharedSoochi) async {
//     bool isConnected = await Statics.isInternetConnected();
//     if (isConnected) {
//       return Statics.getSoochiList(searchString, includeOwnedSoochi, includeSharedSoochi);
//     } else {
//       Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
//       return [];
//     }
//   }
//  @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _soochiList = _getSoochiList("Get Nothing", _includeOwnedSoochi, _includeSharedSoochi);
//     // checkIfSoochiExits(theId);
//  }
//
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _soochiList = _getSoochiList(" ", _includeOwnedSoochi, _includeSharedSoochi);
//     swID = args?.itemID;
//     viewType = args?.viewType;
//     print("$swID == $viewType");
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//     _searchController.dispose();
//   }
//
//   void onSaveDetails(outputID) {
//     setState(() {
//       swID = outputID;
//     });
//     print(swID);
//   }
//
//   void checkIfSoochiExits(swId) async {
//     var membersData = await Statics.getSwayamSevakMembersInSoochi(swId.toString());
//
//     var data = membersData == null ? null : membersData["TaggedSoochi"];
//     var data1 = membersData == null ? null : membersData["SharedSoochi"];
//     if ((data != null && data.length > 0) || (data1 != null && data1.length > 0)) {
//       if (!mounted) return;
//       setState(() {
//         isSoochiAvailable = true;
//       });
//     } else {
//       if (!mounted) return;
//       setState(() {
//         isSoochiAvailable = false;
//       });
//     }
//   }
//   Future<void> _search() async {
//     setState(() {
//       _isSearching = true;
//     });
//
//     var searchString = _searchController.text;
//
//     setState(() {
//       _soochiList = _getSoochiList(searchString, _includeOwnedSoochi, _includeSharedSoochi);
//       _isSearching = false;
//       _isExpanded = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: Text(
//             Statics.getLabel('addinSoochi'),
//             style: TextStyle(fontSize: 24),
//           ),
//           // actions: <Widget>[
//           //   IconButton(
//           //     padding: EdgeInsets.all(8),
//           //     icon: const Icon(Icons.add),
//           //     onPressed: () {
//           //       Navigator.of(context).pushNamed(EditSoochiScreen.routeName, arguments: Statics.ScreenArguments(0, Statics.getLabel('EditMenu')));
//           //     },
//           //   ),
//           // ],
//         ),
//         // drawer: AppDrawer(),
//         body: SingleChildScrollView(
//           child: Container(
//             padding: EdgeInsets.all(10),
//             child: Column(
//               children: <Widget>[
//                 // Text(
//                 //   Statics.getLabel('searchSoochiScreenBanner'),
//                 //   style: TextStyle(fontSize: 20),
//                 // ),
//                 // SizedBox(height: 10),
//                 // ExpansionPanelList(
//                 //   expansionCallback: (int index, bool isExpanded) {
//                 //     setState(() {
//                 //       _isExpanded = isExpanded;
//                 //     });
//                 //   },
//                 //   children: [
//                 //     ExpansionPanel(
//                 //       headerBuilder: (BuildContext context, bool isExpanded) {
//                 //         return ListTile(
//                 //           title: Text(Statics.getLabel('Filters')),
//                 //         );
//                 //       },
//                 //       body: Container(
//                 //         margin: EdgeInsets.all(20),
//                 //         child: Column(
//                 //           children: [
//                 //             Container(
//                 //               margin: EdgeInsets.only(
//                 //                 left: 10,
//                 //               ),
//                 //               width: Statics.getDeviceSize(context).width * 0.85, //300,
//                 //               child: TextFormField(
//                 //                 controller: _searchController,
//                 //                 textInputAction: TextInputAction.done,
//                 //                 keyboardType: TextInputType.text,
//                 //                 decoration: InputDecoration(labelText: Statics.getLabel('SoochiName') + '/' + Statics.getLabel('MemberName')),
//                 //               ),
//                 //             ),
//                 //             SizedBox(
//                 //               height: 10,
//                 //             ),
//                 //             CheckboxListTile(
//                 //               contentPadding: EdgeInsets.symmetric(horizontal: 0),
//                 //               controlAffinity: ListTileControlAffinity.leading,
//                 //               title: Text(Statics.getLabel('IncludeOwnedSoochi'), style: TextStyle(fontSize: 15)),
//                 //               checkColor: Colors.white,
//                 //               activeColor: Colors.purple,
//                 //               value: _includeOwnedSoochi == null ? false : _includeOwnedSoochi,
//                 //               onChanged: (value) {
//                 //                 setState(() {
//                 //                   _includeOwnedSoochi = value!;
//                 //                 });
//                 //               },
//                 //             ),
//                 //             SizedBox(
//                 //               height: 10,
//                 //             ),
//                 //             CheckboxListTile(
//                 //               contentPadding: EdgeInsets.symmetric(horizontal: 0),
//                 //               controlAffinity: ListTileControlAffinity.leading,
//                 //               title: Text(Statics.getLabel('IncludeSharedSoochi'), style: TextStyle(fontSize: 15)),
//                 //               checkColor: Colors.white,
//                 //               activeColor: Colors.purple,
//                 //               value: _includeSharedSoochi == null ? false : _includeSharedSoochi,
//                 //               onChanged: (value) {
//                 //                 setState(() {
//                 //                   _includeSharedSoochi = value!;
//                 //                 });
//                 //               },
//                 //             ),
//                 //           ],
//                 //         ),
//                 //       ),
//                 //       isExpanded: _isExpanded,
//                 //     ),
//                 //   ],
//                 // ),
//                 // Container(
//                 //   margin: EdgeInsets.all(20),
//                 //   child: Column(
//                 //     children: [
//                 //       if (_isSearching)
//                 //         CircularProgressIndicator()
//                 //       else
//                 //         Wrap(
//                 //           children: [
//                 //             MaterialButton(
//                 //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                 //               padding: EdgeInsets.symmetric(
//                 //                 horizontal: 15,
//                 //                 vertical: 8,
//                 //               ),
//                 //               color: Theme.of(context).primaryColor,
//                 //               textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
//                 //               onPressed: _search,
//                 //               child: Text(
//                 //                 Statics.getLabel('Search'),
//                 //                 style: TextStyle(fontSize: 25),
//                 //               ),
//                 //             ),
//                 //             SizedBox(
//                 //               width: 10,
//                 //             ),
//                 //             MaterialButton(
//                 //                 onPressed: () {
//                 //                   setState(() {
//                 //                     _searchController.text = "";
//                 //                   });
//                 //                 },
//                 //                 child: Text(Statics.getLabel('clear'))),
//                 //           ],
//                 //         ),
//                 //     ],
//                 //   ),
//                 // ),
//                 FutureBuilder<List<dynamic>>(
//                   future: _soochiList,
//                   builder: (ctx, dataSnapshot) {
//                     //print(dataSnapshot.connectionState.toString());
//                     //print(dataSnapshot.hasData.toString());
//                     //print(_isSearching.toString());
//                     if (dataSnapshot.connectionState != ConnectionState.done) {
//                       return Center(child: CircularProgressIndicator());
//                     }
//                     if (dataSnapshot.hasError) {
//                       return Center(
//                           child: Text(
//                             'Server Error, Please Try Again Later',
//                             style: TextStyle(color: Colors.red),
//                           ));
//                     }
//                     return dataSnapshot.hasData && dataSnapshot.data!.length > 0
//                         ? Column(
//                       children: dataSnapshot.data!.map((soochi) => SwayamsewakSocchiCard(soochi, _search)).toList(),
//                     )
//                         : Center(child: Text(Statics.getLabel('noDataFoundTryAnotherSearch')));
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ));
//   }
// }
//
// class SwayamsewakSocchiCard extends StatelessWidget {
//   final soochiItem;
//   final serahcDetails;
//
//   SwayamsewakSocchiCard(this.soochiItem, this.serahcDetails);
//
//   void _deleteSoochi(var context, var soochiID) async {
//     try {
//       bool isConnected = await Statics.isInternetConnected();
//       if (!isConnected) {
//         Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
//       } else {
//         var inputData = json.encode({"SoochiID": soochiID, "ModifiedBy": Statics.userDetails["userID"]});
//         showDialog(
//           context: context,
//           builder: (ctx) => AlertDialog(
//             title: Text(Statics.getLabel('AskConfirmation')),
//             content: Text(Statics.getLabel('AreyouSureYouWantToDeleteSoochi')),
//             actions: <Widget>[
//               MaterialButton(
//                 child: Text(Statics.getLabel('ConfirmationYes')),
//                 onPressed: () async {
//                   var data = await Statics.deleteSoochiForApp(inputData);
//                   if (data == "Soochi Deleted Successfully ") {
//                     Statics.showToast(Statics.getLabel('SoochiDeletedSuccessfully'));
//                     serahcDetails();
//                   } else
//                     Statics.showToast(Statics.getLabel('CouldnotDeleteSoochi'));
//
//                   Navigator.of(ctx).pop();
//                 },
//               ),
//               MaterialButton(
//                 child: Text(Statics.getLabel('ConfirmationNo')),
//                 onPressed: () {
//                   Navigator.of(ctx).pop();
//                 },
//               )
//             ],
//           ),
//         );
//       }
//     } on Exception catch (error) {
//       Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
//     } catch (error) {
//       Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: EdgeInsets.all(5),
//       elevation: 5,
//       child: ListTile(
//         onTap: (){
//           // print(object)
//         },
//         title: Text(
//             soochiItem["SoochiName"] + (soochiItem["SoochiMemberCount"] == null ? '' : (' (' + soochiItem["SoochiMemberCount"].toString() + ')'))),
//         // trailing: Container(
//         //   height: 50,
//         //   width: 0.1 * Statics.getDeviceSize(context).width,
//         //   child: Stack(
//         //     children: [
//         //       Positioned(
//         //         right: 0.0,
//         //         top: 0.0,
//         //         child: PopupMenuButton(
//         //           onSelected: (value) {
//         //             if (value == "AddMembers" || value == "ViewMembers") {
//         //               Navigator.of(context)
//         //                   .pushNamed(SoochiMembers.routeName, arguments: Statics.ScreenArguments(soochiItem["SoochiID"], value));
//         //             } else if (value == "AddSharing" || value == "ViewSharing") {
//         //               Navigator.of(context)
//         //                   .pushNamed(SoochiSharing.routeName, arguments: Statics.ScreenArguments(soochiItem["SoochiID"], value));
//         //             } else if (value == "Delete") {
//         //               _deleteSoochi(context, soochiItem["SoochiID"].toString());
//         //             } else
//         //               Navigator.of(context)
//         //                   .pushNamed(EditSoochiScreen.routeName, arguments: Statics.ScreenArguments(soochiItem["SoochiID"], value));
//         //           },
//         //           icon: Icon(
//         //             FontAwesomeIcons.ellipsisV,
//         //             color: Colors.grey,
//         //           ),
//         //           itemBuilder: (BuildContext context) {
//         //             return [
//         //               if (soochiItem["AppUserCanEdit"] == true) Statics.MenuItem(Statics.getLabel('EditMenu'), FontAwesomeIcons.edit, 'EditMenu'),
//         //               Statics.MenuItem(Statics.getLabel('ViewMenu'), FontAwesomeIcons.eye, 'ViewMenu'),
//         //               if (soochiItem["AppUserCanEdit"] == true) Statics.MenuItem(Statics.getLabel('AddMembers'), Icons.people, 'AddMembers'),
//         //               if (soochiItem["AppUserIsOwner"] == true) Statics.MenuItem(Statics.getLabel('AddSharing'), Icons.share, 'AddSharing'),
//         //               if (soochiItem["AppUserCanEdit"] == true) Statics.MenuItem(Statics.getLabel('ViewMembers'), Icons.people, 'ViewMembers'),
//         //               if (soochiItem["AppUserCanEdit"] == false) Statics.MenuItem(Statics.getLabel('ViewSharing'), Icons.share, 'ViewSharing'),
//         //               if (soochiItem["AppUserIsOwner"] == true) Statics.MenuItem(Statics.getLabel('Delete'), Icons.delete, 'Delete'),
//         //             ].map((Statics.MenuItem menuItem) {
//         //               return PopupMenuItem(
//         //                 //value: menuItem.menuVal,
//         //                 value: menuItem.menuKey,
//         //                 child: ListTile(
//         //                   leading: Icon(
//         //                     menuItem.iconVal,
//         //                     color: Colors.purple,
//         //                   ),
//         //                   title: Text(menuItem.menuVal),
//         //                 ),
//         //               );
//         //             }).toList();
//         //           },
//         //         ),
//         //       ),
//         //     ],
//         //   ),
//         // ),
//         subtitle: Container(
//             width: double.infinity,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(
//                   height: 5,
//                 ),
//                 Text(soochiItem["OwnerSwayamsevakFullName"]),
//                 SizedBox(
//                   height: 5,
//                 ),
//                 Text(soochiItem["Remark"]),
//               ],
//             )),
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:niyojak_prod/screens/soochi_members.dart';

import '../helpers/static_data.dart' as Statics;
import '../providers/bals.dart';

class SearchSwayamsewakSoochiScreen extends StatefulWidget {
  static const routeName = '/search-swayamsewak-soochi-screen';

  final String swId;
  final Function onSaveSwDetails;
  final String viewType;

  SearchSwayamsewakSoochiScreen({
    required this.swId,
    required this.onSaveSwDetails,
    required this.viewType,
  });

  @override
  _SearchSwayamsewakSoochiScreenState createState() => _SearchSwayamsewakSoochiScreenState();
}

enum SoochiFilterType { all, mine, others }

class _SearchSwayamsewakSoochiScreenState extends State<SearchSwayamsewakSoochiScreen> {
  Statics.ScreenArguments? args;
  var swID;
  var viewType;
  final _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isExpanded = false;
  bool _includeOwnedSoochi = true;
  bool _includeSharedSoochi = true;
  bool isSoochiAvailable = false;
  SoochiFilterType _activeFilter = SoochiFilterType.all;

  Future<List<dynamic>>? _soochiList;

  List<StaticMasterBAL>? _status;

  Future<List<dynamic>> _getSoochiList(String searchString, bool includeOwnedSoochi, bool includeSharedSoochi) async {
    bool isConnected = await Statics.isInternetConnected();
    if (isConnected) {
      debugPrint("CALLED HERE >>>>>>>>>>>>>>>>>>> SEARCH SWAYAM");
      return Statics.getSoochiList(searchString, includeOwnedSoochi, includeSharedSoochi);
    } else {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return [];
    }
  }

  @override
  void initState() {
    super.initState();
    swID = widget.swId;
    viewType = widget.viewType;
    populateDropdown();
    // _soochiList = _getSoochiList("Get Nothing", _includeOwnedSoochi, _includeSharedSoochi);
    // checkIfSoochiExits(theId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_soochiList == null) {
      _soochiList = _getSoochiList(" ", _includeOwnedSoochi, _includeSharedSoochi);
    }
    swID = widget.swId;
    viewType = widget.viewType;
    print("$swID == $viewType");
  }

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
  }

  void populateDropdown() async {
    var data = await Statics.getStaticLDB("SoochiStatus");
    if (!mounted) return;
    setState(() {
      _status = data;
    });
  }

  void onSaveDetails(outputID) {
    setState(() {
      swID = outputID;
    });
    print(swID);
    widget.onSaveSwDetails(outputID);
  }

  void checkIfSoochiExits(swId) async {
    var membersData = await Statics.getSwayamSevakMembersInSoochi(swId.toString());

    var data = membersData == null ? null : membersData["TaggedSoochi"];
    var data1 = membersData == null ? null : membersData["SharedSoochi"];
    if ((data != null && data.length > 0) || (data1 != null && data1.length > 0)) {
      if (!mounted) return;
      setState(() {
        isSoochiAvailable = true;
      });
    } else {
      if (!mounted) return;
      setState(() {
        isSoochiAvailable = false;
      });
    }
  }

  Future<void> _search() async {
    setState(() {
      _isSearching = true;
    });

    var searchString = _searchController.text;

    setState(() {
      _soochiList = _getSoochiList(searchString, _includeOwnedSoochi, _includeSharedSoochi);
      _isSearching = false;
      _isExpanded = false;
    });
  }

  void _refreshSoochiList() {
    setState(() {
      _soochiList = _getSoochiList(" ", _includeOwnedSoochi, _includeSharedSoochi);
    });
  }

  void _openCreateSoochiDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final remarkController = TextEditingController();
    bool isSaving = false;
    StaticMasterBAL? _statusValue;
    bool ispublish = false;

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
                  Icon(Icons.playlist_add, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('CreateNewSoochi'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    spacing: 12,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameController,
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: Statics.getLabel('SoochiName') + ' *',
                          hintText: Statics.getLabel('SoochiNameValidationMessage'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return Statics.getLabel('SoochiNameValidationMessage');
                          }
                          return null;
                        },
                      ),
                      if (_status != null)
                        DropdownButtonFormField(
                          decoration: InputDecoration(labelText: Statics.getLabel('Status')),
                          isExpanded: true,
                          value: _statusValue,
                          items: _status!.map((bg) => DropdownMenuItem(value: bg, child: Text(bg.localizedCodeForDisplay))).toList(),
                          onChanged: (value) => setDialogState(() => _statusValue = value),
                          validator: (value) {
                            if (value == null) return (Statics.getLabel('StatusValidationMessage'));
                            return null;
                          },
                        ),
                      TextFormField(
                        controller: remarkController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: Statics.getLabel('Remarks'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 0),
                        title: Text(Statics.getLabel('AddSharing'), style: TextStyle(fontSize: 15)),
                        checkColor: Colors.white,
                        activeColor: Colors.purple,
                        value: ispublish,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (value) {
                          setDialogState(() {
                            ispublish = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: Text(Statics.getLabel('Cancel')),
                  onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }
                          setDialogState(() {
                            isSaving = true;
                          });
                          await _createNewSoochiAndAddMembers(
                            dialogContext,
                            nameController.text.trim(),
                            remarkController.text.trim(),
                          );
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          Statics.getLabel('Submit'),
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _createNewSoochiAndAddMembers(
    BuildContext dialogContext,
    String soochiName,
    String remark,
  ) async {
    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return;
    }

    String? createdSoochiId;
    bool success = false;

    try {
      var inputData = json.encode({
        "SoochiID": 0,
        "PraantID": 1,
        "OwnerSwayamsevakID": Statics.userDetails["userID"],
        "SoochiName": soochiName,
        "Remark": remark,
        "StatusID": 1,
        "ModifiedBy": Statics.userDetails["userID"],
        "ispublish": 0,
      });

      var data = await Statics.saveSoochiDetails(inputData);
      print("saveSoochiDetails response: $data");

      if (data != "null" && data != "0" && data.trim().isNotEmpty) {
        createdSoochiId = data.toString().trim();
        success = true;
      }
    } catch (e) {
      print("Error creating soochi: $e");
    }

    if (success && createdSoochiId != null) {
      // Once success, add the selected Swayamsevak IDs to that soochi
      try {
        if (swID != null && swID.toString().trim().isNotEmpty) {
          var memberInput = json.encode({
            "SoochiMemberID": 0,
            "PraantID": 1,
            "SoochiID": int.tryParse(createdSoochiId) ?? createdSoochiId,
            "SwayamsevakID": swID.toString().trim(),
            "SourceSoochiID": null,
            "ModifiedBy": Statics.userDetails["userID"],
          });
          print("saveSoochiMembers for new soochi input: $memberInput");
          var memberResult = await Statics.saveSoochiMembers(memberInput);
          print("saveSoochiMembers response: $memberResult");
          if (memberResult == "-1") {
            Statics.showToast(Statics.getLabel('MemberExits'));
          } else {
            Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
          }
        } else {
          Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        }
      } catch (e) {
        print("Error adding members to new soochi: $e");
        Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
      }
    } else {
      Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
    }

    // Close the dialog
    if (Navigator.canPop(dialogContext)) {
      Navigator.of(dialogContext).pop();
    }

    // Refresh EditSwayamsevakSoochiInfo so that user can see the update even if success or not
    _refreshSoochiList();
  }

  Widget _buildFilterChips({
    required int allCount,
    required int mineCount,
    required int othersCount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChipItem(
              filter: SoochiFilterType.all,
              label: Statics.getLabel('SoochiFilterAll'),
              count: allCount,
              activeColor: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            _buildFilterChipItem(
              filter: SoochiFilterType.mine,
              label: Statics.getLabel('SoochiOwnerMine'),
              count: mineCount,
              activeColor: const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 8),
            _buildFilterChipItem(
              filter: SoochiFilterType.others,
              label: Statics.getLabel('SoochiOwnerOthers'),
              count: othersCount,
              activeColor: const Color(0xFFE65100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChipItem({
    required SoochiFilterType filter,
    required String label,
    required int count,
    required Color activeColor,
  }) {
    final bool isSelected = _activeFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = filter;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.shade300,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey.shade800,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.25) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Statics.getLabel('addinSoochi'),
          style: const TextStyle(fontSize: 24),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'btnAddSoochi',
        onPressed: _openCreateSoochiDialog,
        backgroundColor: Theme.of(context).primaryColor,
        tooltip: Statics.getLabel('CreateNewSoochi'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _soochiList,
        builder: (ctx, dataSnapshot) {
          if (dataSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (dataSnapshot.hasError) {
            return const Center(
              child: Text(
                'Server Error, Please Try Again Later',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final allItems = dataSnapshot.data ?? [];
          final int allCount = allItems.length;
          final int mineCount = allItems.where((item) {
            final raw = item["AppUserIsOwner"];
            return raw == true || raw == 1 || raw == "true" || raw == "1";
          }).length;
          final int othersCount = allCount - mineCount;

          final filteredItems = allItems.where((item) {
            if (_activeFilter == SoochiFilterType.all) return true;
            final raw = item["AppUserIsOwner"];
            final bool isOwner = raw == true || raw == 1 || raw == "true" || raw == "1";
            if (_activeFilter == SoochiFilterType.mine) return isOwner;
            if (_activeFilter == SoochiFilterType.others) return !isOwner;
            return true;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFilterChips(
                allCount: allCount,
                mineCount: mineCount,
                othersCount: othersCount,
              ),
              Expanded(
                child: filteredItems.isNotEmpty
                    ? ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 75),
                        itemCount: filteredItems.length,
                        itemBuilder: (ctx, index) {
                          return SwayamsewakSocchiCard(
                            filteredItems[index],
                            _search,
                            swID,
                          );
                        },
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(Statics.getLabel('noDataFoundTryAnotherSearch')),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SwayamsewakSocchiCard extends StatefulWidget {
  final soochiItem;
  final serahcDetails;
  final swId;

  SwayamsewakSocchiCard(this.soochiItem, this.serahcDetails, this.swId);

  @override
  _SwayamsewakSocchiCardState createState() => _SwayamsewakSocchiCardState();
}

class _SwayamsewakSocchiCardState extends State<SwayamsewakSocchiCard> {
  bool _isLoading = false;
  var _memberList;
  var _swController = TextEditingController();
  var _soochiController = TextEditingController();
  var _swValue;
  var _soochiValue;

  // int? _selectedRadio;
  Future<void> addtoSoochi() async {
    setState(() {
      _isLoading = true;
    });
    // try {
    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
    } else {
      await saveSoochiMembers();
    }
    // } on Exception catch (error) {
    //   Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    //   print("errorerror :--- $error");
    // } catch (error) {
    //   Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    //   print("errorerror 1 :--- $error");
    //
    // }

    setState(() {
      _isLoading = false;
    });
  }

  saveSoochiMembers() async {
    var inputData = json.encode({
      "SoochiMemberID": 0,
      "PraantID": 1,
      "SoochiID": widget.soochiItem["SoochiID"],
      "SwayamsevakID": (widget.swId == "" || widget.swId == null) ? null : widget.swId,
      // "SourceSoochiID":  widget.soochiItem["SoochiID"],
      "SourceSoochiID": (_soochiValue == "" || _soochiValue == null) ? null : _soochiValue,
      "ModifiedBy": Statics.userDetails["userID"]
    });
    print("inputDatainputDatainputData :-- $inputData");
    var data = await Statics.saveSoochiMembers(inputData);
    print("datadatadata :-- $data");
    if (data == "-1") {
      Statics.showToast(Statics.getLabel('MemberExits'));
    }
    setState(() {
      Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
    });
    _swController.text = "";
    _soochiController.text = "";
    _swValue = null;
    _soochiValue = null;
    Navigator.pop(context);
  }

  Widget _buildOwnerBadge(bool isOwner) {
    final Color bgColor = isOwner ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0);
    final Color borderColor = isOwner ? const Color(0xFF81C784) : const Color(0xFFFFB74D);
    final Color textColor = isOwner ? const Color(0xFF1B5E20) : const Color(0xFFE65100);
    final String label = isOwner ? Statics.getLabel('SoochiOwnerMine') : Statics.getLabel('SoochiOwnerOthers');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOwner ? Icons.person : Icons.group,
            size: 13,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dynamic rawOwner = widget.soochiItem["AppUserIsOwner"];
    final bool isOwner = rawOwner == true || rawOwner == 1 || rawOwner == "true" || rawOwner == "1";

    final String soochiName = (widget.soochiItem["SoochiName"] ?? "").toString();
    final dynamic memberCount = widget.soochiItem["SoochiMemberCount"];
    final String countSuffix = memberCount == null ? '' : ' ($memberCount)';
    final String ownerName = (widget.soochiItem["OwnerSwayamsevakFullName"] ?? "").toString();
    final String remark = (widget.soochiItem["Remark"] ?? "").toString();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          print("DJKGHBJKDGH ${widget.swId}");
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text(Statics.getLabel('AskConfirmation')),
                content: Text(Statics.getLabel('AreyouSureYouWantToAddSoochi')),
                actions: [
                  TextButton(
                    child: Text(Statics.getLabel('ConfirmationNo')),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: Text(Statics.getLabel('ConfirmationYes')),
                    onPressed: () {
                      Navigator.of(context).pop();
                      addtoSoochi();
                    },
                  ),
                ],
              );
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      soochiName + countSuffix,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildOwnerBadge(isOwner),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (ownerName.trim().isNotEmpty)
                          Text(
                            ownerName,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        if (remark.trim().isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            remark,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.remove_red_eye, color: Colors.purple, size: 22),
                      tooltip: Statics.getLabel('ViewMembers'),
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          SoochiMembers.routeName,
                          arguments: Statics.ScreenArguments(widget.soochiItem["SoochiID"], "ViewMembers"),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
