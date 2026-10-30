import 'dart:math';

extension NumExtensions on num {
  double degreeToRadian() {
    return this * (pi / 180);
  }

  double radianToDegree() {
    return this * (180 / pi);
  }
}
