import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/task.dart';
import 'task_providers.dart';
import 'task_title_dialog.dart';

/// The task list: add, edit, tick off and swipe to delete (with undo).
/// Everything is saved on the device, so it all works offline.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  /// Tasks swiped away whose Undo snackbar is still showing. They are hidden
  /// but not deleted yet: the delete is saved only when the snackbar closes
  /// without Undo, so Undo never has to restore a deleted row.
  final _pendingDeletes = <String>{};

  Future<void> _add() async {
    final title = await showTaskTitleDialog(context);
    if (title != null) await ref.read(taskRepositoryProvider).create(title);
  }

  Future<void> _edit(Task task) async {
    final title = await showTaskTitleDialog(context, initial: task.title);
    if (title != null && title != task.title) {
      await ref.read(taskRepositoryProvider).rename(task.id, title);
    }
  }

  void _delete(Task task) {
    final repo = ref.read(taskRepositoryProvider); // usable after dispose
    setState(() => _pendingDeletes.add(task.id));

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger
        .showSnackBar(
          SnackBar(
            content: Text('Deleted "${task.title}"'),
            // Snackbars with an action stay open by default; close after the
            // normal duration so the delete is actually saved.
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: () {}),
          ),
        )
        .closed
        .then((reason) async {
          if (reason != SnackBarClosedReason.action) await repo.delete(task.id);
          if (mounted) setState(() => _pendingDeletes.remove(task.id));
        });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        tooltip: 'Add task',
        child: const Icon(Icons.add),
      ),
      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load tasks.\n$e')),
        data: (all) {
          final visible = all
              .where((t) => !_pendingDeletes.contains(t.id))
              .toList();
          if (visible.isEmpty) {
            return const Center(child: Text('No tasks yet. Tap + to add one.'));
          }
          return ListView.builder(
            itemCount: visible.length,
            itemBuilder: (_, i) => _TaskTile(
              task: visible[i],
              onToggle: (done) => ref
                  .read(taskRepositoryProvider)
                  .setDone(visible[i].id, done: done),
              onEdit: () => _edit(visible[i]),
              onDelete: () => _delete(visible[i]),
            ),
          );
        },
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: Checkbox(
          value: task.done,
          onChanged: (v) => onToggle(v ?? false),
        ),
        title: Text(
          task.title,
          style: task.done
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        onTap: onEdit,
      ),
    );
  }
}
