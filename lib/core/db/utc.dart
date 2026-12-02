import 'package:drift/drift.dart';

/// **Every date in the local database is stored in UTC.**
///
/// Dates are stored as ISO-8601 text (`build.yaml`). Drift writes a UTC time
/// as `2026-11-12T02:00:00.000Z` but a local time with its offset
/// (`2026-11-12T07:00:00.000 +05:00`), and the two don't sort or compare
/// correctly as text. Storing only UTC keeps `ORDER BY` and comparisons on
/// date columns correct in SQL.
///
/// - Every date column maps through [UtcDateTimeConverter]:
///   `DateTimeColumn get at => dateTime().map(const UtcDateTimeConverter())();`
///   **Use it for every new date column** (Drift's generator reads the
///   column chain as written, so it can't be hidden in a helper function).
/// - Raw SQL (`customInsert`, `customUpdate`) uses [utcVariable].
/// - A value compared in a Drift `where` (e.g. `isBiggerThanValue`) is not
///   converted: pass `.toUtc()` values.
class UtcDateTimeConverter extends TypeConverter<DateTime, DateTime> {
  const UtcDateTimeConverter();

  @override
  DateTime toSql(DateTime value) => value.toUtc();

  @override
  DateTime fromSql(DateTime fromDb) => fromDb.toUtc();
}

/// Current time in UTC, for `clientDefault`.
DateTime nowUtc() => DateTime.now().toUtc();

/// A date for raw SQL, in UTC like every stored date.
Variable<DateTime> utcVariable(DateTime value) => Variable(value.toUtc());
