import 'package:flutter/widgets.dart';

/// Every duration the picker animates with, in one place.
///
/// Read them through [of], so Reduce Motion turns them all off.
abstract final class PickerMotion {
  /// The camera gliding to a place.
  static const camera = Duration(milliseconds: 350);

  /// The pin lifting as a drag starts.
  static const lift = Duration(milliseconds: 200);

  /// The pin dropping back, with its bounce.
  static const drop = Duration(milliseconds: 450);

  /// Text and panels fading between states.
  static const fade = Duration(milliseconds: 200);

  /// One beat of the loading pulse.
  static const pulse = Duration(milliseconds: 700);

  /// True when the user asked the system to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
