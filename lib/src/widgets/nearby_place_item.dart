import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/src/entities/index.dart';

class NearbyPlaceItem extends StatelessWidget {
  final NearbyPlace nearbyPlace;
  final VoidCallback onTap;
  final TextStyle? nearbyPlaceStyle;

  const NearbyPlaceItem({
    super.key,
    required this.nearbyPlace,
    required this.onTap,
    this.nearbyPlaceStyle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: <Widget>[
            _PlaceIcon(
              url: nearbyPlace.icon,
              backgroundColor: _parseHexColor(nearbyPlace.iconBackgroundColor),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Text(
                nearbyPlace.name ?? '',
                style: nearbyPlaceStyle ?? const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Parses `#RRGGBB` into a [Color]. Returns null for anything else.
  static Color? _parseHexColor(String? hex) {
    if (hex == null) return null;
    final value = hex.replaceFirst('#', '');
    if (value.length != 6) return null;
    final rgb = int.tryParse(value, radix: 16);
    return rgb == null ? null : Color(0xFF000000 | rgb);
  }
}

/// Icon of a nearby place.
///
/// Places API (New) sends a white mask icon plus a background color, so it is
/// drawn in a colored circle. Legacy icons are drawn as they are.
class _PlaceIcon extends StatelessWidget {
  const _PlaceIcon({required this.url, this.backgroundColor});

  final String? url;
  final Color? backgroundColor;

  static const double _size = 16;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) {
      return const Icon(Icons.place, size: _size, color: Colors.grey);
    }

    final image = Image.network(
      url,
      width: _size,
      height: _size,
      color: backgroundColor != null ? Colors.white : null,
      errorBuilder: (_, _, _) =>
          const Icon(Icons.place, size: _size, color: Colors.grey),
    );

    if (backgroundColor == null) return image;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: image,
    );
  }
}
