import 'dart:math' as math;

const int kMinHorizontalSwipeAngleDegrees = 20;
const int kDefaultHorizontalSwipeAngleDegrees = 35;
const double kDefaultHorizontalSwipeAngleDegreesDouble = 35;
const int kMaxHorizontalSwipeAngleDegrees = 45;

int clampHorizontalSwipeAngleDegrees(int degrees) {
  return degrees.clamp(
    kMinHorizontalSwipeAngleDegrees,
    kMaxHorizontalSwipeAngleDegrees,
  );
}

double horizontalSwipeMinHorizontalToVerticalRatio(double angleDegrees) {
  final double clamped = angleDegrees.clamp(
    kMinHorizontalSwipeAngleDegrees.toDouble(),
    kMaxHorizontalSwipeAngleDegrees.toDouble(),
  );
  return 1 / math.tan(clamped * math.pi / 180);
}
