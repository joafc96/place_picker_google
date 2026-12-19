import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/widgets/index.dart';
import 'package:place_picker_google/src/widgets/skeleton.dart';
import 'package:place_picker_google/src/entities/index.dart';

class NearbyPlaces extends StatelessWidget {
  final List<NearbyPlace> nearbyPlaces;
  final ValueChanged<NearbyPlace>? onNearbyPlaceClicked;

  /// Text to display nearby place
  final String? nearbyPlaceText;

  final TextStyle? nearbyPlaceItemStyle;
  final TextStyle? nearbyPlaceStyle;

  /// True while the places are loading: placeholder rows show instead.
  final bool isLoading;

  /// What a screen reader announces while [isLoading].
  final String loadingLabel;

  const NearbyPlaces({
    super.key,
    required this.nearbyPlaces,
    required this.nearbyPlaceText,
    this.onNearbyPlaceClicked,
    this.nearbyPlaceStyle,
    this.nearbyPlaceItemStyle,
    this.isLoading = false,
    this.loadingLabel = 'Finding place...',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height / 3.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Divider(),
          if (nearbyPlaceText != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                nearbyPlaceText!,
                style: nearbyPlaceStyle ?? const TextStyle(fontSize: 16),
              ),
            ),
          Expanded(
            child: isLoading
                ? SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: RowsSkeleton(
                      label: loadingLabel,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: nearbyPlaces.length,
                    itemBuilder: (context, index) {
                      final place = nearbyPlaces[index];
                      return NearbyPlaceItem(
                        nearbyPlace: place,
                        onTap: () {
                          if (place.latLng != null && place.name != null) {
                            onNearbyPlaceClicked?.call(place);
                          }
                        },
                        nearbyPlaceStyle: nearbyPlaceItemStyle,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
