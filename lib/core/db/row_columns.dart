import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'utc.dart';

const _uuid = Uuid();

/// A new random row id (UUID v4), made on this device.
/// Public because Drift copies the `clientDefault` below into generated code.
String newRowId() => _uuid.v4();

/// Columns every table row has. Add `with RowColumns` to a Drift table and set
/// `primaryKey => {id}`.
///
/// - [id]: a UUID made **on this device** when the row is created, so rows can
///   be created offline and never collide with rows made on other devices.
/// - [deletedAt]: soft delete. Deleting a row only sets this; rows with a value
///   here are hidden from the UI.
/// - [userId] and [updatedAt]: always null in Lite. They are here so the table
///   has exactly the columns of the full kit's schema version 1, whose
///   migrations then upgrade a Lite database in place (see the README).
mixin RowColumns on Table {
  TextColumn get id => text().clientDefault(newRowId)();
  TextColumn get userId => text().nullable()();
  DateTimeColumn get updatedAt =>
      dateTime().nullable().map(const UtcDateTimeConverter())();
  DateTimeColumn get deletedAt =>
      dateTime().nullable().map(const UtcDateTimeConverter())();
}
