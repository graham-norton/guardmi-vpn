import 'package:flutter/material.dart';

/// Animation Constants
///
/// Centralized animation durations and curves for consistent animations
/// throughout the app.

class AnimationConstants {
  // Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);

  // Curves
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;

  // Common animation values
  static const double scaleDown = 0.95;
  static const double scaleUp = 1.05;
  static const double fadeOut = 0.0;
  static const double fadeIn = 1.0;
}

/// Common animation helpers
class AnimationHelpers {
  /// Scale animation for button press
  static Animation<double> scaleAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 1.0,
      end: AnimationConstants.scaleDown,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: AnimationConstants.fastOutSlowIn,
    ));
  }

  /// Fade animation
  static Animation<double> fadeAnimation(
    AnimationController controller, {
    double begin = 0.0,
    double end = 1.0,
  }) {
    return Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(
        parent: controller,
        curve: AnimationConstants.easeInOut,
      ),
    );
  }

  /// Slide animation
  static Animation<Offset> slideAnimation(
    AnimationController controller, {
    Offset begin = const Offset(0, 1),
    Offset end = Offset.zero,
  }) {
    return Tween<Offset>(begin: begin, end: end).animate(
      CurvedAnimation(
        parent: controller,
        curve: AnimationConstants.fastOutSlowIn,
      ),
    );
  }

  /// Rotation animation
  static Animation<double> rotationAnimation(AnimationController controller) {
    return Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.linear,
      ),
    );
  }

  /// Staggered animation delay
  static Duration staggerDelay(int index, {int delayMs = 50}) {
    return Duration(milliseconds: index * delayMs);
  }
}
