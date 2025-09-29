import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

// Animation timings
const int kLandingAnimDurationMs = 140;
const int kLandingAnimReverseDurationMs = 120;

// Controller bounds and defaults
const double kLandingAnimLowerBound = -0.05;
const double kLandingAnimUpperBound = 0.07;
const double kLandingAnimZero = 0.0;
const double kLandingAnimDefaultScale = 1.0;

// Hover/press deltas
const double kLandingHoverDelta = 0.05; // +5%
const double kLandingPressDelta = -0.02; // -2%

// Visual constants
const double kLandingBorderRadius = 14.0;
const double kLandingBorderWidth = 3.0;
const List<Color> kLandingGradientColors = <Color>[
  Color(0xFF6A5D4D), // warm taupe / earthy brown
  Color(0xFFA3C4BC), // soft muted teal
  Color(0xFFF2D388), // warm sand / soft yellow
  Color(0xFFE07A5F), // terracotta / muted coral
  Color(0xFF6A5D4D), // loop back to taupe
];

const List<double> kLandingGradientStops = <double>[0.0, 0.33, 0.66, 0.9, 1.0];

// Helpers
/// Normalize controller value into 0..1 range using configured bounds.
double landingAnimMod(double controllerValue,
    {double lower = kLandingAnimLowerBound,
    double upper = kLandingAnimUpperBound}) {
  final double span = (upper - lower);
  if (span == 0) return 0.0;
  return (controllerValue - lower) / span;
}

/// Compute rotating gradient angle with a subtle sway tied to hover/press state.
double landingGradientRotation(double spinRadians, double mod) {
  return spinRadians + (mod - 0.5) * 0.4;
}

/// Compute glow opacity (0.25..1.0) based on hover/press state.
double landingGlowOpacity(double mod) => 0.25 + 0.75 * mod;

/// Compute animated border thickness using lerp.
double landingBorderPad(double mod,
    {double base = kLandingBorderWidth, double delta = 3.0}) {
  return lerpDouble(base, base + delta, mod)!;
}

/// Compute rotating speed multiplier for the gradient (1x..3x) using hover state.
double landingSpinSpeed(double mod) => 1.0 + 2.0 * mod;

/// Convenience to compute the current spin value in radians based on controller value.
double landingSpinRadians(AnimationController controller,
    {double cyclesPerPeriod = 1.0}) {
  // controller.value 0..1 -> 0..2π * cycles
  return controller.value * 2 * math.pi * cyclesPerPeriod;
}
