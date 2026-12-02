import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/tasks/data/tasks_table.dart';
import 'row_columns.dart'; // newRowId(), used by the generated code
import 'utc.dart';

part 'app_database.g.dart';

/// The app's local SQLite database. Everything is stored on the device.
///
/// Changing a table? See the README, "Change a table": bump [schemaVersion],
/// run `dart run drift_dev make-migrations`, write the step in [migration],
/// then run `flutter test`.
@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  /// [executor] is injectable so tests can use an in-memory database.
  AppDatabase(super.executor);

  /// The real on-device database file. The same name as the full kit's, so
  /// an app that moves to the kit keeps its data.
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'offline_starter'));

  /// Schema version 1, the same as the full kit's version 1 (the snapshot
  /// in drift_schemas/). Never regenerate a snapshot that has shipped.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
