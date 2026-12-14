import 'package:flutter/material.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/dropdown_level_responsemodel.dart';
import '../providers/bals.dart';
import 'geo_unit_memory_cache.dart';
import 'globals.dart';

enum GeoLevel {
  Mahaanagar,
  Vibhaag,
  Bhaag,
  // shahar,
  Nagar,
  upnagarUpkhanda,
  Mandal,
  Graam,
  Vasti,
  Shaakhaa,
}

enum GeoHierarchyFetchMode {
  all,
  mandalOnly,
  vastiOnly,
  upnagarOnly,
  shaakhaaOnly,
  fromCache, // NEW: generic, used by all future API-driven features
}

enum DynamicDropdownFeature {
  gruh,
  vistar,
}

///////////////////////////////////////////////////////////////////////////////////////////////

class GeoHierarchyState {
  /// DROPDOWN ITEMS
  final Map<GeoLevel, List<GeoUnitMasterBAL>> items = {};

  /// SELECTED VALUES
  final Map<GeoLevel, String?> selectedValues = {};

  final Map<GeoLevel, String?> selectedNames = {};

  /// MULTI-SELECT SELECTED VALUES
  final Map<GeoLevel, List<String>> selectedMultiValues = {};

  bool hasSelection(GeoLevel level) => (selectedValues[level]?.isNotEmpty ?? false) || (selectedMultiValues[level]?.isNotEmpty ?? false);
}

class GeoHierarchyTrail {
  final String? mahaanagarId;
  final String? vibhaagId;
  final String? bhaagId;
  final String? nagarId;
  final String? upnagarId;
  final String? mandalId;
  final String? graamId;
  final String? vastiId;
  final String? shakhaaId;

  const GeoHierarchyTrail({
    this.mahaanagarId,
    this.vibhaagId,
    this.bhaagId,
    this.nagarId,
    this.upnagarId,
    this.mandalId,
    this.graamId,
    this.vastiId,
    this.shakhaaId,
  });

  Map<String, dynamic> toJson() {
    return {
      'mahaanagarId': mahaanagarId,
      'vibhaagId': vibhaagId,
      'bhaagId': bhaagId,
      'nagarId': nagarId,
      'upnagarId': upnagarId,
      'mandalId': mandalId,
      'graamId': graamId,
      'vastiId': vastiId,
      'shakhaaId': shakhaaId,
    };
  }
}

class GeoHierarchyNameTrail {
  final String? mahaanagarName;
  final String? vibhaagName;
  final String? bhaagName;
  final String? nagarName;
  final String? upnagarName;
  final String? mandalName;
  final String? graamName;
  final String? vastiName;
  final String? shakhaaName;

  const GeoHierarchyNameTrail({
    this.mahaanagarName,
    this.vibhaagName,
    this.bhaagName,
    this.nagarName,
    this.upnagarName,
    this.mandalName,
    this.graamName,
    this.vastiName,
    this.shakhaaName,
  });

  Map<String, dynamic> toJson() {
    return {
      'mahaanagarName': mahaanagarName,
      'vibhaagName': vibhaagName,
      'bhaagName': bhaagName,
      'nagarName': nagarName,
      'upnagarName': upnagarName,
      'mandalName': mandalName,
      'graamName': graamName,
      'vastiName': vastiName,
      'shakhaaName': shakhaaName,
    };
  }
}

final Map<GeoLevel, int> geoLevelIds = {
  GeoLevel.Mahaanagar: 9,
  GeoLevel.Vibhaag: 8,
  GeoLevel.Bhaag: 7,
  GeoLevel.Nagar: 6,
  GeoLevel.upnagarUpkhanda: 13,
  GeoLevel.Mandal: 4,
  GeoLevel.Graam: 3,
  GeoLevel.Vasti: 2,
  GeoLevel.Shaakhaa: 1,
};

///////////////////////////////////////////////// NODE ////////////////////////////////////////////////

class GeoHierarchyNode {
  final GeoLevel level;
  final String levelName;
  final String levelIdKey;
  final GeoLevel? Function(GeoHierarchyState state)? parentResolver;

  const GeoHierarchyNode({
    required this.level,
    required this.levelName,
    required this.levelIdKey,
    this.parentResolver,
  });
}

final baseHierarchy = [
  GeoHierarchyNode(
    level: GeoLevel.Mahaanagar,
    levelName: 'Mahaanagar',
    levelIdKey: 'MahaanagarLevelID',
  ),

  GeoHierarchyNode(
    level: GeoLevel.Vibhaag,
    levelName: 'Vibhaag',
    levelIdKey: 'VibhaagLevelID',
    parentResolver: (state) {
      /// NO MAHAANAGAR SELECTED
      /// LOAD ROOT VIBHAAG
      if (!state.hasSelection(GeoLevel.Mahaanagar)) {
        return null;
      }

      return GeoLevel.Mahaanagar;
    },
  ),

  GeoHierarchyNode(
    level: GeoLevel.Bhaag,
    levelName: 'Bhaag',
    levelIdKey: 'BhaagLevelID',
    parentResolver: (_) => GeoLevel.Vibhaag,
  ),

  GeoHierarchyNode(
    level: GeoLevel.Nagar,
    levelName: 'Nagar',
    levelIdKey: 'NagarLevelID',
    parentResolver: (_) => GeoLevel.Bhaag,
  ),

  GeoHierarchyNode(
    level: GeoLevel.upnagarUpkhanda,
    levelName: 'upnagarUpkhanda',
    levelIdKey: 'UpaNagarLevelID',
    parentResolver: (_) => GeoLevel.Nagar,
  ),

  /// DYNAMIC PARENT
  GeoHierarchyNode(
    level: GeoLevel.Mandal,
    levelName: 'Mandal',
    levelIdKey: 'MandalLevelID',
    parentResolver: (state) {
      if (state.hasSelection(GeoLevel.upnagarUpkhanda)) {
        return GeoLevel.upnagarUpkhanda;
      }

      return GeoLevel.Nagar;
    },
  ),

  /// DYNAMIC PARENT
  GeoHierarchyNode(
    level: GeoLevel.Vasti,
    levelName: 'Vasti',
    levelIdKey: 'VastiLevelID',
    parentResolver: (state) {
      if (state.hasSelection(GeoLevel.upnagarUpkhanda)) {
        return GeoLevel.upnagarUpkhanda;
      }

      return GeoLevel.Nagar;
    },
  ),

  GeoHierarchyNode(
    level: GeoLevel.Graam,
    levelName: 'Graam',
    levelIdKey: 'GraamLevelID',
    parentResolver: (_) => GeoLevel.Mandal,
  ),
];

final shakhaaNode = GeoHierarchyNode(
  level: GeoLevel.Shaakhaa,
  levelName: 'Shaakhaa',
  levelIdKey: 'ShaakhaaLevelID',
  parentResolver: (state) {
    /// PRIORITY TO VASTI

    if (state.hasSelection(GeoLevel.Vasti)) {
      return GeoLevel.Vasti;
    }

    /// OTHERWISE GRAAM

    if (state.hasSelection(GeoLevel.Graam)) {
      return GeoLevel.Graam;
    }

    return null;
  },
);

GeoHierarchyController createGeoController({
  GeoLevel startLevel = GeoLevel.Mahaanagar,
  DynamicDropdownFeature? fromCacheNamespace,
  Set<GeoLevel> sankalpitLevels = const {},
}) {
  final fullHierarchy = [
    ...baseHierarchy,
    shakhaaNode,
  ];

  // 1. Find the starting level index
  final startIdx = fullHierarchy.indexWhere((e) => e.level == startLevel);
  final activeNodes = startIdx != -1 ? fullHierarchy.sublist(startIdx) : fullHierarchy;

  // 2. Clone the first node so it becomes the ROOT (no parentResolver)
  // ONLY for this controller instance!
  final rootNode = GeoHierarchyNode(
    level: activeNodes.first.level,
    levelName: activeNodes.first.levelName,
    levelIdKey: activeNodes.first.levelIdKey,
    parentResolver: (_) => null, // Root for this screen has no parent
  );

  return GeoHierarchyController(
    hierarchy: [
      rootNode,
      ...activeNodes.sublist(1), // Child levels keep their strict parent resolvers
    ],
    fromCacheNamespace: fromCacheNamespace,
    sankalpitLevels: sankalpitLevels,
  );
}

////////////////////////////////////////////// CONTROLLER /////////////////////////////////////////////

class GeoHierarchyController extends ChangeNotifier {
  final List<GeoHierarchyNode> hierarchy;
  final DynamicDropdownFeature? fromCacheNamespace; // NEW
  final Set<GeoLevel> _sankalpitLevels;

  GeoHierarchyController({
    required this.hierarchy,
    this.fromCacheNamespace,
    Set<GeoLevel> sankalpitLevels = const {},
  }) : _sankalpitLevels = Set<GeoLevel>.from(sankalpitLevels);

  void registerSankalpitLevel(GeoLevel level, bool isSankalpit) {
    if (isSankalpit) {
      _sankalpitLevels.add(level);
    }
  }

  final GeoHierarchyState state = GeoHierarchyState();

  DropDownModel? ctrlUserData;

  int? ctrlUserLevelId;

  String? userGeoUnitId;

  ////////////////////////////////////////////

  Future<void> initialize(DropDownModel dm, {GeoLevel startFromLevel = GeoLevel.Mahaanagar, GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all}) async {
    ctrlUserData = dm;

    ctrlUserLevelId = dm.levelID;

    userGeoUnitId = (dm.geoUnitID ?? 0).toString();

    await loadHierarchyForUser(startFromLevel: startFromLevel, fetchMode: fetchMode);
  }

  ////////////////////////////////////////////

  void setSelectedValue({
    required GeoLevel level,
    required String? id,
    String? name,
  }) {
    state.selectedValues[level] = id;

    state.selectedNames[level] = name;

    if (id != null && id.isNotEmpty) {
      state.selectedMultiValues[level] = [id];
    } else {
      state.selectedMultiValues.remove(level);
    }
  }

  GeoLevel? _mapLevelIdToGeoLevel(int? levelId) {
    switch (levelId) {
      case 9:
        return GeoLevel.Mahaanagar;

      case 8:
        return GeoLevel.Vibhaag;

      case 7:
        return GeoLevel.Bhaag;

      case 6:
        return GeoLevel.Nagar;

      case 13:
        return GeoLevel.upnagarUpkhanda;

      case 4:
        return GeoLevel.Mandal;

      case 3:
        return GeoLevel.Graam;

      case 2:
        return GeoLevel.Vasti;

      case 1:
        return GeoLevel.Shaakhaa;

      default:
        return null;
    }
  }

  bool isLevelLocked(GeoLevel level) {
    final restrictedLevel = _mapLevelIdToGeoLevel(ctrlUserLevelId);

    if (restrictedLevel == null) {
      return false;
    }

    final lockedLevels = {
      GeoLevel.Mahaanagar: [
        GeoLevel.Mahaanagar,
      ],
      GeoLevel.Vibhaag: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
      ],
      GeoLevel.Bhaag: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
      ],
      GeoLevel.Nagar: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
      ],
      GeoLevel.upnagarUpkhanda: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
      ],
      GeoLevel.Mandal: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
        GeoLevel.Mandal,
      ],
      GeoLevel.Graam: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
        GeoLevel.Mandal,
        GeoLevel.Graam,
      ],
      GeoLevel.Vasti: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
        GeoLevel.Vasti,
      ],
      GeoLevel.Shaakhaa: [
        GeoLevel.Mahaanagar,
        GeoLevel.Vibhaag,
        GeoLevel.Bhaag,
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
        GeoLevel.Mandal,
        GeoLevel.Graam,
        GeoLevel.Vasti,
        GeoLevel.Shaakhaa,
      ],
    };

    return lockedLevels[restrictedLevel]?.contains(level) ?? false;
  }

  String? _resolveSelectedName({required GeoLevel level, required List<GeoUnitMasterBAL> items, required String? selectedId}) {
    if (selectedId == null) {
      return null;
    }

    try {
      return items.firstWhere((e) => e.geoUnitID.toString() == selectedId).localizedGeoUnitName;
    } catch (_) {
      return null;
    }
  }

  String? _resolveSelectedValue({required GeoLevel level, required String? trailValue}) {
    final currentLevel = _mapLevelIdToGeoLevel(ctrlUserLevelId);

    /// CURRENT USER LEVEL
    if (currentLevel == level) {
      return userGeoUnitId;
    }

    /// PARENT LEVELS
    return (trailValue?.isNotEmpty ?? false) ? trailValue : null;
  }

  Future<void> _loadAndSetLevel({
    required GeoLevel level,
    required String? trailValue,
    GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all,
  }) async {
    /// LOAD ITEMS
    await loadLevel(level, fetchMode: fetchMode);

    /// RESOLVE ID
    final resolvedId = _resolveSelectedValue(level: level, trailValue: trailValue);

    /// RESOLVE NAME
    final resolvedName = _resolveSelectedName(level: level, items: state.items[level] ?? [], selectedId: resolvedId);

    /// SET BOTH
    setSelectedValue(level: level, id: resolvedId, name: resolvedName);
  }

  Future<void> loadHierarchyForUser({GeoLevel startFromLevel = GeoLevel.Mahaanagar, GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all}) async {
    try {
      print("Loading hierarchy for user with level ID: $ctrlUserLevelId and geo unit ID: $userGeoUnitId and fetchMode: $fetchMode");
      if (hierarchy.isEmpty) return;

      // Clear starting from this controller's root level
      state.selectedMultiValues.clear();
      clearBelow(hierarchy.first.level);
      final selection = prepareSelection(ctrlUserData!);

      if (_hasLevel(GeoLevel.Mahaanagar))
        await _loadAndSetLevel(
          level: GeoLevel.Mahaanagar,
          trailValue: selection.mahaanagar,
          fetchMode: fetchMode,
        );

      if (_hasLevel(GeoLevel.Vibhaag))
        await _loadAndSetLevel(
          level: GeoLevel.Vibhaag,
          trailValue: selection.vibhaag,
          fetchMode: fetchMode,
        );

      if (_hasLevel(GeoLevel.Bhaag))
        await _loadAndSetLevel(
          level: GeoLevel.Bhaag,
          trailValue: selection.bhaag,
          fetchMode: fetchMode,
        );

      if (_hasLevel(GeoLevel.Nagar))
        await _loadAndSetLevel(
          level: GeoLevel.Nagar,
          trailValue: selection.nagar,
          fetchMode: fetchMode,
        );

      // }
      // if (_isRestrictedAt(7)) return;

      /// UPNAGAR

      if (_hasLevel(GeoLevel.upnagarUpkhanda)) {
        await loadLevel(GeoLevel.upnagarUpkhanda, fetchMode: fetchMode);

        final hasUpnagar = state.items[GeoLevel.upnagarUpkhanda]?.isNotEmpty ?? false;

        if (hasUpnagar) {
          final resolvedId = _resolveSelectedValue(
            level: GeoLevel.upnagarUpkhanda,
            trailValue: selection.upnagar,
          );

          final resolvedName = _resolveSelectedName(
            level: GeoLevel.upnagarUpkhanda,
            items: state.items[GeoLevel.upnagarUpkhanda] ?? [],
            selectedId: resolvedId,
          );
          // if (shouldLoadLevel(GeoLevel.upnagarUpkhanda)) {
          setSelectedValue(
            level: GeoLevel.upnagarUpkhanda,
            id: resolvedId,
            name: resolvedName,
          );
          // if (_isRestrictedAt(6)) return;
          // }
        }
      }

      /// MANDAL

      if (_hasLevel(GeoLevel.Mandal)) await _loadAndSetLevel(level: GeoLevel.Mandal, trailValue: selection.mandal, fetchMode: fetchMode);

      /// GRAAM

      if (_hasLevel(GeoLevel.Graam)) await _loadAndSetLevel(level: GeoLevel.Graam, trailValue: selection.graam, fetchMode: fetchMode);

      /// VASTI

      if (_hasLevel(GeoLevel.Vasti)) await _loadAndSetLevel(level: GeoLevel.Vasti, trailValue: selection.vasti, fetchMode: fetchMode);

      /// SHAKHAA

      if (_hasLevel(GeoLevel.Shaakhaa) && shouldLoadLevel(GeoLevel.Shaakhaa)) await _loadAndSetLevel(level: GeoLevel.Shaakhaa, trailValue: selection.shakhaa, fetchMode: fetchMode);

      // if (_isRestrictedAt(2)) return;

      notifyListeners();
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadRootTopsOnly({GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all}) async {
    state.items.clear();
    state.selectedValues.clear();
    state.selectedNames.clear();
    state.selectedMultiValues.clear();

    notifyListeners();

    await loadLevel(GeoLevel.Mahaanagar, fetchMode: fetchMode);
    await loadLevel(GeoLevel.Vibhaag, fetchMode: fetchMode);

    notifyListeners();
  }

  ////////////////////////////////////////////

  bool _isRestrictedAt(int level) {
    return ctrlUserLevelId == level;
  }

  ////////////////////////////////////////////

  Future<void> loadLevel(GeoLevel level, {GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all, bool isSankalpit = false}) async {
    // If this controller doesn't manage this level (e.g. Mahaanagar in a Bhaag-level screen), exit
    if (!_hasLevel(level)) return;

    /// DO NOT LOAD SHAAKHAA
    /// UNTIL GRAAM OR VASTI IS SELECTED

    if (level == GeoLevel.Shaakhaa) {
      final hasGraam = (state.selectedValues[GeoLevel.Graam]?.isNotEmpty ?? false);
      final hasVasti = (state.selectedValues[GeoLevel.Vasti]?.isNotEmpty ?? false);

      if (!hasGraam && !hasVasti) {
        state.items.remove(GeoLevel.Shaakhaa);
        state.selectedValues.remove(GeoLevel.Shaakhaa);
        state.selectedNames.remove(GeoLevel.Shaakhaa);

        notifyListeners();
        return;
      }
    }

    final node = hierarchy.firstWhere((e) => e.level == level);

    String parentId = '';

    String parentType = '';

    GeoLevel? parentLevel = node.parentResolver?.call(state);

    if (parentLevel != null) {
      parentId = state.selectedValues[parentLevel] ?? '';

      parentType = hierarchy.firstWhere((e) => e.level == parentLevel).levelName;
    }

    final data = await _fetchData(
      node,
      parentId,
      parentType,
      fetchMode,
      isSankalpit: isSankalpit,
    );

    state.items[level] = data;

    notifyListeners();
  }

  ////////////////////////////////////////////

  Future<List<GeoUnitMasterBAL>> _fetchData(GeoHierarchyNode node, String parentId, String parentType, GeoHierarchyFetchMode fetchMode, {bool isSankalpit = false}) async {
    final levelId = Statics.levels[node.levelIdKey].toString();

    switch (fetchMode) {
      //////////////////////////////////////////
      /// ALL NORMAL DATA
      //////////////////////////////////////////

      case GeoHierarchyFetchMode.all:
        return await Statics.getGeoUnitsByLevelAndParent(
          levelId,
          parentId,
          parentType,
          '',
          isAbhiyaan: false,
          isSankalpit: isSankalpit,
        );

      //////////////////////////////////////////
      /// MANDAL ONLY TRAIL
      //////////////////////////////////////////

      case GeoHierarchyFetchMode.mandalOnly:
        return await Statics.getGeoUnitsByLevelAndParentForMandal(
          levelId,
          parentId,
          parentType,
          '',
        );

      //////////////////////////////////////////
      /// VASTI ONLY TRAIL
      //////////////////////////////////////////

      case GeoHierarchyFetchMode.vastiOnly:
        return await Statics.getGeoUnitsByLevelAndParentForVasti(
          levelId,
          parentId,
          parentType,
          '',
        );

      //////////////////////////////////////////
      /// SHAAKHAA ONLY TRAIL
      //////////////////////////////////////////

      case GeoHierarchyFetchMode.shaakhaaOnly:
        return await Statics.getGeoUnitsByLevelAndParentForShaakhaa(
          levelId,
          parentId,
          parentType,
          '',
        );

      //////////////////////////////////////////
      /// UPNAGAR ONLY TRAIL
      //////////////////////////////////////////

      case GeoHierarchyFetchMode.upnagarOnly:
        return await Statics.getGeoUnitsByLevelAndParentForUpnagar(
          levelId,
          parentId,
          parentType,
          '',
        );

      case GeoHierarchyFetchMode.fromCache:
        assert(fromCacheNamespace != null, 'fromCacheNamespace must be set to use GeoUnitMemoryCache');
        debugPrint("fromCacheNamespace >>>>>>>>>>> ${fromCacheNamespace?.name}");
        return await GeoUnitMemoryCache.instance.filterByLevelAndParent(
          namespace: fromCacheNamespace!,
          levelID: levelId,
          parentID: parentId,
          parentType: parentType,
        );
    }
  }

  ////////////////////////////////////////////

  Future<void> onDropdownChanged({required GeoLevel level, required String? value, GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all, bool isSankalpit = false}) async {
    /// SAVE SELECTION
    final selectedItem = state.items[level]?.firstWhere((e) => e.geoUnitID.toString() == value);

    setSelectedValue(level: level, id: value, name: selectedItem?.localizedGeoUnitName);

    /// CLEAR BELOW LEVEL
    clearBelow(level);

    /// SPECIAL CASE

    if (level == GeoLevel.Nagar) {
      /// LOAD UPNAGAR
      await loadLevel(GeoLevel.upnagarUpkhanda, fetchMode: fetchMode);

      // final hasUpnagar = state.items[GeoLevel.upnagar]?.isNotEmpty ?? false;

      // if (!hasUpnagar) {
      await loadLevel(GeoLevel.Mandal, fetchMode: fetchMode);

      await loadLevel(GeoLevel.Vasti, fetchMode: fetchMode);
      // }
    }

    ////////////////////////////////////////

    else if (level == GeoLevel.upnagarUpkhanda) {
      await loadLevel(GeoLevel.Mandal, fetchMode: fetchMode);

      await loadLevel(GeoLevel.Vasti, fetchMode: fetchMode);
    }

    ////////////////////////////////////////

    else if (level == GeoLevel.Mandal) {
      await loadLevel(GeoLevel.Graam, fetchMode: fetchMode);
    }

    ////////////////////////////////////////

    else if (level == GeoLevel.Graam || level == GeoLevel.Vasti) {
      if (_hasLevel(GeoLevel.Shaakhaa)) {
        await loadLevel(GeoLevel.Shaakhaa, isSankalpit: isSankalpit, fetchMode: fetchMode);
      }
    }
    ////////////////////////////////////////

    else {
      final currentIndex = GeoLevel.values.indexOf(level);

      if (currentIndex + 1 < GeoLevel.values.length) {
        final nextLevel = GeoLevel.values[currentIndex + 1];

        await loadLevel(nextLevel, fetchMode: fetchMode);
      }
    }

    notifyListeners();
  }

  Future<List<GeoUnitMasterBAL>> _fetchDataForParents(
    GeoHierarchyNode node,
    List<({String parentId, String parentType})> parents,
    GeoHierarchyFetchMode fetchMode, {
    bool isSankalpit = false,
  }) async {
    if (parents.isEmpty) {
      return await _fetchData(
        node,
        '',
        '',
        fetchMode,
        isSankalpit: isSankalpit,
      );
    }

    final results = await Future.wait(
      parents.map(
        (p) => _fetchData(
          node,
          p.parentId,
          p.parentType,
          fetchMode,
          isSankalpit: isSankalpit,
        ),
      ),
    );

    final seenIds = <int?>{};
    final merged = <GeoUnitMasterBAL>[];
    for (final list in results) {
      for (final item in list) {
        if (seenIds.add(item.geoUnitID)) {
          merged.add(item);
        }
      }
    }
    return merged;
  }

  /// Returns `null` when a required parent level has no selection (meaning the
  /// child level should be cleared), or a list (possibly empty for root levels)
  /// of `(parentId, parentType)` pairs to query.
  List<({String parentId, String parentType})>? _resolveMultiParentsForLevel(GeoLevel level) {
    if (hierarchy.isNotEmpty && hierarchy.first.level == level) {
      return const [];
    }

    switch (level) {
      case GeoLevel.Mahaanagar:
        return const [];

      case GeoLevel.Vibhaag:
        if (_hasLevel(GeoLevel.Mahaanagar)) {
          final mahaanagars = state.selectedMultiValues[GeoLevel.Mahaanagar] ?? const [];
          if (mahaanagars.isNotEmpty) {
            return mahaanagars.map((id) => (parentId: id, parentType: 'Mahaanagar')).toList();
          }
        }
        return const [];

      case GeoLevel.Bhaag:
        final vibhaags = state.selectedMultiValues[GeoLevel.Vibhaag] ?? const [];
        if (vibhaags.isEmpty) return null;
        return vibhaags.map((id) => (parentId: id, parentType: 'Vibhaag')).toList();

      case GeoLevel.Nagar:
        final bhaags = state.selectedMultiValues[GeoLevel.Bhaag] ?? const [];
        if (bhaags.isEmpty) return null;
        return bhaags.map((id) => (parentId: id, parentType: 'Bhaag')).toList();

      case GeoLevel.upnagarUpkhanda:
        final nagars = state.selectedMultiValues[GeoLevel.Nagar] ?? const [];
        if (nagars.isEmpty) return null;
        return nagars.map((id) => (parentId: id, parentType: 'Nagar')).toList();

      case GeoLevel.Mandal:
      case GeoLevel.Vasti:
        final nagars = state.selectedMultiValues[GeoLevel.Nagar] ?? const [];
        if (nagars.isEmpty) return null;
        final upnagars = state.selectedMultiValues[GeoLevel.upnagarUpkhanda] ?? const [];
        if (upnagars.isEmpty) {
          return nagars.map((id) => (parentId: id, parentType: 'Nagar')).toList();
        }
        // Selected Upnagars narrow their parent Nagars, while any selected
        // Nagars without Upnagars keep their direct children.
        final nagarsWithUpnagars = (state.items[GeoLevel.upnagarUpkhanda] ?? const <GeoUnitMasterBAL>[]).map((e) => e.parentNagarID?.toString()).whereType<String>().toSet();
        return [
          ...upnagars.map((id) => (parentId: id, parentType: 'upnagarUpkhanda')),
          ...nagars.where((id) => !nagarsWithUpnagars.contains(id)).map((id) => (parentId: id, parentType: 'Nagar')),
        ];

      case GeoLevel.Graam:
        final mandals = state.selectedMultiValues[GeoLevel.Mandal] ?? const [];
        if (mandals.isEmpty) return null;
        return mandals.map((id) => (parentId: id, parentType: 'Mandal')).toList();

      case GeoLevel.Shaakhaa:
        final graams = state.selectedMultiValues[GeoLevel.Graam] ?? const [];
        final vastis = state.selectedMultiValues[GeoLevel.Vasti] ?? const [];
        if (graams.isEmpty && vastis.isEmpty) return null;
        return [
          ...graams.map((id) => (parentId: id, parentType: 'Graam')),
          ...vastis.map((id) => (parentId: id, parentType: 'Vasti')),
        ];
    }
  }

  void _clearSingleLevel(GeoLevel level) {
    state.items.remove(level);
    state.selectedValues.remove(level);
    state.selectedNames.remove(level);
    state.selectedMultiValues.remove(level);
  }

  Future<void> _loadMultiLevel(
    GeoLevel level, {
    GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all,
    bool isSankalpit = false,
  }) async {
    if (!_hasLevel(level)) return;

    final parents = _resolveMultiParentsForLevel(level);
    if (parents == null) {
      _clearSingleLevel(level);
      return;
    }

    final node = hierarchy.firstWhere((e) => e.level == level);
    final data = await _fetchDataForParents(
      node,
      parents,
      fetchMode,
      isSankalpit: isSankalpit || _sankalpitLevels.contains(level),
    );

    if (data.isEmpty) {
      _clearSingleLevel(level);
      return;
    }

    state.items[level] = data;
    final validIds = data.map((e) => e.geoUnitID.toString()).toSet();
    final existing = state.selectedMultiValues[level] ?? const [];
    final pruned = existing.where((id) => validIds.contains(id)).toList();

    if (pruned.isEmpty) {
      state.selectedMultiValues.remove(level);
      state.selectedValues.remove(level);
      state.selectedNames.remove(level);
    } else {
      state.selectedMultiValues[level] = pruned;
      if (pruned.length == 1) {
        final match = data.firstWhere((e) => e.geoUnitID.toString() == pruned.first);
        state.selectedValues[level] = pruned.first;
        state.selectedNames[level] = match.localizedGeoUnitName;
      } else {
        state.selectedValues.remove(level);
        state.selectedNames.remove(level);
      }
    }
  }

  Future<void> _cascadeReloadMultiFrom(
    GeoLevel changedLevel, {
    GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all,
    bool isSankalpit = false,
  }) async {
    switch (changedLevel) {
      case GeoLevel.Mahaanagar:
        await _loadMultiLevel(GeoLevel.Vibhaag, fetchMode: fetchMode, isSankalpit: isSankalpit);
        await _cascadeReloadMultiFrom(GeoLevel.Vibhaag, fetchMode: fetchMode, isSankalpit: isSankalpit);
        break;

      case GeoLevel.Vibhaag:
        await _loadMultiLevel(GeoLevel.Bhaag, fetchMode: fetchMode, isSankalpit: isSankalpit);
        await _cascadeReloadMultiFrom(GeoLevel.Bhaag, fetchMode: fetchMode, isSankalpit: isSankalpit);
        break;

      case GeoLevel.Bhaag:
        await _loadMultiLevel(GeoLevel.Nagar, fetchMode: fetchMode, isSankalpit: isSankalpit);
        await _cascadeReloadMultiFrom(GeoLevel.Nagar, fetchMode: fetchMode, isSankalpit: isSankalpit);
        break;

      case GeoLevel.Nagar:
        await _loadMultiLevel(GeoLevel.upnagarUpkhanda, fetchMode: fetchMode, isSankalpit: isSankalpit);
        await _cascadeReloadMultiFrom(GeoLevel.upnagarUpkhanda, fetchMode: fetchMode, isSankalpit: isSankalpit);
        break;

      case GeoLevel.upnagarUpkhanda:
        await Future.wait([
          _loadMultiLevel(GeoLevel.Mandal, fetchMode: fetchMode, isSankalpit: isSankalpit),
          _loadMultiLevel(GeoLevel.Vasti, fetchMode: fetchMode, isSankalpit: isSankalpit),
        ]);
        await _cascadeReloadMultiFrom(GeoLevel.Mandal, fetchMode: fetchMode, isSankalpit: isSankalpit);
        break;

      case GeoLevel.Mandal:
        await _loadMultiLevel(GeoLevel.Graam, fetchMode: fetchMode, isSankalpit: isSankalpit);
        if (_hasLevel(GeoLevel.Shaakhaa)) {
          await _loadMultiLevel(GeoLevel.Shaakhaa, fetchMode: fetchMode, isSankalpit: isSankalpit);
        }
        break;

      case GeoLevel.Graam:
      case GeoLevel.Vasti:
        if (_hasLevel(GeoLevel.Shaakhaa)) {
          await _loadMultiLevel(GeoLevel.Shaakhaa, fetchMode: fetchMode, isSankalpit: isSankalpit);
        }
        break;

      case GeoLevel.Shaakhaa:
        break;
    }
  }

  /// Updates multi-select selections at [level] and cascades child reloads
  /// while pruning any child selections whose parent was deselected.
  Future<void> onMultiDropdownChanged({
    required GeoLevel level,
    required List<String> values,
    GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all,
    bool isSankalpit = false,
  }) async {
    final cleanSet = values.where((e) => e.trim().isNotEmpty).toSet();
    final currentItems = state.items[level] ?? const <GeoUnitMasterBAL>[];
    final orderedSelected = currentItems.isNotEmpty ? currentItems.map((e) => e.geoUnitID.toString()).where((id) => cleanSet.contains(id)).toList() : cleanSet.toList();

    if (orderedSelected.isEmpty) {
      state.selectedMultiValues.remove(level);
      state.selectedValues.remove(level);
      state.selectedNames.remove(level);
    } else {
      state.selectedMultiValues[level] = orderedSelected;
      if (orderedSelected.length == 1) {
        final match = currentItems.cast<GeoUnitMasterBAL?>().firstWhere(
              (e) => e?.geoUnitID.toString() == orderedSelected.first,
              orElse: () => null,
            );
        state.selectedValues[level] = orderedSelected.first;
        state.selectedNames[level] = match?.localizedGeoUnitName;
      } else {
        state.selectedValues.remove(level);
        state.selectedNames.remove(level);
      }
    }

    notifyListeners();

    await _cascadeReloadMultiFrom(
      level,
      fetchMode: fetchMode,
      isSankalpit: isSankalpit,
    );

    notifyListeners();
  }

  bool _hasLevel(GeoLevel level) {
    return hierarchy.any(
      (e) => e.level == level,
    );
  }

  ////////////////////////////////////////////

  void clearBelow(GeoLevel level) {
    final currentIndex = hierarchy.indexWhere(
      (e) => e.level == level,
    );

    if (currentIndex == -1) {
      return;
    }

    /// CLEAR ALL LOWER LEVELS

    for (int i = currentIndex + 1; i < hierarchy.length; i++) {
      final lvl = hierarchy[i].level;

      state.items.remove(lvl);

      state.selectedValues.remove(lvl);

      state.selectedNames.remove(lvl);

      state.selectedMultiValues.remove(lvl);
    }

    notifyListeners();
  }

  ////////////////////////////////////////////

  bool hasItems(GeoLevel level) => state.items[level]?.isNotEmpty ?? false;

  bool get isUserOwnLevelSelected {
    final userLevel = _mapLevelIdToGeoLevel(ctrlUserLevelId);
    final selected = deepestSelectedLevel ?? deepestSelectedMultiLevel;
    return userLevel != null && selected == userLevel;
  }

  bool get isUserLevelOrBelowSelected {
    final userLevel = _mapLevelIdToGeoLevel(ctrlUserLevelId);
    if (userLevel == null) return true;

    final selected = deepestSelectedLevel ?? deepestSelectedMultiLevel;
    if (selected == null) return false;

    final userIndex = GeoLevel.values.indexOf(userLevel);
    final selectedIndex = GeoLevel.values.indexOf(selected);

    return selectedIndex >= userIndex;
  }

  bool hasItemsAndParentSelected(GeoLevel level) {
    final node = hierarchy.firstWhere((e) => e.level == level);

    final parentLevel = node.parentResolver?.call(state);

    /// NO PARENT REQUIRED (root level, e.g. Mahaanagar)
    if (parentLevel == null) {
      return hasItems(level);
    }

    final parentSelected = state.hasSelection(parentLevel);

    return hasItems(level) && parentSelected;
  }

  bool shouldLoadLevel(GeoLevel level) {
    final currentLevel = _mapLevelIdToGeoLevel(ctrlUserLevelId);

    /// NO RESTRICTION

    if (currentLevel == null) {
      return true;
    }

    /// ALWAYS LOAD ROOTS

    if (13 > (ctrlUserLevelId ?? 0) && (ctrlUserLevelId ?? 0) > 7) {
      return true;
    }

    /// LEVEL 6 (NAGAR)

    if (currentLevel == GeoLevel.Nagar) {
      return [
        GeoLevel.Nagar,
        GeoLevel.upnagarUpkhanda,
        GeoLevel.Mandal,
        GeoLevel.Graam,
        GeoLevel.Vasti,
        GeoLevel.Shaakhaa,
      ].contains(level);
    }

    /// LEVEL 4 (MANDAL)

    if (currentLevel == GeoLevel.Mandal) {
      return [
        GeoLevel.Mandal,
        GeoLevel.Graam,
        GeoLevel.Shaakhaa,
      ].contains(level);
    }

    /// LEVEL 2 (VASTI)

    if (currentLevel == GeoLevel.Vasti) {
      return [
        GeoLevel.Vasti,
        GeoLevel.Shaakhaa,
      ].contains(level);
    }

    /// DEFAULT

    return true;
  }

  GeoLevel? get deepestSelectedLevel {
    GeoLevel? deepest;

    for (final level in GeoLevel.values) {
      final value = state.selectedValues[level];

      if (value != null && value.isNotEmpty) {
        deepest = level;
      }
    }

    return deepest;
  }

  int? get deepestSelectedLevelId {
    final deepest = deepestSelectedLevel;

    if (deepest == null) {
      return null;
    }

    return geoLevelIds[deepest];
  }

  String? get deepestSelectedGeoUnitId {
    final level = deepestSelectedLevel;

    if (level == null) {
      return null;
    }

    return state.selectedValues[level];
  }

  GeoUnitMasterBAL? get deepestSelectedGeoUnitBAL {
    final level = deepestSelectedLevel;

    if (level == null) {
      return null;
    }

    final selectedId = state.selectedValues[level];

    if (state.items[level] == null || state.items[level]?.isEmpty == true) {
      return null;
    }

    final item = state.items[level]?.firstWhere(
      (e) => e.geoUnitID.toString() == selectedId,
      // orElse: () => GeoUnitMasterBAL(),
    );

    return item;
  }

  String? get deepestSelectedGeoUnitName {
    final level = deepestSelectedLevel;

    if (level == null) {
      return null;
    }

    final selectedId = state.selectedValues[level];

    final item = state.items[level]?.firstWhere(
      (e) => e.geoUnitID.toString() == selectedId,
      // orElse: () => GeoUnitMasterBAL(),
    );

    return item?.localizedGeoUnitName ?? "--";
  }

  String? get deepestSelectedLevelName => deepestSelectedLevel?.name;

  GeoHierarchyTrail get hierarchyTrail {
    return GeoHierarchyTrail(
      mahaanagarId: state.selectedValues[GeoLevel.Mahaanagar],
      vibhaagId: state.selectedValues[GeoLevel.Vibhaag],
      bhaagId: state.selectedValues[GeoLevel.Bhaag],
      nagarId: state.selectedValues[GeoLevel.Nagar],
      upnagarId: state.selectedValues[GeoLevel.upnagarUpkhanda],
      mandalId: state.selectedValues[GeoLevel.Mandal],
      graamId: state.selectedValues[GeoLevel.Graam],
      vastiId: state.selectedValues[GeoLevel.Vasti],
      shakhaaId: state.selectedValues[GeoLevel.Shaakhaa],
    );
  }

  GeoHierarchyNameTrail get hierarchyNameTrail {
    return GeoHierarchyNameTrail(
      mahaanagarName: state.selectedNames[GeoLevel.Mahaanagar],
      vibhaagName: state.selectedNames[GeoLevel.Vibhaag],
      bhaagName: state.selectedNames[GeoLevel.Bhaag],
      nagarName: state.selectedNames[GeoLevel.Nagar],
      upnagarName: state.selectedNames[GeoLevel.upnagarUpkhanda],
      mandalName: state.selectedNames[GeoLevel.Mandal],
      graamName: state.selectedNames[GeoLevel.Graam],
      vastiName: state.selectedNames[GeoLevel.Vasti],
      shakhaaName: state.selectedNames[GeoLevel.Shaakhaa],
    );
  }

  String getHierarchyTrail(GeoHierarchyNameTrail trail) {
    final values = <String, String?>{
      'Mahaanagar': trail.mahaanagarName,
      'Vibhaag': trail.vibhaagName,
      'Bhaag': trail.bhaagName,
      'Nagar': trail.nagarName,
      'upnagarUpkhanda': trail.upnagarName,
      'Mandal': trail.mandalName,
      'Graam': trail.graamName,
      'Vasti': trail.vastiName,
      'Shakhaa': trail.shakhaaName,
    };

    const hierarchy = [
      'Mahaanagar',
      'Vibhaag',
      'Bhaag',
      'Nagar',
      'upnagarUpkhanda',
      'Mandal',
      'Graam',
      'Vasti',
      'Shakhaa',
    ];

    bool hasValue(String? value) => value != null && value.trim().isNotEmpty;

    // Keep only selected levels in hierarchy order.
    final selectedLevels = hierarchy.where((level) => hasValue(values[level])).toList();

    if (selectedLevels.isEmpty) return '';

    // Default: last 3 levels (or fewer if not available).
    int start = selectedLevels.length > 3 ? selectedLevels.length - 3 : 0;

    // If the returned trail starts with upnagarUpkhanda,
    // include Nagar as well (making it 4).
    if (start > 0 && selectedLevels[start] == 'upnagarUpkhanda') {
      start--;
    }

    final result = selectedLevels.sublist(start).map((level) => values[level]!).toList();

    return result.join(' -> ');
  }

  ////////////////////////////////////////////

  Future<GeoHierarchyTrail?> getTrailFromGeoUnitId(String geoUnitId) async {
    final data = await Statics.getGeoUnitsByID(geoUnitId);

    if (data == null) {
      return null;
    }

    return GeoHierarchyTrail(
      mahaanagarId: data.levelID == 9 ? data.geoUnitID.toString() : data.parentMahaanagarID?.toString(),
      vibhaagId: data.levelID == 8 ? data.geoUnitID.toString() : data.parentVibhaagID?.toString(),
      bhaagId: data.levelID == 7 ? data.geoUnitID.toString() : data.parentBhaagID?.toString(),
      nagarId: data.levelID == 6 ? data.geoUnitID.toString() : data.parentNagarID?.toString(),
      upnagarId: data.levelID == 13 ? data.geoUnitID.toString() : data.parentUpaNagarID?.toString(),
      mandalId: data.levelID == 4 ? data.geoUnitID.toString() : data.parentMandalID?.toString(),
      graamId: data.levelID == 3 ? data.geoUnitID.toString() : data.parentGraamID?.toString(),
      vastiId: data.levelID == 2 ? data.geoUnitID.toString() : data.parentVastiID?.toString(),
      shakhaaId: data.levelID == 1 ? data.geoUnitID.toString() : null,
    );
  }

  Future<void> setHierarchyFromTrail({required GeoHierarchyTrail trail, GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all, bool setMahanagar = true}) async {
    /// CLEAR OLD STATE

    state.items.clear();

    state.selectedValues.clear();

    state.selectedNames.clear();

    state.selectedMultiValues.clear();

    notifyListeners();

    /// MAHAANAGAR
    if (setMahanagar && trail.mahaanagarId != null && trail.mahaanagarId!.isNotEmpty) {
      await loadLevel(
        GeoLevel.Mahaanagar,
        fetchMode: fetchMode,
      );

      final selectedItem = state.items[GeoLevel.Mahaanagar]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.mahaanagarId,
      );

      setSelectedValue(
        level: GeoLevel.Mahaanagar,
        id: trail.mahaanagarId,
        name: selectedItem?.localizedGeoUnitName,
      );
    }

    /// VIBHAAG
    if (trail.vibhaagId != null && trail.vibhaagId!.isNotEmpty) {
      await loadLevel(
        GeoLevel.Vibhaag,
        fetchMode: fetchMode,
      );

      final selectedItem = state.items[GeoLevel.Vibhaag]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.vibhaagId,
      );

      setSelectedValue(
        level: GeoLevel.Vibhaag,
        id: trail.vibhaagId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.Bhaag,
        fetchMode: fetchMode,
      );
    }

    /// BHAAG
    if (_hasLevel(GeoLevel.Bhaag) && trail.bhaagId != null && trail.bhaagId!.isNotEmpty) {
      // If Vibhaag is not part of this hierarchy, load Bhaag directly
      if (!_hasLevel(GeoLevel.Vibhaag)) {
        await loadLevel(GeoLevel.Bhaag, fetchMode: fetchMode);
      }

      final selectedItem = state.items[GeoLevel.Bhaag]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.bhaagId,
      );

      setSelectedValue(
        level: GeoLevel.Bhaag,
        id: trail.bhaagId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      if (_hasLevel(GeoLevel.Nagar)) {
        await loadLevel(GeoLevel.Nagar, fetchMode: fetchMode);
      }
    }

    /// NAGAR
    if (trail.nagarId != null && trail.nagarId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.Nagar]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.nagarId,
      );

      setSelectedValue(
        level: GeoLevel.Nagar,
        id: trail.nagarId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.upnagarUpkhanda,
        fetchMode: fetchMode,
      );
      await loadLevel(
        GeoLevel.Mandal,
        fetchMode: fetchMode,
      );
      await loadLevel(
        GeoLevel.Vasti,
        fetchMode: fetchMode,
      );
    }

    /// UPNAGAR
    if (trail.upnagarId != null && trail.upnagarId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.upnagarUpkhanda]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.upnagarId,
      );

      setSelectedValue(
        level: GeoLevel.upnagarUpkhanda,
        id: trail.upnagarId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.Mandal,
        fetchMode: fetchMode,
      );
      await loadLevel(
        GeoLevel.Vasti,
        fetchMode: fetchMode,
      );
    }

    /// MANDAL
    if (trail.mandalId != null && trail.mandalId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.Mandal]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.mandalId,
      );

      setSelectedValue(
        level: GeoLevel.Mandal,
        id: trail.mandalId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.Graam,
        fetchMode: fetchMode,
      );
    }

    /// GRAAM
    if (trail.graamId != null && trail.graamId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.Graam]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.graamId,
      );

      setSelectedValue(
        level: GeoLevel.Graam,
        id: trail.graamId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.Shaakhaa,
        fetchMode: fetchMode,
      );
    }

    /// VASTI
    if (trail.vastiId != null && trail.vastiId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.Vasti]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.vastiId,
      );

      setSelectedValue(
        level: GeoLevel.Vasti,
        id: trail.vastiId,
        name: selectedItem?.localizedGeoUnitName,
      );

      ///LOADING NEXT DROPDOWN
      await loadLevel(
        GeoLevel.Shaakhaa,
        fetchMode: fetchMode,
      );
    }

    /// SHAAKHAA
    if (trail.shakhaaId != null && trail.shakhaaId!.isNotEmpty) {
      final selectedItem = state.items[GeoLevel.Shaakhaa]?.firstWhere(
        (e) => e.geoUnitID.toString() == trail.shakhaaId,
      );

      setSelectedValue(
        level: GeoLevel.Shaakhaa,
        id: trail.shakhaaId,
        name: selectedItem?.localizedGeoUnitName,
      );
    }

    notifyListeners();
  }

  /// Resolves the hierarchy trail for [geoUnitId] and populates all dropdown
  /// levels and selected values via [setHierarchyFromTrail].
  ///
  /// Returns the resolved [GeoHierarchyTrail], or `null` if [geoUnitId] is
  /// null/empty/`'0'` or no matching GeoUnit is found.
  Future<GeoHierarchyTrail?> setHierarchyFromGeoUnitId({
    required String? geoUnitId,
    GeoHierarchyFetchMode fetchMode = GeoHierarchyFetchMode.all,
    bool setMahanagar = true,
  }) async {
    final cleanId = geoUnitId?.trim() ?? '';
    if (cleanId.isEmpty || cleanId == '0' || cleanId.toLowerCase() == 'null') {
      return null;
    }

    final trail = await getTrailFromGeoUnitId(cleanId);
    if (trail == null) {
      return null;
    }

    await setHierarchyFromTrail(
      trail: trail,
      fetchMode: fetchMode,
      setMahanagar: setMahanagar,
    );
    return trail;
  }

  ////////////////////////////////////////////

  List<GeoUnitMasterBAL> getItems(
    GeoLevel level,
  ) {
    return state.items[level] ?? [];
  }

  ////////////////////////////////////////////

  String? getSelectedValue(
    GeoLevel level,
  ) {
    return state.selectedValues[level];
  }

  List<String> getSelectedMultiValues(GeoLevel level) {
    return List<String>.unmodifiable(state.selectedMultiValues[level] ?? const []);
  }

  /// Effective leaf GeoUnit IDs for multi-select search: falls back up the
  /// hierarchy when deeper levels have no selection, and combines `Graam`/`Mandal`
  /// with `Vasti` when both rural and urban branches are selected.
  List<String> get deepestSelectedMultiGeoUnitIds {
    final shakhaa = state.selectedMultiValues[GeoLevel.Shaakhaa] ?? const [];
    if (shakhaa.isNotEmpty) return List<String>.from(shakhaa);

    final graam = state.selectedMultiValues[GeoLevel.Graam] ?? const [];
    final mandal = state.selectedMultiValues[GeoLevel.Mandal] ?? const [];
    final vasti = state.selectedMultiValues[GeoLevel.Vasti] ?? const [];

    if (graam.isNotEmpty || mandal.isNotEmpty || vasti.isNotEmpty) {
      final rural = graam.isNotEmpty ? graam : mandal;
      return {...rural, ...vasti}.toList();
    }

    for (final level in const [
      GeoLevel.upnagarUpkhanda,
      GeoLevel.Nagar,
      GeoLevel.Bhaag,
      GeoLevel.Vibhaag,
      GeoLevel.Mahaanagar,
    ]) {
      final selected = state.selectedMultiValues[level] ?? const [];
      if (selected.isNotEmpty) {
        return List<String>.from(selected);
      }
    }

    return const [];
  }

  String? get deepestSelectedMultiGeoUnitId {
    final ids = deepestSelectedMultiGeoUnitIds;
    if (ids.isEmpty) return null;
    return ids.join(',');
  }

  GeoLevel? get deepestSelectedMultiLevel {
    GeoLevel? deepest;
    for (final level in GeoLevel.values) {
      if (state.selectedMultiValues[level]?.isNotEmpty ?? false) {
        deepest = level;
      }
    }
    return deepest;
  }

  int? get deepestSelectedMultiLevelId {
    final deepest = deepestSelectedMultiLevel;
    return deepest == null ? null : geoLevelIds[deepest];
  }

  String? get deepestSelectedMultiLevelName => deepestSelectedMultiLevel?.name;

  List<GeoUnitMasterBAL> get deepestSelectedMultiGeoUnitBALs {
    final result = <GeoUnitMasterBAL>[];
    final ids = deepestSelectedMultiGeoUnitIds;
    if (ids.isEmpty) return result;
    final idSet = ids.toSet();
    final seen = <int?>{};
    for (final level in GeoLevel.values) {
      for (final item in state.items[level] ?? const <GeoUnitMasterBAL>[]) {
        if (idSet.contains(item.geoUnitID.toString()) && seen.add(item.geoUnitID)) {
          result.add(item);
        }
      }
    }
    return result;
  }

  List<String> get deepestSelectedMultiGeoUnitNames {
    return deepestSelectedMultiGeoUnitBALs.map((e) => e.localizedGeoUnitName).toList();
  }
}

//////////////////////////////////////////////// WIDGET ///////////////////////////////////////////////

class GeoDropdownWidget extends StatelessWidget {
  final GeoLevel level;
  final String title;
  final GeoHierarchyController controller;
  final String? Function(dynamic)? validator;
  final void Function(dynamic)? onChanged;
  final void Function(dynamic)? onSaved;
  final GeoHierarchyFetchMode fetchMode;
  final InputDecoration? decoration;
  final TextStyle Function(GeoUnitMasterBAL item)? itemTextStyle;
  final bool? isDisabled;
  final bool isSankalpit;
  final bool isRequired;

  const GeoDropdownWidget({
    super.key,
    required this.level,
    required this.title,
    required this.controller,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.isDisabled,
    this.decoration,
    this.itemTextStyle,
    this.fetchMode = GeoHierarchyFetchMode.all,
    this.isSankalpit = false,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final items = controller.getItems(level);

    return buildDropdownField(
      isDisabled: isDisabled ?? controller.isLevelLocked(level),
      value: controller.getSelectedValue(level),
      label: Statics.getLabel(title, returnKey: true),
      isRequired: isRequired,
      decoration: decoration,
      items: items.map((e) {
        return DropdownMenuItem(
          value: e.geoUnitID.toString(),
          child: Text(e.localizedGeoUnitName, style: itemTextStyle?.call(e)),
        );
      }).toList(),
      onChanged: (value) async {
        await controller.onDropdownChanged(
          level: level,
          value: value,
          fetchMode: fetchMode,
          isSankalpit: isSankalpit,
        );
        if (onChanged != null) onChanged!.call(value);
      },
      validator: validator,
      onSaved: onSaved,
    );
  }
}

class GeoMultiSelectDropdownWidget extends StatelessWidget {
  final GeoLevel level;
  final String title;
  final GeoHierarchyController controller;
  final String? Function(List<String>?)? validator;
  final void Function(List<String>)? onChanged;
  final void Function(List<String>?)? onSaved;
  final GeoHierarchyFetchMode fetchMode;
  final InputDecoration? decoration;
  final TextStyle Function(GeoUnitMasterBAL item)? itemTextStyle;
  final bool? isDisabled;
  final bool isSankalpit;
  final bool isRequired;
  final AutovalidateMode? autovalidateMode;
  final bool showParentNameInDialog;

  const GeoMultiSelectDropdownWidget({
    super.key,
    required this.level,
    required this.title,
    required this.controller,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.isDisabled,
    this.decoration,
    this.itemTextStyle,
    this.fetchMode = GeoHierarchyFetchMode.all,
    this.isSankalpit = false,
    this.isRequired = false,
    this.autovalidateMode,
    this.showParentNameInDialog = true,
  });

  Future<void> _updateSelection(
    FormFieldState<List<String>> field,
    List<String> values,
  ) async {
    await controller.onMultiDropdownChanged(
      level: level,
      values: values,
      fetchMode: fetchMode,
      isSankalpit: isSankalpit,
    );
    field.didChange(controller.getSelectedMultiValues(level));
    onChanged?.call(controller.getSelectedMultiValues(level));
  }

  Map<int?, String> _buildParentNameMap() {
    if (!showParentNameInDialog) return const {};

    Map<int?, String> lookup(GeoLevel parentLevel) {
      return {
        for (final p in controller.getItems(parentLevel)) p.geoUnitID: p.localizedGeoUnitName,
      };
    }

    switch (level) {
      case GeoLevel.Mahaanagar:
        return const {};
      case GeoLevel.Vibhaag:
        final parents = lookup(GeoLevel.Mahaanagar);
        return {
          for (final item in controller.getItems(level))
            if (parents[item.parentMahaanagarID] != null) item.geoUnitID: parents[item.parentMahaanagarID]!,
        };
      case GeoLevel.Bhaag:
        final parents = lookup(GeoLevel.Vibhaag);
        return {
          for (final item in controller.getItems(level))
            if (parents[item.parentVibhaagID] != null) item.geoUnitID: parents[item.parentVibhaagID]!,
        };
      case GeoLevel.Nagar:
        final parents = lookup(GeoLevel.Bhaag);
        return {
          for (final item in controller.getItems(level))
            if (parents[item.parentBhaagID] != null) item.geoUnitID: parents[item.parentBhaagID]!,
        };
      case GeoLevel.upnagarUpkhanda:
        final parents = lookup(GeoLevel.Nagar);
        return {
          for (final item in controller.getItems(level))
            if (parents[item.parentNagarID] != null) item.geoUnitID: parents[item.parentNagarID]!,
        };
      case GeoLevel.Mandal:
      case GeoLevel.Vasti:
        final upnagars = lookup(GeoLevel.upnagarUpkhanda);
        final nagars = lookup(GeoLevel.Nagar);
        return {
          for (final item in controller.getItems(level))
            if (upnagars[item.parentUpaNagarID] != null) item.geoUnitID: upnagars[item.parentUpaNagarID]! else if (nagars[item.parentNagarID] != null) item.geoUnitID: nagars[item.parentNagarID]!,
        };
      case GeoLevel.Graam:
        final parents = lookup(GeoLevel.Mandal);
        return {
          for (final item in controller.getItems(level))
            if (parents[item.parentMandalID] != null) item.geoUnitID: parents[item.parentMandalID]!,
        };
      case GeoLevel.Shaakhaa:
        final vastis = lookup(GeoLevel.Vasti);
        final graams = lookup(GeoLevel.Graam);
        return {
          for (final item in controller.getItems(level))
            if (vastis[item.parentVastiID] != null) item.geoUnitID: vastis[item.parentVastiID]! else if (graams[item.parentGraamID] != null) item.geoUnitID: graams[item.parentGraamID]!,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    controller.registerSankalpitLevel(level, isSankalpit);

    final items = controller.getItems(level);
    final selectedIds = controller.getSelectedMultiValues(level);
    final disabled = isDisabled ?? controller.isLevelLocked(level);
    final label = Statics.getLabel(title, returnKey: true);

    final itemMap = {
      for (final item in items) item.geoUnitID.toString(): item,
    };
    final selectedItems = selectedIds.map((id) => itemMap[id]).whereType<GeoUnitMasterBAL>().toList();

    return FormField<List<String>>(
      initialValue: selectedIds,
      autovalidateMode: autovalidateMode,
      validator: validator != null ? (_) => validator!(controller.getSelectedMultiValues(level)) : null,
      onSaved: (_) => onSaved?.call(controller.getSelectedMultiValues(level)),
      builder: (field) {
        final effectiveDecor = (decoration ?? textFieldDecor(label, isRequired: isRequired)).copyWith(
          errorText: field.errorText,
        );

        final fieldContent = InputDecorator(
          decoration: effectiveDecor,
          isEmpty: selectedItems.isEmpty,
          child: Row(
            children: [
              Expanded(
                child: selectedItems.isEmpty
                    ? const SizedBox.shrink()
                    : disabled
                        ? Text(
                            selectedItems.map((e) => e.localizedGeoUnitName).join(', '),
                            style: TextStyle(color: Colors.grey[700], fontSize: 15),
                          )
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: selectedItems.map((item) {
                              final id = item.geoUnitID.toString();
                              final customColor = itemTextStyle?.call(item).color;
                              final chipColor = (customColor != null && customColor != Colors.black) ? customColor : Colors.purple;
                              return Chip(
                                label: Text(
                                  item.localizedGeoUnitName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: chipColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: chipColor, width: 0.7),
                                ),
                                deleteIcon: Icon(Icons.close, size: 16, color: chipColor),
                                onDeleted: () {
                                  final updated = List<String>.from(selectedIds)..remove(id);
                                  _updateSelection(field, updated);
                                },
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              );
                            }).toList(),
                          ),
              ),
              Icon(
                Icons.arrow_drop_down,
                color: disabled ? Colors.grey[400] : Colors.grey[700],
              ),
            ],
          ),
        );

        if (disabled) {
          return IgnorePointer(
            ignoring: true,
            child: fieldContent,
          );
        }

        return InkWell(
          onTap: items.isEmpty
              ? null
              : () async {
                  final parentNames = _buildParentNameMap();
                  final showParentSubtitles = parentNames.values.toSet().length > 1;
                  final result = await showDialog<List<String>>(
                    context: context,
                    builder: (_) => _GeoMultiSelectDialog(
                      title: label,
                      items: items,
                      initialSelectedIds: selectedIds,
                      itemTextStyle: itemTextStyle,
                      parentNames: showParentSubtitles ? parentNames : const {},
                    ),
                  );
                  if (result != null) {
                    await _updateSelection(field, result);
                  }
                },
          child: fieldContent,
        );
      },
    );
  }
}

class _GeoMultiSelectDialog extends StatefulWidget {
  final String title;
  final List<GeoUnitMasterBAL> items;
  final List<String> initialSelectedIds;
  final TextStyle Function(GeoUnitMasterBAL item)? itemTextStyle;
  final Map<int?, String> parentNames;

  const _GeoMultiSelectDialog({
    required this.title,
    required this.items,
    required this.initialSelectedIds,
    this.itemTextStyle,
    this.parentNames = const {},
  });

  @override
  State<_GeoMultiSelectDialog> createState() => _GeoMultiSelectDialogState();
}

class _GeoMultiSelectDialogState extends State<_GeoMultiSelectDialog> {
  late final Set<String> _selected;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelectedIds);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = _query.trim().toLowerCase();
    final filteredItems = trimmedQuery.isEmpty
        ? widget.items
        : widget.items.where((item) {
            if (item.localizedGeoUnitName.toLowerCase().contains(trimmedQuery)) return true;
            final parentName = widget.parentNames[item.geoUnitID]?.toLowerCase() ?? '';
            return parentName.contains(trimmedQuery);
          }).toList();

    final allFilteredSelected = filteredItems.isNotEmpty && filteredItems.every((e) => _selected.contains(e.geoUnitID.toString()));

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Row(
        children: [
          Expanded(child: Text(widget.title)),
          Text(
            '${_selected.length}/${widget.items.length}',
            style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.normal),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                isDense: true,
                hintText: Statics.getLabel('Search'),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
            if (filteredItems.isNotEmpty) ...[
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Colors.purple,
                value: allFilteredSelected,
                title: Text(
                  Statics.getLabel('SelectAll'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      for (final item in filteredItems) {
                        _selected.add(item.geoUnitID.toString());
                      }
                    } else {
                      for (final item in filteredItems) {
                        _selected.remove(item.geoUnitID.toString());
                      }
                    }
                  });
                },
              ),
              const Divider(height: 1),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: filteredItems.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(Statics.getLabel('NoDataFound')),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredItems.length,
                        itemBuilder: (ctx, index) {
                          final item = filteredItems[index];
                          final id = item.geoUnitID.toString();
                          final isChecked = _selected.contains(id);
                          final parentName = widget.parentNames[item.geoUnitID];
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: Colors.purple,
                            value: isChecked,
                            title: Text(
                              item.localizedGeoUnitName,
                              style: widget.itemTextStyle?.call(item),
                            ),
                            subtitle: parentName != null
                                ? Text(
                                    parentName,
                                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                  )
                                : null,
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selected.add(id);
                                } else {
                                  _selected.remove(id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      actions: [
        if (_selected.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _selected.clear()),
            child: Text(
              Statics.getLabel('clear'),
              style: const TextStyle(color: Colors.purple),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(
            Statics.getLabel('Cancel'),
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_selected.toList()),
          child: Text(
            Statics.getLabel('Submit'),
            style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
