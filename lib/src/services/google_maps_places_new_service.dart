import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:place_picker_google/src/services/google_maps_http_service.dart';

/// Default base URL of Places API (New).
const kPlacesNewBaseUrl = 'https://places.googleapis.com/v1/';

/// Places API (New) web service.
///
/// The API key goes in the `X-Goog-Api-Key` header and every call names the
/// fields it wants in the `X-Goog-FieldMask` header, so Google only bills for
/// those fields.
///
/// See https://developers.google.com/maps/documentation/places/web-service/op-overview
class GoogleMapsPlacesNewService extends GoogleMapsHTTPService {
  GoogleMapsPlacesNewService({
    super.apiKey,
    String? baseUrl,
    super.httpClient,
    super.apiHeaders,
  }) : super(apiPath: '', baseUrl: baseUrl ?? kPlacesNewBaseUrl);

  /// Fields read from an autocomplete response.
  static const autocompleteFieldMask = 'suggestions.placePrediction.placeId,'
      'suggestions.placePrediction.text,'
      'suggestions.placePrediction.structuredFormat';

  /// Fields the picker always needs from place details.
  static const detailsFieldMask = ['id', 'location'];

  /// Fields read from a nearby search response.
  static const nearbyFieldMask = 'places.id,'
      'places.displayName,'
      'places.location,'
      'places.iconMaskBaseUri,'
      'places.iconBackgroundColor';

  Map<String, String> _headers(String fieldMask) => {
        ...?apiHeaders,
        'X-Goog-Api-Key': ?apiKey,
        'X-Goog-FieldMask': fieldMask,
      };

  String _endpoint(String path, [Map<String, String>? queryParameters]) => url
      .replace(
        path: '${url.path}$path',
        queryParameters: (queryParameters == null || queryParameters.isEmpty)
            ? null
            : queryParameters,
      )
      .toString();

  /// `POST places:autocomplete`.
  ///
  /// [body] is the JSON request body, see
  /// https://developers.google.com/maps/documentation/places/web-service/place-autocomplete
  Future<http.Response> autocomplete(Map<String, dynamic> body) {
    return doPost(
      _endpoint('places:autocomplete'),
      jsonEncode(body),
      headers: _headers(autocompleteFieldMask),
    );
  }

  /// `GET places/{placeId}`.
  ///
  /// [fields] are added to [detailsFieldMask].
  Future<http.Response> details(
    String placeId, {
    List<String> fields = const [],
    String? sessionToken,
    String? language,
    String? region,
  }) {
    final fieldMask = {...detailsFieldMask, ...fields}.join(',');
    return doGet(
      _endpoint('places/$placeId', {
        'languageCode': ?language,
        'regionCode': ?region,
        'sessionToken': ?sessionToken,
      }),
      headers: _headers(fieldMask),
    );
  }

  /// `POST places:searchNearby`.
  ///
  /// [body] is the JSON request body, see
  /// https://developers.google.com/maps/documentation/places/web-service/nearby-search
  Future<http.Response> searchNearby(Map<String, dynamic> body) {
    return doPost(
      _endpoint('places:searchNearby'),
      jsonEncode(body),
      headers: _headers(nearbyFieldMask),
    );
  }
}
