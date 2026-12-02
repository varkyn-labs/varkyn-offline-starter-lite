/// A task as the app sees it. Plain Dart, no database types, so the UI and
/// tests don't depend on Drift.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Device-generated UUID.
  final String id;
  final String title;
  final bool done;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.done == done &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, title, done, createdAt);

  @override
  String toString() => 'Task($id, "$title", done: $done)';
}
