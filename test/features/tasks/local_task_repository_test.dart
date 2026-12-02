import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_starter_lite/core/db/app_database.dart';
import 'package:offline_starter_lite/features/tasks/data/local_task_repository.dart';

void main() {
  late AppDatabase db;
  late LocalTaskRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalTaskRepository(db);
  });
  tearDown(() => db.close());

  test(
    'create gives a device-made UUID, trims the title and stores UTC',
    () async {
      final task = await repo.create('  Buy milk  ');
      expect(task.title, 'Buy milk');
      expect(task.done, isFalse);
      expect(
        task.id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      expect(task.createdAt.isUtc, isTrue);
      expect(await repo.getById(task.id), task);
    },
  );

  test('an empty title is refused', () async {
    expect(() => repo.create('   '), throwsArgumentError);
    final task = await repo.create('A');
    expect(() => repo.rename(task.id, ''), throwsArgumentError);
  });

  test('rename and setDone change only that task', () async {
    final a = await repo.create('A');
    final b = await repo.create('B');
    await repo.rename(a.id, 'A2');
    await repo.setDone(a.id, done: true);
    expect((await repo.getById(a.id))!.title, 'A2');
    expect((await repo.getById(a.id))!.done, isTrue);
    expect(await repo.getById(b.id), b);
  });

  test(
    'delete is soft: the row stays but is hidden, and stays unchanged',
    () async {
      final task = await repo.create('Gone');
      await repo.delete(task.id);
      expect(await repo.getById(task.id), isNull);
      expect(await repo.watchAll().first, isEmpty);
      await repo.rename(task.id, 'Back?'); // a deleted task can't be edited
      final row = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(task.id))).getSingle();
      expect(row.title, 'Gone');
      expect(row.deletedAt, isNotNull);
    },
  );

  test('watchAll lists live tasks newest first and updates', () async {
    final updates = repo.watchAll().map((l) => l.map((t) => t.title).toList());
    final first = await repo.create('first');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.create('second');
    expect(await updates.first, ['second', 'first']);
    await repo.delete(first.id);
    expect(await updates.first, ['second']);
  });

  test('the data survives closing and reopening the database file', () async {
    final dir = Directory.systemTemp.createTempSync('lite_db');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/tasks.sqlite');

    final db1 = AppDatabase(NativeDatabase(file));
    final task = await LocalTaskRepository(db1).create('Kept');
    await db1.close();

    final db2 = AppDatabase(NativeDatabase(file));
    addTearDown(db2.close);
    expect(await LocalTaskRepository(db2).getById(task.id), task);
  });
}
