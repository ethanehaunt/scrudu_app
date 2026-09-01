import 'package:flutter/material.dart';

/// Single source of truth for all border radius in the app
/// Change radius here → entire app updates
class AppRadius {
  // Base radius values (in dp)
  static const double none = 0.0;
  static const double xs = 4.0;      // Small corners (input fields)
  static const double sm = 6.0;      // Small corners
  static const double md = 8.0;      // Medium corners (cards, buttons)
  static const double lg = 12.0;     // Large corners (modals)
  static const double xl = 16.0;     // Extra large corners
  static const double xxl = 24.0;    // Extra extra large corners
  static const double full = 999.0;  // Circle

  // Commonly used BorderRadius objects
  static const BorderRadius noneRadius = BorderRadius.all(Radius.circular(none));
  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlRadius = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius fullRadius = BorderRadius.all(Radius.circular(full));

  // Component-specific radius
  static const BorderRadius buttonRadius = mdRadius;
  static const BorderRadius cardRadius = mdRadius;
  static const BorderRadius inputRadius = smRadius;
  static const BorderRadius modalRadius = lgRadius;
  static const BorderRadius chipRadius = mdRadius;
  static const BorderRadius circleRadius = fullRadius;
}
