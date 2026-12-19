import 'package:material_ui/material_ui.dart';

/// Look of the search field.
///
/// [border] and [fillColor] fall back to the app's [InputDecorationTheme]
/// when left null, so a `Theme` around the picker can style the field.
class SearchInputDecorationConfig {
  final Widget? label;
  final String? labelText;
  final TextStyle? labelStyle;

  final String? helperText;
  final TextStyle? helperStyle;
  final int? helperMaxLines;

  final String? hintText;
  final TextStyle? hintStyle;
  final TextDirection? hintTextDirection;
  final int? hintMaxLines;
  final Duration? hintFadeDuration;

  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Color? prefixIconColor;
  final String? prefixText;
  final TextStyle? prefixStyle;

  final Widget? suffixIcon;
  final BoxConstraints? suffixIconConstraints;
  final Color? suffixIconColor;
  final String? suffixText;
  final TextStyle? suffixStyle;

  final InputBorder? errorBorder;
  final InputBorder? focusedBorder;
  final InputBorder? focusedErrorBorder;
  final InputBorder? disabledBorder;
  final InputBorder? enabledBorder;
  final InputBorder? border;

  final bool? isDense;

  /// Whether the field is filled. Defaults to filled only when a fill
  /// colour is set here or in the app's [InputDecorationTheme], since the
  /// picker's platform look draws the surface around the field.
  final bool? filled;

  /// Fill color. Falls back to the app's [InputDecorationTheme.fillColor],
  /// then the theme's canvas color.
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final BoxConstraints? constraints;

  /// Shadow depth around the search field. Helps the field stand out from
  /// the map. `0` draws no shadow.
  final double elevation;

  /// Color of the shadow drawn when [elevation] is above `0`.
  final Color? shadowColor;

  /// Corner radius of the shadow drawn when [elevation] is above `0`.
  /// Match it to the radius of your [border].
  final BorderRadius? borderRadius;

  const SearchInputDecorationConfig({
    this.label,
    this.labelText,
    this.labelStyle,
    this.helperText,
    this.helperStyle,
    this.helperMaxLines,
    this.hintText,
    this.hintStyle,
    this.hintTextDirection,
    this.hintMaxLines,
    this.hintFadeDuration,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.prefixText,
    this.prefixStyle,
    this.prefixIconColor,
    this.suffixIcon,
    this.suffixText,
    this.suffixStyle,
    this.suffixIconColor,
    this.suffixIconConstraints,
    this.errorBorder,
    this.focusedBorder,
    this.focusedErrorBorder,
    this.disabledBorder,
    this.enabledBorder,
    this.border,
    this.isDense,
    this.filled,
    this.fillColor,
    this.contentPadding,
    this.enabled = true,
    this.constraints,
    this.elevation = 0,
    this.shadowColor,
    this.borderRadius,
  });
}
