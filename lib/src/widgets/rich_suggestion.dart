import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/entities/auto_complete_item.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// One row in the suggestions panel: the place's name with the typed part
/// in bold, and its address underneath.
///
/// Without [onTap] it is a plain message row, e.g. "No results found".
class RichSuggestion extends StatelessWidget {
  final VoidCallback? onTap;
  final AutoCompleteItem autoCompleteItem;

  const RichSuggestion({
    super.key,
    required this.autoCompleteItem,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = PickerSkin.of(context);
    final colors = Theme.of(context).colorScheme;
    final item = autoCompleteItem;
    final hasTwoLines = item.mainText != null && item.secondaryText != null;
    final title = hasTwoLines ? item.mainText! : (item.text ?? '');

    return InkWell(
      onTap: onTap,
      splashFactory: skin.splashFactory,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (onTap != null) ...[
              skin.suggestionLeading(context),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(children: getStyledTexts(context, title)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (hasTwoLines)
                    Text(
                      item.secondaryText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Splits [text] into the part before the match, the match (bold) and the
  /// rest. Offsets outside the text are clamped, so a bad offset from the
  /// API never throws.
  List<TextSpan> getStyledTexts(BuildContext context, [String? text]) {
    final colors = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: 16, color: colors.onSurface);
    final value = text ?? autoCompleteItem.text ?? '';

    final start = (autoCompleteItem.offset ?? 0).clamp(0, value.length);
    final end =
        (start + (autoCompleteItem.length ?? 0)).clamp(start, value.length);

    return [
      if (start > 0) TextSpan(text: value.substring(0, start), style: style),
      if (end > start)
        TextSpan(
          text: value.substring(start, end),
          style: style.copyWith(fontWeight: FontWeight.w700),
        ),
      if (end < value.length)
        TextSpan(text: value.substring(end), style: style),
    ];
  }
}
