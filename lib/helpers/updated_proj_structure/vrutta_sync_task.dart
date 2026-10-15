import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' as intl;
import 'package:niyojak_prod/helpers/database_helper.dart';
import 'package:niyojak_prod/helpers/static_data.dart' as Statics;
import 'package:niyojak_prod/screens/home_screen/draft_vrutta_screen.dart';

import 'sync_models.dart';

class VruttaSyncTask extends SyncTask {
  @override
  String get module => 'Shaakhaa Vrutta';

  @override
  String get tableName => 'VruttaDraftMaster';

  @override
  String get routeName => VruttaDraftScreen.routeName;

  @override
  Future<bool> shouldSync() async {
    final count = await Statics.getTableLength(tableName);
    debugPrint('[VruttaSyncTask] shouldSync check: $tableName count = $count');
    return count > 0;
  }

  @override
  Future<SyncResult> execute() async {
    try {
      final all = await DatabaseHelper.getAllOfflineData<Map<String, dynamic>>(
        tableName: tableName,
        fromMap: (m) => m,
        orderBy: 'VruttaDate DESC',
      );

      if (all.isEmpty) {
        debugPrint('[VruttaSyncTask] No draft rows found in $tableName.');
        return SyncResult.empty(module: module, tableName: tableName, routeName: routeName);
      }

      final shaakhaRows = all.where((r) => r['tablename'] == 'ShaakhaVruttaMaster').toList();
      final vistarRows = all.where((r) => r['tablename'] == 'VistarShaakhaVruttaMaster').toList();

      final body = {
        'shaakhavruttaList': shaakhaRows.map(_toVruttaJson).toList(),
        'shaakhavistarvruttaList': vistarRows.map(_toVruttaJson).toList(),
      };

      debugPrint('[VruttaSyncTask] Syncing ${shaakhaRows.length} shaakha, ${vistarRows.length} vistar drafts to ${Statics.urlsyncshaakhaavruttadata}...');

      final response = await http.post(
        Uri.parse(Statics.urlsyncshaakhaavruttadata),
        headers: {'Content-Type': 'application/json', 'Accept': '*/*'},
        body: jsonEncode(body),
      );

      debugPrint('[VruttaSyncTask] HTTP ${response.statusCode} response: ${response.body}');

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || decoded['Status'] != 'Success') {
        debugPrint('[VruttaSyncTask] Sync failed with status: ${response.statusCode}, response: $decoded');
        return SyncResult.failure(
          module: module,
          tableName: tableName,
          routeName: routeName,
          errorMessage: 'Sync failed with status: ${response.statusCode}',
        );
      }

      final conflictShaakhaIds = _parseCsvIds(decoded['shaakhavruttaList']);
      final conflictVistarIds = _parseCsvIds(decoded['shaakhavistarvruttaList']);
      final allConflictIds = {...conflictShaakhaIds, ...conflictVistarIds};

      final allSent = [...shaakhaRows, ...vistarRows];
      var syncedCount = 0;
      for (final row in allSent) {
        final key = row['UniqueKey'] as int?;
        if (key == null || allConflictIds.contains(key)) continue;

        await DatabaseHelper.deleteOne(
          tableName: tableName,
          keyColumns: ['UniqueKey'],
          keyValues: [key],
        );
        syncedCount++;
      }

      debugPrint('[VruttaSyncTask] Synced: $syncedCount drafts deleted from local DB, Conflicts: ${allConflictIds.length} ($allConflictIds)');

      return SyncResult(
        module: module,
        tableName: tableName,
        routeName: routeName,
        syncedCount: syncedCount,
        conflictCount: allConflictIds.length,
        conflictIds: allConflictIds,
        isSuccess: true,
      );
    } catch (e, stack) {
      debugPrint('[VruttaSyncTask] Exception during execute: $e\n$stack');
      return SyncResult.failure(
        module: module,
        tableName: tableName,
        routeName: routeName,
        errorMessage: e.toString(),
      );
    }
  }

  Set<int> _parseCsvIds(dynamic raw) {
    final s = raw?.toString() ?? '';
    if (s.trim().isEmpty) return {};
    return s.split(',').map((e) => int.tryParse(e.trim())).whereType<int>().toSet();
  }

  Map<String, dynamic> _toVruttaJson(Map<String, dynamic> row) => {
        'UniqueKey': row['UniqueKey'],
        'PraantID': row['PraantID'],
        'ShaakhaaID': row['ShaakhaaID'],
        'pkid': row['pkid'] ?? 0,
        'VruttaDate': _toDdMmYyyy(row['VruttaDate']?.toString()),
        'ShishuCount': row['ShishuCount'],
        'NewShishuCount': row['NewShishuCount'],
        'BaalVidyaarthiCount': row['BaalVidyaarthiCount'],
        'NewBaalVidyaarthiCount': row['NewBaalVidyaarthiCount'],
        'TarunVidyaarthiCount': row['TarunVidyaarthiCount'],
        'NewTarunVidyaarthiCount': row['NewTarunVidyaarthiCount'],
        'TarunVyavasaayeeCount': row['TarunVyavasaayeeCount'],
        'NewTarunVyavasaayeeCount': row['NewTarunVyavasaayeeCount'],
        'ProudhaVyavasaayeeCount': row['ProudhaVyavasaayeeCount'],
        'NewProudhaVyavasaayeeCount': row['NewProudhaVyavasaayeeCount'],
        'matruskatiCount': row['matruskatiCount'],
        'newmatruskatiCount': row['newmatruskatiCount'],
        'totalCount': row['totalCount'],
        'newtotalCount': row['newtotalCount'],
        'AbhyaagatCount': row['AbhyaagatCount'],
        'IsDoneDeepBreathing': _toBool(row['IsDoneDeepBreathing']),
        'IsDoneDandaPrahaar': _toBool(row['IsDoneDandaPrahaar']),
        'IsDoneSooryaNamaskaar': _toBool(row['IsDoneSooryaNamaskaar']),
        'IsDoneSanchalanAbhyaas': _toBool(row['IsDoneSanchalanAbhyaas']),
        'IsDoneSaanghikGeet': _toBool(row['IsDoneSaanghikGeet']),
        'IsDoneAmrutaVachan': _toBool(row['IsDoneAmrutaVachan']),
        'IsDoneSubhaashit': _toBool(row['IsDoneSubhaashit']),
        'IsOptionalShaaririk': _toBool(row['IsOptionalShaaririk']),
        'IsOptionalOther': _toBool(row['IsOptionalOther']),
        'Remark': row['Remark'],
        'ModifiedBy': row['ModifiedBy'],
        'PravasiKaryakartaCount': row['PravasiKaryakartaCount'],
        'AnyaPravasiKaryakartaCount': row['AnyaPravasiKaryakartaCount'],
        'BoudhikDaysId': row['BoudhikDaysId'],
        'SewaDaysId': row['SewaDaysId'],
        'AnyaBoudhikDays': row['AnyaBoudhikDays'],
        'IsDoneUrdhvapad': _toBool(row['IsDoneUrdhvapad']),
        'IsDoneBoodhKatha': _toBool(row['IsDoneBoodhKatha']),
        'IsDoneBoudhikDays': _toBool(row['IsDoneBoudhikDays']),
        'IsDoneSewaDays': _toBool(row['IsDoneSewaDays']),
      };

  bool? _toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is int) return v == 1;
    return v.toString() == '1' || v.toString().toLowerCase() == 'true';
  }

  String _toDdMmYyyy(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final parsed = intl.DateFormat('dd/MM/yyyy').parseStrict(raw);
      return intl.DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return raw;
    }
  }
}
