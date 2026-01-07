import 'package:flutter/material.dart';

// LibertyTask Animation Constants & Utilities
// Based on the UX Specification animation timings

class AppDurations {
  AppDurations._();

  /// 100ms - Button press
  static const Duration buttonPress = Duration(milliseconds: 100);

  /// 150ms - Fast transitions (checkmark scale, hover)
  static const Duration fast = Duration(milliseconds: 150);

  /// 200ms - Standard transitions (colors, opacity, borders)
  static const Duration standard = Duration(milliseconds: 200);

  /// 250ms - Modal exit
  static const Duration modalExit = Duration(milliseconds: 250);

  /// 300ms - Content animations (slide, expand/collapse)
  static const Duration medium = Duration(milliseconds: 300);

  /// 400ms - Delay before task slide out
  static const Duration taskCompletionDelay = Duration(milliseconds: 400);

  /// 500ms - Elaborate effects
  static const Duration slow = Duration(milliseconds: 500);

  /// 700ms - Shine effect
  static const Duration shine = Duration(milliseconds: 700);

  /// 2000ms - Urgency pulse glow
  static const Duration urgencyPulse = Duration(milliseconds: 2000);
}

class AppCurves {
  AppCurves._();

  /// Standard easing for most transitions
  static const Curve standard = Curves.easeOut;

  /// Entrance animations
  static const Curve entrance = Curves.easeOut;

  /// Exit animations
  static const Curve exit = Curves.easeIn;

  /// Spring effect for checkmark, drop animations
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Modal slide up curve
  static const Curve modalEnter = Cubic(0.32, 0.72, 0.0, 1.0);

  /// Smooth easing for glow pulses
  static const Curve pulse = Curves.easeInOut;

  /// Linear for continuous animations
  static const Curve linear = Curves.linear;
}

/// Animation helper for reduced motion support
class AppAnimations {
  AppAnimations._();

  /// Check if reduced motion is enabled
  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.of(context).disableAnimations;
  }

  /// Get duration based on reduced motion preference
  static Duration getDuration(BuildContext context, Duration normalDuration) {
    if (shouldReduceMotion(context)) {
      return Duration.zero;
    }
    return normalDuration;
  }

  /// Standard fade transition
  static Widget fadeTransition({
    required Animation<double> animation,
    required Widget child,
  }) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }

  /// Slide from left transition (for new tasks)
  static Widget slideFromLeft({
    required Animation<double> animation,
    required Widget child,
    double offsetX = -0.3,
  }) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(offsetX, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: AppCurves.entrance,
      )),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  /// Slide to right transition (for completed tasks)
  static Widget slideToRight({
    required Animation<double> animation,
    required Widget child,
  }) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(1.0, 0),
      ).animate(CurvedAnimation(
        parent: animation,
        curve: AppCurves.exit,
      )),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1.0, end: 0.0).animate(animation),
        child: child,
      ),
    );
  }

  /// Scale transition (for checkmark, buttons)
  static Widget scaleTransition({
    required Animation<double> animation,
    required Widget child,
    double beginScale = 0.0,
    double endScale = 1.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: beginScale,
        end: endScale,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: AppCurves.spring,
      )),
      child: child,
    );
  }

  /// Rotation transition (for chevron)
  static Widget rotationTransition({
    required Animation<double> animation,
    required Widget child,
    double beginTurns = -0.25, // -90 degrees
    double endTurns = 0.0,
  }) {
    return RotationTransition(
      turns: Tween<double>(
        begin: beginTurns,
        end: endTurns,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: AppCurves.standard,
      )),
      child: child,
    );
  }
}

/// Animated container decoration for glows
class PulsingGlowDecoration extends BoxDecoration {
  PulsingGlowDecoration({
    required Color glowColor,
    required double glowIntensity,
    super.color,
    super.border,
    super.borderRadius,
  }) : super(
          boxShadow: [
            BoxShadow(
              color: glowColor,
              blurRadius: 12 + (12 * glowIntensity),
              spreadRadius: 0,
            ),
          ],
        );
}
