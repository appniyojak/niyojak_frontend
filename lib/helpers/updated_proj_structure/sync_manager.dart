import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:niyojak_prod/helpers/database_helper.dart';
import 'package:niyojak_prod/helpers/static_data.dart' as Statics;
import 'package:niyojak_prod/utils/notification_service.dart';

import 'network_provider.dart';
import 'sync_models.dart';
import 'vrutta_sync_task.dart';

class SyncManager {
  static final List<SyncTask> _tasks = [VruttaSyncTask()];

  static bool _isSyncing = false;
  static bool _isDialogShowing = false;
  static StreamSubscription? _networkSub;

  static final _syncCompletedController = StreamController<List<SyncResult>>.broadcast();

  /// Listen to this stream to know when background sync finishes (e.g. to reload badge counters)
  static Stream<List<SyncResult>> get onSyncCompleted => _syncCompletedController.stream;

  /// Initializes the SyncManager to automatically react to NetworkProvider reconnected events
  static void init() {
    _networkSub?.cancel();
    _networkSub = NetworkProvider.instance.onReconnected.listen((_) {
      debugPrint('[SyncManager] onReconnected event received -> syncAllParallel()');
      unawaited(syncAllParallel());
    });
  }

  /// Register any new SyncTask here
  static void register(SyncTask task) {
    if (_networkSub == null) {
      init();
    }
    if (!_tasks.any((t) => t.module == task.module && t.tableName == task.tableName)) {
      _tasks.add(task);
    }
  }

  /// Concurrently executes all pending sync tasks
  static Future<List<SyncResult>> syncAllParallel() async {
    debugPrint('[SyncManager] syncAllParallel() triggered.');

    // 1. Guard: Check if user is logged in (auto-populate if not loaded into memory yet)
    final currentUserId = Statics.userDetails['userID']?.toString();
    if (currentUserId == null || currentUserId.isEmpty) {
      debugPrint('[SyncManager] userDetails not loaded in memory, attempting to load from database...');
      await Statics.populateUserDetailsMap();
    }
    final loggedInUserId = Statics.userDetails['userID']?.toString();
    if (loggedInUserId == null || loggedInUserId.isEmpty) {
      debugPrint('[SyncManager] User not logged in (userID is empty), skipping sync.');
      return [];
    }

    // 2. Guard: Check if network is available
    if (NetworkProvider.instance.isBlocked) {
      debugPrint('[SyncManager] Network is blocked (status: ${NetworkProvider.instance.status}), skipping sync.');
      return [];
    }

    // 3. Mutex: Prevent overlapping sync operations
    if (_isSyncing) {
      debugPrint('[SyncManager] Sync already in-flight, skipping duplicate call.');
      return [];
    }
    _isSyncing = true;

    try {
      // 4. Identify tasks that actually have pending drafts
      final pendingTasks = <SyncTask>[];
      for (final task in _tasks) {
        try {
          final should = await task.shouldSync();
          debugPrint('[SyncManager] Task ${task.module} shouldSync => $should');
          if (should) {
            pendingTasks.add(task);
          }
        } catch (e) {
          debugPrint('[SyncManager] shouldSync error for ${task.module}: $e');
        }
      }

      if (pendingTasks.isEmpty) {
        debugPrint('[SyncManager] No pending drafts found across ${_tasks.length} registered task(s).');
        return [];
      }

      debugPrint('[SyncManager] Executing ${pendingTasks.length} task(s) in parallel...');

      // 5. Execute all APIs concurrently
      final results = await Future.wait(pendingTasks.map((task) async {
        try {
          return await task.execute();
        } catch (e) {
          debugPrint('[SyncManager] Task ${task.module} failed: $e');
          return SyncResult.failure(
            module: task.module,
            tableName: task.tableName,
            routeName: task.routeName,
            errorMessage: e.toString(),
          );
        }
      }));

      // 6. Persist / Clear conflicts in ErrorHandlingTable
      for (final res in results) {
        if (res.hasConflicts) {
          await DatabaseHelper.recordConflict(
            module: res.module,
            tableName: res.tableName,
            conflictIds: res.conflictIds.join(','),
            conflictCount: res.conflictCount,
            routeName: res.routeName,
          );
        } else if (res.isSuccess) {
          // If this module synced with 0 conflicts, clear any previous error record
          await DatabaseHelper.clearConflictForModule(res.module);
        }
      }

      // 7. Handle Consolidated UI Presentation
      final conflicts = results.where((r) => r.hasConflicts).toList();
      final totalSynced = results.fold<int>(0, (sum, r) => sum + r.syncedCount);

      if (conflicts.isNotEmpty) {
        _showConsolidatedConflictDialog(conflicts);
      } else if (totalSynced > 0) {
        Fluttertoast.showToast(
          msg: Statics.getLabel('syncedDraftsCountMsg').replaceAll('{count}', totalSynced.toString()),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xFF2E7D32),
          textColor: Colors.white,
        );
      }

      _syncCompletedController.add(results);
      return results;
    } finally {
      _isSyncing = false;
    }
  }

  /// Displays ONE consolidated dialog summarizing conflicts across all modules
  static void _showConsolidatedConflictDialog(List<SyncResult> conflicts) {
    final context = PushNotificationService.instance.navigatorKey.currentContext;
    if (context == null || !context.mounted || _isDialogShowing) return;

    _isDialogShowing = true;

    final titleText = Statics.getLabel('duplicateRecordsFound');
    final descText = Statics.getLabel('duplicateRecordsDescription');
    final fixNowText = Statics.getLabel('fixNow');
    final reviewLaterText = Statics.getLabel('reviewLater');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titleText.isNotEmpty ? titleText : 'Duplicate Records Found',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                descText.isNotEmpty
                    ? descText
                    : 'Some offline records were already saved on the server. Please review and delete the duplicate drafts:',
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              ...conflicts.map((c) {
                final conflictTemplate = Statics.getLabel('duplicateEntriesFound');
                final countText = conflictTemplate.isNotEmpty
                    ? conflictTemplate.replaceAll('{count}', c.conflictCount.toString())
                    : '${c.conflictCount} duplicate entries found';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.module,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              countText,
                              style: TextStyle(fontSize: 13, color: Colors.red.shade700),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          Navigator.of(dialogCtx).pop();
                          _navigateToConflictScreen(c);
                        },
                        child: Text('${fixNowText.isNotEmpty ? fixNowText : "Fix Now"} ➔'),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(
              reviewLaterText.isNotEmpty ? reviewLaterText : 'Review Later',
              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  static void _navigateToConflictScreen(SyncResult result) {
    final navigator = PushNotificationService.instance.navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushNamed(
      result.routeName,
      arguments: {'conflictIds': result.conflictIds},
    );
  }
}
