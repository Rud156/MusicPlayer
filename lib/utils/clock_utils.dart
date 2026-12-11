import 'package:any_date/any_date.dart';
import 'package:intl/intl.dart';

sealed class ClockUtils {
  static const int MillisecondsInSecond = 1000;
  static const int SecondsInMinute = 60;
  static const int MinutesInHour = 60;
  static const int DaysInWeek = 7;
  static const int DaysInMonth = 30;
}

sealed class DateUtils {
  // Spotify Date Format (YYYY or YYYY-MM)...
  static final RegExp _partialDateRegex = RegExp(r'^(\d{4})(?:-(\d{1,2}))?$');
  static const AnyDate _anyDateParser = AnyDate();

  static DateTime parsePartialDate(String dateString) {
    final String trimmed = dateString.trim();
    final RegExpMatch? match = _partialDateRegex.firstMatch(trimmed);

    if (match != null) {
      final int year = int.parse(match.group(1)!);
      final int month = match.group(2) != null ? int.parse(match.group(2)!) : 1;
      if (month >= 1 && month <= 12) {
        return DateTime(year, month);
      }
    }

    return _anyDateParser.parse(trimmed);
  }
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
