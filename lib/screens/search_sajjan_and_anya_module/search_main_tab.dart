import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../../../helpers/static_data.dart' as Statics;
import '../../../models/response_model/dropdown_level_responsemodel.dart';
import '../../../utils/globals.dart';
import '../../../widgets/app_drawer.dart';
import '../../utils/stable_geounit_class.dart';
import '../shaakhaa_milan_module/report_widgets/helper_widgets.dart';

class SearchSajjanAnyaMainTab extends StatefulWidget {
  static const routeName = '/shakhaa-vistar-main-tab-screen';

  const SearchSajjanAnyaMainTab({super.key});

  @override
  State<SearchSajjanAnyaMainTab> createState() => _SearchSajjanAnyaMainTabState();
}

class _SearchSajjanAnyaMainTabState extends State<SearchSajjanAnyaMainTab> with SingleTickerProviderStateMixin {
  final _controller = createGeoController();

  TabController? _tabController;

  int selectedId = 0;

  bool _isSearching = false;
  dynamic response;

  bool _isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    print("initState");
    getInitialData();
    _tabController = new TabController(length: 2, vsync: this);
    // WidgetsBinding.instance.addPostFrameCallback((t) => getInitialData());
    _tabController?.addListener(_handleTabChange);
    super.initState();
  }

  getInitialData() async {
    DropDownModel dm = await MyAppGlobals.getLevelLDB();

    if (dm.levelID == 1) selectedId = dm.geoUnitID ?? 0;
    await _controller.initialize(dm);
    setState(() {
      userLevelId = dm.levelID;
      userGeoUnitId = dm.geoUnitID;
      ddm = dm;
    });
    log("initState _HinduSanmelanMainTabState runnn >>>>>>>>>>>>>> $userLevelId");
  }

  void onIdSelected(int id, bool fromYes, String viewType) {
    setState(() {
      selectedId = id;
    });

    // switch to first tab
    _tabController?.animateTo(1);
  }

  // final GlobalKey<ShakhaaSaptahReportTabState> _reportTabKey = GlobalKey<ShakhaaSaptahReportTabState>();

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = false;
      errorMessage = null;
    });
    try {
      final req = {
        "AppUserID": int.tryParse(Statics.userDetails['userID'] ?? "0") ?? 0,
        "Geounitid": int.tryParse(_controller.deepestSelectedGeoUnitId ?? "0"),
      };
      final res = await Statics.fetchTulnatmak(req);
      if (res?.isSuccess == false) {
        setState(() {
          errorMessage = res?.message.isNotEmpty == true ? res?.message : "errorOccurred";
          _isLoading = false;
        });
        return;
      }
      setState(() {
        response = res;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "internetNotConnected";
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabChange);
    super.dispose();
  }

  void _handleTabChange() {
    if (mounted) {
      setState(() {}); // Rebuilds to update the PopScope's allowed status
    }
  }

  @override
  Widget build(BuildContext context) {
    // 2. Determine if the system back button is allowed to close/pop the screen.
    // It should pop normally if it's a single screen OR if the user is already on the first tab (index 0).
    final bool canPopScreen = _tabController?.index == 0;

    // final _reportTabState = _reportTabKey.currentState;
    // final _reportTabCtrl = _reportTabState?.controller;

    return PopScope(
      canPop: canPopScreen,
      onPopInvokedWithResult: (didPop, result) {
        // If the system already handled the pop (canPop was true), do nothing.
        if (didPop) return;

        // If canPop was false, it means we are on the multi-tab layout and on the second tab (index 1).
        // Move back to the first tab instead of exiting.
        if (_tabController?.index == 1) {
          _tabController?.animateTo(0);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: Text(
              "${Statics.getLabel('shakhaVistaar')}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              physics: NeverScrollableScrollPhysics(),
              // onTap: (index) async {
              //   if (index == 0 && userLevelId == 1) {
              //     // This safely calls the refresh method inside your tab
              //     await _reportTabCtrl?.loadHierarchyForUser(fetchMode: GeoHierarchyFetchMode.fromCache);
              //     _reportTabState?.getReportDataFun(_reportTabCtrl?.deepestSelectedGeoUnitId);
              //     // } else if (index == 0 && [2, 3].contains(userLevelId)) {
              //     //   // This safely calls the refresh method inside your tab
              //     //   _reportTabState?.populatelinkedShaakhaDropdown((_reportTabCtrl?.deepestSelectedGeoUnitId).toString(), userLevelId == 1);
              //   }
              // },
              tabs: <Widget>[
                Tab(
                  child: Row(
                    spacing: 16,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people),
                      Text(
                        "${Statics.getLabel('search')}",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    spacing: 16,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 18,
                      ),
                      Text(
                        "${Statics.getLabel('listOnly')}",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          drawer: AppDrawer(),
          /*floatingActionButton: response == null
              ? Offstage()
              : FloatingActionButton(
            tooltip: Statics.getLabel("ExportToExcel"),
            onPressed: takeScreenShot,
            child: _isExcelDownloading
                ? CircularProgressIndicator(
              color: Colors.white,
              // padding: EdgeInsets.all(8),
            )
                : Icon(Icons.download_sharp),
            backgroundColor: Colors.green,
          ),*/
          body: ModalProgressHUD(
            inAsyncCall: _isSearching,
            child: TabBarView(
              controller: _tabController,
              physics: NeverScrollableScrollPhysics(),
              children: <Widget>[
                _filterSection(),
                Column(
                  children: [],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterSection() {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<GeoHierarchyController>(builder: (_, ctrl, __) {
        return Container(
          padding: const EdgeInsets.all(16),
          // decoration: _cardDecoration,
          child: Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Geo hierarchy dropdowns ──────────────────
              FilterLabel('१. ${Statics.getLabel("selectStar")}'),

              GeoDropdownWidget(
                level: GeoLevel.Mahaanagar,
                title: 'Mahaanagar',
                controller: ctrl,
                decoration: styledDropdownDecoration(Statics.getLabel("Mahaanagar")),
                onChanged: (p0) => setState(() => response = null),
              ),

              GeoDropdownWidget(
                level: GeoLevel.Vibhaag,
                title: 'Vibhaag',
                controller: ctrl,
                decoration: styledDropdownDecoration(Statics.getLabel("Vibhaag")),
                onChanged: (p0) => setState(() => response = null),
              ),

              if (ctrl.hasItems(GeoLevel.Bhaag))
                GeoDropdownWidget(
                  level: GeoLevel.Bhaag,
                  title: 'Bhaag',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Bhaag")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Nagar))
                GeoDropdownWidget(
                  level: GeoLevel.Nagar,
                  title: 'Nagar',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Nagar")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.upnagarUpkhanda))
                GeoDropdownWidget(
                  level: GeoLevel.upnagarUpkhanda,
                  title: 'upnagarUpkhanda',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("upnagarUpkhanda")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Mandal))
                GeoDropdownWidget(
                  level: GeoLevel.Mandal,
                  title: 'Mandal',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Mandal")),
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Graam))
                GeoDropdownWidget(
                  level: GeoLevel.Graam,
                  title: 'Graam',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Graam")),
                  isSankalpit: true,
                  onChanged: (p0) => setState(() => response = null),
                ),

              if (ctrl.hasItems(GeoLevel.Vasti))
                GeoDropdownWidget(
                  level: GeoLevel.Vasti,
                  title: 'Vasti',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Vasti")),
                  isSankalpit: true,
                  onChanged: (p0) => setState(() => response = null),
                ),

              /*if (ctrl.hasItems(GeoLevel.Shaakhaa))
                GeoDropdownWidget(
                  level: GeoLevel.Shaakhaa,
                  title: 'Shaakhaa',
                  controller: ctrl,
                  decoration: styledDropdownDecoration(Statics.getLabel("Shaakhaa")),
                  onChanged: (p0) => _fetchData(),
                ),*/

              // ── Kalavadhi + Vayogat row ──────────────────
              if (![2, 3].contains(ctrl.ctrlUserLevelId))
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    // Kalavadhi dropdown
                    MaterialButton(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      color: Theme.of(context).primaryColor,
                      textColor: Theme.of(context).primaryTextTheme.labelMedium?.color,
                      onPressed: _fetchData,
                      child: Text(
                        Statics.getLabel('Search'),
                        style: TextStyle(fontSize: 25),
                      ),
                    ),

                    // Vayogat dropdown — populated from DB with Total prepended
                    MaterialButton(
                        onPressed: () {
                          print("clear button pressed");
                          response = null;
                          setState(() => _isLoading = false);
                          ctrl.loadHierarchyForUser();
                          _fetchData();
                        },
                        child: Text(Statics.getLabel('clear')))
                  ],
                ),
            ],
          ),
        );
      }),
    );
  }
}
