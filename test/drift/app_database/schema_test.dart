// Checks the database code against the saved schema snapshot in
// drift_schemas/. That snapshot is the full Varkyn Offline-First Starter's
// schema version 1, so this also proves the full kit's migrations can upgrade
// a Lite database. If it fails after you changed a table, see the README,
// "Change a table".
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_starter_lite/core/db/app_database.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the database matches the saved schema version 1', () async {
    final db = AppDatabase(await verifier.startAt(1));
    addTearDown(db.close);
    expect(db.schemaVersion, 1);
    await verifier.migrateAndValidate(db, 1);
  });

  test('a new database file gets the same schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get(); // opens it: onCreate runs
    await db.validateDatabaseSchema();
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .map((r) => r.read<String>('name'))
        .get();
    expect(tables, ['tasks']);
  });
}
