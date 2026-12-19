import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/entities/configs/my_location_fab_config.dart';
import 'package:place_picker_google/src/widgets/skin/picker_motion.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// Feels like Apple Maps: blurred materials, a sheet with a grabber, system
/// blue (the app's primary colour), no ripples.
class CupertinoPickerSkin extends PickerSkin {
  const CupertinoPickerSkin();

  static const _fieldRadius = BorderRadius.all(Radius.circular(12));
  static const _sheetRadius = BorderRadius.vertical(top: Radius.circular(24));

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Translucent fill of blurred chrome.
  static Color _material(BuildContext context) =>
      _isDark(context) ? const Color(0xC71C1C1E) : const Color(0xD9FFFFFF);

  static Color _secondaryLabel(BuildContext context) =>
      _isDark(context) ? const Color(0xFF98989F) : const Color(0xFF6C6C70);

  /// Blurred, translucent chrome with a soft shadow, as Apple Maps draws it.
  Widget _glass(
    BuildContext context, {
    required BorderRadius radius,
    required Widget child,
    Color? tint,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: floatingShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: ColoredBox(color: tint ?? _material(context), child: child),
        ),
      ),
    );
  }

  @override
  Widget searchBar(BuildContext context, {required Widget field}) {
    return _glass(context, radius: _fieldRadius, child: field);
  }

  /// "Cancel" slides in beside the focused field, as in Apple Maps.
  @override
  Widget? cancelSearchButton(
    BuildContext context, {
    required bool visible,
    required String label,
    required VoidCallback onPressed,
  }) {
    return AnimatedSize(
      duration: PickerMotion.of(context, PickerMotion.fade),
      curve: Curves.easeOutCubic,
      child: visible
          ? CupertinoButton(
              padding: const EdgeInsets.only(left: 12),
              minimumSize: const Size(44, 44),
              onPressed: onPressed,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  @override
  Widget searchIcon(BuildContext context) =>
      Icon(Icons.search, size: 20, color: _secondaryLabel(context));

  @override
  Widget clearIcon(BuildContext context) =>
      Icon(Icons.cancel, size: 18, color: _secondaryLabel(context));

  @override
  Widget locateButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required bool busy,
    required MyLocationFABConfig config,
  }) {
    final size = config.mini ? 40.0 : 44.0;
    return Semantics(
      button: true,
      label: config.tooltip,
      excludeSemantics: true,
      child: _glass(
        context,
        radius: const BorderRadius.all(Radius.circular(12)),
        tint: config.backgroundColor,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size(size, size),
          onPressed: busy ? null : onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: busy
                  ? activityIndicator(context)
                  : config.child ??
                        Icon(
                          Icons.near_me,
                          size: 20,
                          color:
                              config.foregroundColor ??
                              Theme.of(context).colorScheme.primary,
                        ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget sheet(BuildContext context, {required Widget child}) {
    return _glass(
      context,
      radius: _sheetRadius,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 5,
                margin: const EdgeInsets.only(top: 8, bottom: 12),
                decoration: BoxDecoration(
                  color: _isDark(context)
                      ? const Color(0xFF48484A)
                      : const Color(0xFFC7C7CC),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget suggestionsPanel(BuildContext context, {required Widget child}) {
    const radius = BorderRadius.all(Radius.circular(14));
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: floatingShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: _isDark(context) ? const Color(0xFF1C1C1E) : Colors.white,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget suggestionLeading(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Color(0xFFFF3B30),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.place, size: 18, color: Colors.white),
    );
  }

  @override
  InteractiveInkFeatureFactory get splashFactory => NoSplash.splashFactory;

  @override
  ButtonStyle confirmButtonStyle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      disabledBackgroundColor: _isDark(context)
          ? const Color(0xFF3A3A3C)
          : const Color(0xFFC7C7CC),
      disabledForegroundColor: Colors.white,
      minimumSize: const Size.fromHeight(50),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      elevation: 0,
      splashFactory: NoSplash.splashFactory,
    );
  }

  @override
  TextStyle placeNameStyle(BuildContext context) => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: Theme.of(context).colorScheme.onSurface,
  );

  @override
  TextStyle placeAddressStyle(BuildContext context) =>
      TextStyle(fontSize: 15, color: _secondaryLabel(context));

  @override
  Widget pinHead(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 52,
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF8E8E93),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget activityIndicator(BuildContext context) =>
      const CupertinoActivityIndicator();

  @override
  Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String cancel,
    required String ok,
  }) {
    return showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(ok),
          ),
        ],
      ),
    );
  }

  @override
  Color skeletonColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA);
}
