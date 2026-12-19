import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Nearby place data will be deserialized into this model.
class NearbyPlace {
  /// The human-readable name of the location provided. This value is provided
  /// for [LocationResult.name] when the user selects this nearby place.
  final String? name;

  /// URL of the icon identifying the kind of place provided.
  /// Eg. lodging, chapel, hospital, etc.
  ///
  /// With Places API (New) this is a monochrome mask icon. Draw it in a
  /// light color on top of [iconBackgroundColor].
  final String? icon;

  /// Background color for [icon] as a hex string, e.g. `#7B9EB0`.
  /// Only set by Places API (New).
  final String? iconBackgroundColor;

  /// Latitude/Longitude of the provided location.
  final LatLng? latLng;

  const NearbyPlace({
    this.name,
    this.icon,
    this.iconBackgroundColor,
    this.latLng,
  });

  factory NearbyPlace.fromJson(Map<String, dynamic> json) => NearbyPlace(
        name: json["name"],
        icon: json["icon"],
        iconBackgroundColor: json["iconBackgroundColor"],
        latLng: _latLngFromJson(json["latLng"]),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "icon": icon,
        "iconBackgroundColor": iconBackgroundColor,
        "latLng": latLng != null
            ? {'lat': latLng!.latitude, 'lng': latLng!.longitude}
            : null,
      };

  static LatLng? _latLngFromJson(dynamic value) {
    if (value is LatLng) return value;
    if (value is Map) {
      final lat = value['lat'];
      final lng = value['lng'];
      if (lat is num && lng is num) {
        return LatLng(lat.toDouble(), lng.toDouble());
      }
    }
    return null;
  }
}
