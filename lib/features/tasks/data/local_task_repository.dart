import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/utc.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// [TaskRepository] on the device database. Every read and write is local, so
/// it all works offline (there is no server in Lite).
class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this.db);

  final AppDatabase db;

  /// Rows that aren't soft-deleted.
  SimpleSelectStatement<$TasksTable, TaskRow> _live() =>
      db.select(db.tasks)..where((t) => t.deletedAt.isNull());

  @override
  Stream<List<Task>> watchAll() =>
      (_live()..orderBy([
            // Dates are stored in UTC, so SQL orders them correctly.
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.asc(t.id), // stable order for equal times
          ]))
          .watch()
          .map((rows) => rows.map(_toTask).toList());

  @override
  Future<Task?> getById(String id) async {
    final row = await (_live()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toTask(row);
  }

  @override
  Future<Task> create(String title) async {
    // No id given: RowColumns generates a UUID on this device.
    final row = await db
        .into(db.tasks)
        .insertReturning(TasksCompanion.insert(title: _clean(title)));
    return _toTask(row);
  }

  @override
  Future<void> rename(String id, String title) =>
      _update(id, TasksCompanion(title: Value(_clean(title))));

  @override
  Future<void> setDone(String id, {required bool done}) =>
      _update(id, TasksCompanion(done: Value(done)));

  @override
  Future<void> delete(String id) =>
      _update(id, TasksCompanion(deletedAt: Value(nowUtc())));

  /// Updates a live row; a deleted or unknown id changes nothing.
  Future<void> _update(String id, TasksCompanion changes) => (db.update(
    db.tasks,
  )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(changes);

  static String _clean(String title) {
    final t = title.trim();
    if (t.isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    return t;
  }

  static Task _toTask(TaskRow r) =>
      Task(id: r.id, title: r.title, done: r.done, createdAt: r.createdAt);
}
