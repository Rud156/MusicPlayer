import 'package:intl/intl.dart';

sealed class ClockUtils {
  static const int MillisecondsInSecond = 1000;
  static const int SecondsInMinute = 60;
  static const int MinutesInHour = 60;
  static const int DaysInWeek = 7;
  static const int DaysInMonth = 30;
}

extension DateTimeUtils on DateTime {
  // ignore: non_constant_identifier_names
  static final DateFormat _DefaultDateFormat = DateFormat("MMMM dd yyyy");

  static String _formatHours(int count) {
    return Intl.plural(count, one: '$count hr', other: '$count hrs', args: [count]);
  }

  static String _formatMinutes(int count) {
    return Intl.plural(count, zero: '$count mins', one: '$count min', other: '$count mins', args: [count]);
  }

  static String _formatSeconds(int count) {
    return Intl.plural(count, zero: '$count secs', one: '$count sec', other: '$count secs', args: [count]);
  }

  String toDateString() {
    return _DefaultDateFormat.format(this);
  }
}

extension DurationUtils on Duration {
  String toTimeString() {
    final hours = inHours.remainder(24);
    final minutes = inMinutes.remainder(60);
    final seconds = inSeconds.remainder(60);

    StringBuffer buffer = StringBuffer();
    if (hours > 0) {
      buffer.write(DateTimeUtils._formatHours(hours));
    }
    if (minutes > 0) {
      if (buffer.isNotEmpty) {
        buffer.write(" ");
      }
      buffer.write(DateTimeUtils._formatMinutes(minutes));
    }
    if (seconds > 0) {
      if (buffer.isNotEmpty) {
        buffer.write(" ");
      }
      buffer.write(DateTimeUtils._formatSeconds(seconds));
    }

    return buffer.toString();
  }
}
