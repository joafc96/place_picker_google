import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/entities/configs/my_location_fab_config.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// Feels like Google Maps on Material 3 Expressive: a pill search bar, a
/// rounded sheet with a handle, a big pill Confirm button, ripples.
class MaterialPickerSkin extends PickerSkin {
  const MaterialPickerSkin();

  @override
  Widget searchBar(BuildContext context, {required Widget field}) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      elevation: 3,
      shadowColor: Colors.black38,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: field,
      ),
    );
  }

  @override
  Widget? cancelSearchButton(
    BuildContext context, {
    required bool visible,
    required String label,
    required VoidCallback onPressed,
  }) => null;

  @override
  Widget searchIcon(BuildContext context) =>
      Icon(Icons.search, color: Theme.of(context).colorScheme.onSurface);

  @override
  Widget clearIcon(BuildContext context) =>
      Icon(Icons.close, color: Theme.of(context).colorScheme.onSurfaceVariant);

  @override
  Widget locateButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required bool busy,
    required MyLocationFABConfig config,
  }) {
    final colors = Theme.of(context).colorScheme;
    final foreground = config.foregroundColor ?? colors.primary;
    return FloatingActionButton(
      heroTag: config.heroTag,
      tooltip: config.tooltip,
      mini: config.mini,
      elevation: config.elevation ?? 3,
      shape:
          config.shape ??
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
      backgroundColor: config.backgroundColor ?? colors.surfaceContainerLowest,
      foregroundColor: foreground,
      onPressed: busy ? null : onPressed,
      child: busy
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: foreground,
              ),
            )
          : config.child ?? const Icon(Icons.my_location),
    );
  }

  @override
  Widget sheet(BuildContext context, {required Widget child}) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 2,
      shadowColor: Colors.black38,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                decoration: BoxDecoration(
                  color: colors.onSurfaceVariant.withValues(alpha: .4),
                  borderRadius: BorderRadius.circular(2),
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
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      elevation: 3,
      shadowColor: Colors.black38,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  @override
  Widget suggestionLeading(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.place_outlined,
        size: 20,
        color: colors.onSecondaryContainer,
      ),
    );
  }

  @override
  InteractiveInkFeatureFactory get splashFactory => InkRipple.splashFactory;

  @override
  ButtonStyle confirmButtonStyle(BuildContext context) {
    return FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    );
  }

  @override
  TextStyle placeNameStyle(BuildContext context) {
    final theme = Theme.of(context);
    return (theme.textTheme.titleLarge ?? const TextStyle(fontSize: 22))
        .copyWith(color: theme.colorScheme.onSurface);
  }

  @override
  TextStyle placeAddressStyle(BuildContext context) {
    final theme = Theme.of(context);
    return (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
        .copyWith(color: theme.colorScheme.onSurfaceVariant);
  }

  @override
  Widget pinHead(BuildContext context) =>
      const CustomPaint(size: Size(32, 44), painter: _TeardropPinPainter());

  @override
  Widget activityIndicator(BuildContext context) => const SizedBox(
    width: 24,
    height: 24,
    child: CircularProgressIndicator(strokeWidth: 2.5),
  );

  @override
  Color skeletonColor(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  @override
  Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String cancel,
    required String ok,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(ok),
          ),
        ],
      ),
    );
  }
}

/// The Google Maps pin: a red teardrop with a dark red dot.
class _TeardropPinPainter extends CustomPainter {
  const _TeardropPinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w / 2, h)
      ..cubicTo(w * .5, h, 0, h * .62, 0, h * .36)
      ..cubicTo(0, h * .16, w * .22, 0, w / 2, 0)
      ..cubicTo(w * .78, 0, w, h * .16, w, h * .36)
      ..cubicTo(w, h * .62, w * .5, h, w / 2, h)
      ..close();

    canvas.drawShadow(body, Colors.black, 3, false);
    canvas.drawPath(body, Paint()..color = const Color(0xFFEA4335));
    canvas.drawCircle(
      Offset(w / 2, h * .35),
      w * .17,
      Paint()..color = const Color(0xFFB31412),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
