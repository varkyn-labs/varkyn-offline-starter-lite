import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database_provider.dart';
import '../data/local_task_repository.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// The repository the UI uses: the device database.
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => LocalTaskRepository(ref.watch(appDatabaseProvider)),
);

/// Live list of tasks (not deleted), newest first.
final tasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);
