import 'package:drift/drift.dart';

import '../../../core/db/row_columns.dart';
import '../../../core/db/utc.dart';

/// The tasks table. Rows are read as `TaskRow` so the name `Task` stays free
/// for the domain class the UI uses.
@DataClassName('TaskRow')
class Tasks extends Table with RowColumns {
  TextColumn get title => text().withLength(min: 1, max: 500)();
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Device time (stored in UTC), used to sort the list, newest first. Set in
  /// Dart (not SQL) so it keeps milliseconds: two tasks added in the same
  /// second still sort correctly.
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(nowUtc).map(const UtcDateTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
