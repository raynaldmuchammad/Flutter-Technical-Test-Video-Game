import 'package:intl/intl.dart';

/// Builds the `dates=start,end` query value RAWG expects, defaulting to
/// "the last 12 months up to today" as described in the assignment:
/// "Replace end date with the current date, replace start date minus 1 year
/// from current date."
class DateRange {
  static final DateFormat _formatter = DateFormat('yyyy-MM-dd');

  static String lastYearUntilToday({DateTime? now}) {
    final today = now ?? DateTime.now();
    final oneYearAgo = DateTime(today.year - 1, today.month, today.day);
    return '${_formatter.format(oneYearAgo)},${_formatter.format(today)}';
  }
}
