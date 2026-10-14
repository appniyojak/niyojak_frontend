class SyncResult {
  final String module;
  final String tableName;
  final String routeName;
  final int syncedCount;
  final int conflictCount;
  final Set<int> conflictIds;
  final bool isSuccess;
  final String? errorMessage;

  const SyncResult({
    required this.module,
    required this.tableName,
    required this.routeName,
    this.syncedCount = 0,
    this.conflictCount = 0,
    this.conflictIds = const {},
    this.isSuccess = true,
    this.errorMessage,
  });

  bool get hasConflicts => conflictCount > 0;

  factory SyncResult.empty({
    required String module,
    required String tableName,
    required String routeName,
  }) =>
      SyncResult(
        module: module,
        tableName: tableName,
        routeName: routeName,
        syncedCount: 0,
        conflictCount: 0,
        conflictIds: const {},
        isSuccess: true,
      );

  factory SyncResult.failure({
    required String module,
    required String tableName,
    required String routeName,
    required String errorMessage,
  }) =>
      SyncResult(
        module: module,
        tableName: tableName,
        routeName: routeName,
        syncedCount: 0,
        conflictCount: 0,
        conflictIds: const {},
        isSuccess: false,
        errorMessage: errorMessage,
      );
}

abstract class SyncTask {
  String get module;
  String get tableName;
  String get routeName;

  /// Returns true if this module has local drafts needing synchronization.
  Future<bool> shouldSync();

  /// Executes the sync API and returns the SyncResult.
  Future<SyncResult> execute();
}
