import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// A short line telling the user something didn't work, with an optional
/// action such as "Try again" or "Settings".
///
/// Used in the sheet and in the suggestions panel, so every failure looks
/// and reads the same.
class PickerMessage extends StatelessWidget {
  const PickerMessage({
    super.key,
    required this.text,
    this.icon = Icons.error_outline,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String text;
  final IconData icon;

  /// Label of the action button. The button shows only when this and
  /// [onAction] are both set.
  final String? actionLabel;
  final VoidCallback? onAction;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = actionLabel;
    final action = onAction;

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Icon(icon, size: 22, color: colors.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 15, color: colors.onSurface),
              ),
            ),
            if (label != null && action != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: action,
                style: TextButton.styleFrom(
                  splashFactory: PickerSkin.of(context).splashFactory,
                  minimumSize: const Size(44, 44),
                ),
                child: Text(label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
