import 'package:flutter/foundation.dart';

/// Platform checks that are safe to call on the web.
///
/// Named [PlatformInfo] so it never clashes with `dart:io`'s `Platform`.
class PlatformInfo {
  const PlatformInfo._();

  static bool get isWeb => kIsWeb;
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isiOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
}
