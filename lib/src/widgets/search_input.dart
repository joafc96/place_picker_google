import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// Custom Search input field, showing the search and clear icons.
class SearchInput extends StatefulWidget {
  /// Value changed callback for search input field
  final ValueChanged<String> onSearchInput;

  ///  Search input decoration config
  final SearchInputDecorationConfig decorationConfig;

  ///  Search input config
  final SearchInputConfig inputConfig;

  /// Controller for the text. When given, the caller owns and disposes it.
  final TextEditingController? editController;

  /// Focus node for the field. When given, the caller owns and disposes it.
  /// Falls back to [SearchInputConfig.focusNode].
  final FocusNode? focusNode;

  const SearchInput({
    super.key,
    required this.onSearchInput,
    required this.decorationConfig,
    required this.inputConfig,
    this.editController,
    this.focusNode,
  });

  @override
  State<StatefulWidget> createState() => SearchInputState();
}

class SearchInputState extends State<SearchInput> {
  late final TextEditingController editController;

  /// True when this state created [editController] and so must dispose it.
  late final bool _ownsController;

  Timer? debouncer;

  bool hasSearchEntry = false;

  /// Last text seen, so cursor moves don't restart the search.
  String _lastText = '';

  @override
  void initState() {
    super.initState();
    _ownsController = widget.editController == null;
    editController =
        widget.editController ??
        TextEditingController(text: widget.inputConfig.initialValue ?? '');
    _lastText = editController.text;
    hasSearchEntry = _lastText.isNotEmpty;
    editController.addListener(onSearchInputChange);
  }

  @override
  void dispose() {
    debouncer?.cancel();
    editController.removeListener(onSearchInputChange);
    if (_ownsController) editController.dispose();

    super.dispose();
  }

  void onSearchInputChange() {
    final text = editController.text;

    /// The listener also fires for selection changes. Only react to text.
    if (text == _lastText) return;
    _lastText = text;

    /// Keeps the clear icon right, also when the text is cleared from outside.
    if (hasSearchEntry != text.isNotEmpty) {
      setState(() => hasSearchEntry = text.isNotEmpty);
    }

    debouncer?.cancel();

    if (text.isEmpty) {
      widget.onSearchInput(text);
      return;
    }

    debouncer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) widget.onSearchInput(editController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.decorationConfig;
    final skin = PickerSkin.of(context);
    final inputTheme = Theme.of(context).inputDecorationTheme;

    final field = TextFormField(
      keyboardType: widget.inputConfig.keyboardType,
      focusNode: widget.focusNode ?? widget.inputConfig.focusNode,
      textAlignVertical: widget.inputConfig.textAlignVertical,
      autofocus: widget.inputConfig.autofocus,
      style: widget.inputConfig.style,
      textCapitalization: widget.inputConfig.textCapitalization,
      textAlign: widget.inputConfig.textAlign,
      textDirection: widget.inputConfig.textDirection,
      showCursor: widget.inputConfig.showCursor,
      decoration: InputDecoration(
        label: config.label,
        labelText: config.labelText,
        labelStyle: config.labelStyle,
        helperText: config.helperText,
        helperStyle: config.helperStyle,
        helperMaxLines: config.helperMaxLines,
        hintText: config.hintText,
        hintStyle: config.hintStyle,
        hintTextDirection: config.hintTextDirection,
        hintFadeDuration: config.hintFadeDuration,
        hintMaxLines: config.hintMaxLines,
        prefixIcon: config.prefixIcon ?? skin.searchIcon(context),
        prefixIconConstraints: config.prefixIconConstraints,
        prefixIconColor: config.prefixIconColor,
        prefixText: config.prefixText,
        prefixStyle: config.prefixStyle,
        suffixIcon: hasSearchEntry
            ? Semantics(
                button: true,
                label: 'Clear search',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: editController.clear,
                  child: config.suffixIcon ?? skin.clearIcon(context),
                ),
              )
            : null,
        suffixIconConstraints: config.suffixIconConstraints,
        suffixIconColor: config.suffixIconColor,
        suffixText: config.suffixText,
        suffixStyle: config.suffixStyle,
        errorBorder: config.errorBorder,
        focusedBorder: config.focusedBorder,
        focusedErrorBorder: config.focusedErrorBorder,
        disabledBorder: config.disabledBorder,
        enabledBorder: config.enabledBorder,
        border: config.border ?? inputTheme.border ?? InputBorder.none,
        isDense: config.isDense,
        // The skin draws the surface around the field, so the field itself
        // is only filled when a colour is set here or in the app's theme.
        filled:
            config.filled ??
            (config.fillColor != null || inputTheme.fillColor != null),
        fillColor: config.fillColor ?? inputTheme.fillColor,
        contentPadding: config.contentPadding,
        enabled: config.enabled,
        constraints: config.constraints,
      ),
      controller: editController,
    );

    if (config.elevation <= 0) return field;

    return Material(
      color: Colors.transparent,
      elevation: config.elevation,
      shadowColor: config.shadowColor,
      borderRadius: config.borderRadius,
      child: field,
    );
  }
}
