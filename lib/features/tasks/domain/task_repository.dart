import 'task.dart';

/// What the UI can do with tasks. The UI only talks to this interface, so the
/// storage behind it can change without UI changes.
abstract interface class TaskRepository {
  /// Live list of tasks that aren't deleted, newest first.
  Stream<List<Task>> watchAll();

  Future<Task?> getById(String id);

  /// Creates a task with a new device-generated UUID and returns it.
  Future<Task> create(String title);

  Future<void> rename(String id, String title);

  Future<void> setDone(String id, {required bool done});

  /// Soft delete: the task is hidden (its `deletedAt` is set).
  Future<void> delete(String id);
}
