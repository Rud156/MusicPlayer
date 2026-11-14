import 'package:intl/intl.dart';

sealed class ClockUtils {
  static const int MillisecondsInSecond = 1000;
  static const int SecondsInMinute = 60;
  static const int MinutesInHour = 60;
  static const int DaysInWeek = 7;
}

extension DateTimeUtils on DateTime {
  // ignore: non_constant_identifier_names
  static final DateFormat _DefaultDateFormat = DateFormat("MMMM dd yyyy");

  String toDateString() {
    return _DefaultDateFormat.format(this);
  }
}
