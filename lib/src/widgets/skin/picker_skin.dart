import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/entities/configs/my_location_fab_config.dart';
import 'package:place_picker_google/src/utils/enums.dart';
import 'package:place_picker_google/src/widgets/skin/cupertino_picker_skin.dart';
import 'package:place_picker_google/src/widgets/skin/material_picker_skin.dart';

/// The platform look of the picker's chrome: the search bar, the locate
/// button, the address sheet, the suggestions panel and the pin.
///
/// One implementation per platform. The picker asks the skin for each part
/// and never checks which platform it runs on, so a new look is a new skin,
/// not a branch in every widget.
abstract class PickerSkin {
  const PickerSkin();

  /// The one place a look is chosen.
  factory PickerSkin.resolve(PickerStyle style, TargetPlatform platform) {
    final isApple = switch (style) {
      PickerStyle.cupertino => true,
      PickerStyle.material => false,
      PickerStyle.adaptive => platform == TargetPlatform.iOS ||
          platform == TargetPlatform.macOS,
    };
    return isApple ? const CupertinoPickerSkin() : const MaterialPickerSkin();
  }

  /// The skin of the nearest [PickerSkinScope], else the platform's own.
  static PickerSkin of(BuildContext context) =>
      PickerSkinScope.maybeOf(context) ??
      PickerSkin.resolve(PickerStyle.adaptive, Theme.of(context).platform);

  /// The surface around the search field.
  Widget searchBar(BuildContext context, {required Widget field});

  /// A button beside a focused search field that leaves the search, or
  /// null when the platform has none (Android leaves with Back).
  Widget? cancelSearchButton(
    BuildContext context, {
    required bool visible,
    required String label,
    required VoidCallback onPressed,
  });

  /// The icon at the start of the search field.
  Widget searchIcon(BuildContext context);

  /// The icon that clears the search field.
  Widget clearIcon(BuildContext context);

  /// The button that moves the map to the user's position. Shows
  /// [activityIndicator] while [busy].
  Widget locateButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required bool busy,
    required MyLocationFABConfig config,
  });

  /// The sheet at the bottom that holds the selected place.
  Widget sheet(BuildContext context, {required Widget child});

  /// The panel under the search field that holds suggestions.
  Widget suggestionsPanel(BuildContext context, {required Widget child});

  /// The icon at the start of each suggestion.
  Widget suggestionLeading(BuildContext context);

  /// How a pressed row reacts: a ripple on Android, none on iOS.
  InteractiveInkFeatureFactory get splashFactory;

  /// The look of the Confirm button.
  ButtonStyle confirmButtonStyle(BuildContext context);

  TextStyle placeNameStyle(BuildContext context);

  TextStyle placeAddressStyle(BuildContext context);

  /// The pin, its tip at the bottom centre.
  Widget pinHead(BuildContext context);

  /// A spinner for loading states.
  Widget activityIndicator(BuildContext context);

  /// The fill of loading placeholders.
  Color skeletonColor(BuildContext context);

  /// Asks the user a yes or no question in the platform's dialog. Returns
  /// true for [ok], false for [cancel], null when dismissed.
  Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String cancel,
    required String ok,
  });

  /// The tap felt as the pin lands.
  void pinDropFeedback() => HapticFeedback.selectionClick();
}

/// Hands a [PickerSkin] to every part of the picker below it.
class PickerSkinScope extends InheritedWidget {
  const PickerSkinScope({super.key, required this.skin, required super.child});

  final PickerSkin skin;

  static PickerSkin? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PickerSkinScope>()?.skin;

  @override
  bool updateShouldNotify(PickerSkinScope oldWidget) =>
      skin.runtimeType != oldWidget.skin.runtimeType;
}

/// The soft shadow under floating chrome, shared by both skins.
const floatingShadow = [
  BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 2)),
];
