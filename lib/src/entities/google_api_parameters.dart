import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:place_picker_google/src/entities/component.dart';

/// Optional parameters sent with Places and Geocoding requests.
class GoogleAPIParameters {
  /// Session token for Google Places autocomplete.
  ///
  /// Leave it null and the picker manages tokens for you: one token per
  /// search, renewed after a place is picked, as Google's billing expects.
  final String? sessionToken;

  /// Position of the cursor in the search text.
  /// Sent as `inputOffset` (new API) or `offset` (legacy).
  final num? offset;

  /// Origin for calculating the distance to each suggestion.
  final LatLng? origin;

  /// Radius in meters around the current location used to bias or restrict
  /// autocomplete results, and the radius of the nearby places search.
  final num? radius;

  /// Language code for results, e.g. `en` or `de`.
  ///
  /// When null, the language of the app's current [Locale] is used.
  final String? language;

  /// Restrict autocomplete results to the circle given by the current
  /// location and [radius]. Needs [radius] to be set.
  final bool strictbounds;

  /// Region code (ccTLD) used to format and bias results, e.g. `us` or `de`.
  ///
  /// When null, no region is sent and Google decides.
  final String? region;

  /// Place types to include in autocomplete results.
  ///
  /// With Places API (New) at most 5 are sent, or one of `(cities)` and
  /// `(regions)` on its own.
  final List<String> types;

  /// Components that restrict results to a specific area.
  /// components: [Component(Component.country, "us")]
  ///
  /// With Places API (New) only [Component.country] is supported, up to 15
  /// countries.
  final List<Component> components;

  /// Extra fields to request from place details.
  ///
  /// With Places API (New) use the new field names, e.g. `addressComponents`
  /// or `nationalPhoneNumber`. The picker always asks for `id` and `location`.
  /// See https://developers.google.com/maps/documentation/places/web-service/place-details
  ///
  /// With the legacy API use the legacy names, e.g. `geometry` or
  /// `formatted_address`.
  final List<String> fields;

  const GoogleAPIParameters({
    this.sessionToken,
    this.offset,
    this.origin,
    this.radius,
    this.language,
    this.region,
    this.strictbounds = false,
    this.types = const [],
    this.components = const [],
    this.fields = const [],
  });
}
