import 'dart:math' as math;

extension NumExtensions on num {
  double toRadians() {
    return this * (math.pi / 180);
  }

  double toDegrees() {
    return this * (180 / math.pi);
  }

  double map(double inMin, double inMax, double outMin, double outMax) {
    final double fromAbs = this - inMin;
    final double fromMaxAbs = inMax - inMin;

    final double normal = fromAbs / fromMaxAbs;

    final double toMaxAbs = outMax - outMin;
    final double toAbs = toMaxAbs * normal;
    return toAbs + outMin;
  }

  bool isNearlyEqualTo(num other, [double tolerance = 0.0001]) {
    return (this - other).abs() < tolerance;
  }

  String durationMillisToString() {
    Duration duration = Duration(milliseconds: toInt());
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}
