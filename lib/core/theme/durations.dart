/// Single source of truth for all animation durations in the app
/// Change durations here → entire app updates
class AppDurations {
  // Base duration values
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 1000);

  // Specific animation durations
  static const Duration pageTransition = medium;
  static const Duration buttonPress = fast;
  static const Duration formValidation = fast;
  static const Duration listItemAnimation = normal;
  static const Duration cardAnimation = normal;
  static const Duration modalAnimation = medium;
  static const Duration loadingAnimation = Duration(milliseconds: 1500);
  static const Duration successAnimation = Duration(milliseconds: 2000);

  // Delays for sequential animations
  static const Duration delaySmall = Duration(milliseconds: 100);
  static const Duration delayMedium = Duration(milliseconds: 200);
  static const Duration delayLarge = Duration(milliseconds: 300);

  // Debounce/Throttle durations
  static const Duration debounce = Duration(milliseconds: 300);
  static const Duration throttle = Duration(milliseconds: 100);
}
