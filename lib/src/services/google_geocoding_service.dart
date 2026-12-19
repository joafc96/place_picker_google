import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:place_picker_google/src/services/google_maps_http_service.dart';

/// Geocoding API web service.
///
/// See https://developers.google.com/maps/documentation/geocoding/requests-reverse-geocoding
class GoogleGeocodingService extends GoogleMapsHTTPService {
  GoogleGeocodingService({
    super.apiKey,
    super.baseUrl,
    super.httpClient,
    super.apiHeaders,
    super.apiPath = '',
  });

  /// Addresses at [latLng], most precise first.
  ///
  /// [language] is the language code for the results, e.g. `en`.
  /// [region] is the region code that biases them, e.g. `us`.
  Future<http.Response> reverseGeocode(
    LatLng latLng, {
    String? language,
    String? region,
  }) {
    final url = this.url.replace(
      path: '${this.url.path}geocode/json',
      queryParameters: {
        'key': ?apiKey,
        'language': ?language,
        'latlng': '${latLng.latitude},${latLng.longitude}',
        'region': ?region,
      },
    );

    return doGet(url.toString(), headers: apiHeaders);
  }
}
