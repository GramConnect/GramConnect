import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static const _indiaOffset = Duration(hours: 5, minutes: 30);

  static DateTime indiaTime(DateTime instant) =>
      instant.toUtc().add(_indiaOffset);

  static DateTime dateFromInstant(DateTime instant) {
    final date = indiaTime(instant);
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime startOfIndiaDay(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).subtract(_indiaOffset);

  static DateTime expiryAfter(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day + 1).subtract(_indiaOffset);

  static String formatDate(DateTime instant) =>
      formatCalendarDate(indiaTime(instant));

  static String formatCalendarDate(DateTime date) =>
      DateFormat('d MMM yyyy', 'en_US').format(date);

  static String formatDateTime(DateTime instant) =>
      "${DateFormat('d MMM yyyy, h:mm a', 'en_US').format(indiaTime(instant))} IST";
}
