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
}
