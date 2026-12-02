import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_starter_lite/app/app.dart';
import 'package:offline_starter_lite/core/db/app_database.dart';
import 'package:offline_starter_lite/core/db/database_provider.dart';

void main() {
  late AppDatabase db;

  /// Shows the app on a fresh in-memory database (no files, no network).
  Future<void> pumpApp(WidgetTester tester) async {
    // closeStreamsSynchronously: no Drift timers left pending when a widget
    // test ends (Drift's advice for widget tests).
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() async {
      // Unmount first so Drift's stream is cancelled before the database closes.
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
  }

  /// All task rows, including deleted ones. Widget tests run on fake time, so
  /// database reads from the test itself use real time.
  Future<List<TaskRow>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.tasks).get()))!;

  Future<void> addTask(WidgetTester tester, String title) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('taskTitleField')), title);
    await tester.pump(); // rebuild so Save is enabled
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a hint when there are no tasks', (tester) async {
    await pumpApp(tester);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('No tasks yet. Tap + to add one.'), findsOneWidget);
  });

  testWidgets('adding a task shows it and saves it on the device', (
    tester,
  ) async {
    await pumpApp(tester);
    await addTask(tester, 'Buy milk');
    expect(find.text('Buy milk'), findsOneWidget);
    expect((await rows(tester)).single.title, 'Buy milk');
  });

  testWidgets('Save stays off for an empty title', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('ticking a task saves it as done', (tester) async {
    await pumpApp(tester);
    await addTask(tester, 'Walk');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect((await rows(tester)).single.done, isTrue);
  });

  testWidgets('tapping a task edits its title', (tester) async {
    await pumpApp(tester);
    await addTask(tester, 'Old');
    await tester.tap(find.text('Old'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('taskTitleField')), 'New');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect((await rows(tester)).single.title, 'New');
  });

  testWidgets('swipe to delete, with undo', (tester) async {
    await pumpApp(tester);
    await addTask(tester, 'Keep me');
    await tester.drag(find.text('Keep me'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Keep me'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Keep me'), findsOneWidget);
    expect((await rows(tester)).single.deletedAt, isNull);

    await tester.drag(find.text('Keep me'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10)); // the snackbar closes
    await tester.pumpAndSettle();
    expect(find.text('Keep me'), findsNothing);
    expect((await rows(tester)).single.deletedAt, isNotNull); // soft delete
  });
}
