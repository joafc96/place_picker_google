import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/entities/configs/selected_place_config.dart';
import 'package:place_picker_google/src/widgets/picker_message.dart';
import 'package:place_picker_google/src/widgets/skeleton.dart';
import 'package:place_picker_google/src/widgets/skin/picker_motion.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// The selected place's name and address with the Confirm button.
///
/// While [isLoading] it shows a pulsing placeholder and Confirm is disabled,
/// so a half resolved place can't be picked. With [errorText] it says what
/// went wrong, offers [onRetry] when set, and keeps Confirm disabled. New
/// content fades in.
class SelectedPlace extends StatelessWidget {
  /// Name of the selected place
  final String? locationName;

  /// Formatted address of the selected place
  final String? formattedAddress;

  /// Called when Confirm is pressed. Null disables the button.
  final VoidCallback? onTap;

  final SelectedPlaceConfig selectedPlaceConfig;

  /// True while the address is being looked up.
  final bool isLoading;

  /// What a screen reader announces while [isLoading].
  final String loadingLabel;

  /// Shown instead of the place when looking it up failed.
  final String? errorText;

  /// Looks the place up again. Offered with [errorText].
  final VoidCallback? onRetry;

  /// Label of the retry button.
  final String retryLabel;

  const SelectedPlace({
    super.key,
    required this.onTap,
    required this.selectedPlaceConfig,
    this.locationName,
    this.formattedAddress,
    this.isLoading = false,
    this.loadingLabel = 'Finding place...',
    this.errorText,
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  @override
  Widget build(BuildContext context) {
    final skin = PickerSkin.of(context);
    final config = selectedPlaceConfig;
    final buttonStyle =
        config.actionButtonStyle?.merge(skin.confirmButtonStyle(context)) ??
        skin.confirmButtonStyle(context);

    return Padding(
      padding:
          config.contentPadding ?? const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AnimatedSwitcher(
            duration: PickerMotion.of(context, PickerMotion.fade),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?current],
            ),
            child: isLoading
                ? AddressSkeleton(
                    key: const ValueKey('loading'),
                    label: loadingLabel,
                  )
                : errorText != null
                ? PickerMessage(
                    key: ValueKey('error|$errorText'),
                    text: errorText!,
                    actionLabel: retryLabel,
                    onAction: onRetry,
                  )
                : _PlaceText(
                    key: ValueKey('$locationName|$formattedAddress'),
                    name: locationName,
                    address: formattedAddress,
                    nameStyle: skin
                        .placeNameStyle(context)
                        .merge(config.locationNameStyle),
                    addressStyle: skin
                        .placeAddressStyle(context)
                        .merge(config.formattedAddressStyle),
                  ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: isLoading || errorText != null ? null : onTap,
            style: buttonStyle,
            child: config.actionButtonChild ?? Text(config.actionButtonText),
          ),
        ],
      ),
    );
  }
}

class _PlaceText extends StatelessWidget {
  const _PlaceText({
    super.key,
    required this.name,
    required this.address,
    required this.nameStyle,
    required this.addressStyle,
  });

  final String? name;
  final String? address;
  final TextStyle nameStyle;
  final TextStyle addressStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name != null)
          Text(
            name!,
            style: nameStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (address != null) ...[
          const SizedBox(height: 4),
          Text(
            address!,
            style: addressStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
