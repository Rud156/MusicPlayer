import 'dart:math';

extension IntExtensions on int {
  double degreeToRadian() {
    return this * (pi / 180);
  }

  double radianToDegree() {
    return this * (180 / pi);
  }
}

extension DoubleExtensions on double {
  double degreeToRadian() {
    return this * (pi / 180);
  }

  double radianToDegree() {
    return this * (180 / pi);
  }
}
