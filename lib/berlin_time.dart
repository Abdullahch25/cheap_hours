/// Converts a UTC time to Berlin clock time, whatever the device's time zone.
/// Use the result only for display.
DateTime toBerlinTime(DateTime utc) {
  // EU summer time starts and ends at 01:00 UTC on the last Sunday of
  // March and October.
  final summerStart = _lastSundayAt1Utc(utc.year, DateTime.march);
  final summerEnd = _lastSundayAt1Utc(utc.year, DateTime.october);
  final isSummer = !utc.isBefore(summerStart) && utc.isBefore(summerEnd);

  return utc.add(Duration(hours: isSummer ? 2 : 1));
}

/// Only works for months with 31 days, like March and October.
DateTime _lastSundayAt1Utc(int year, int month) {
  final lastDay = DateTime.utc(year, month, 31, 1);
  // weekday is 1 for Monday to 7 for Sunday, so % 7 gives days since Sunday.
  return lastDay.subtract(Duration(days: lastDay.weekday % 7));
}

/// Example: "at 13:15", or "tomorrow at 02:00" if it is not today.
String formatBerlinTime(DateTime utc, {required DateTime now}) {
  final time = toBerlinTime(utc);
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');

  final isToday = time.day == toBerlinTime(now).day;
  return isToday ? 'at $hour:$minute' : 'tomorrow at $hour:$minute';
}
