import 'dart:convert';
import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:place_picker_google/src/entities/auto_complete_item.dart';
import 'package:place_picker_google/src/entities/component.dart';
import 'package:place_picker_google/src/entities/google_api_parameters.dart';
import 'package:place_picker_google/src/entities/near_by_place.dart';
import 'package:place_picker_google/src/services/google_api_exception.dart';
import 'package:place_picker_google/src/services/google_maps_places_new_service.dart';
import 'package:place_picker_google/src/services/google_maps_places_service.dart';
import 'package:place_picker_google/src/utils/enums.dart';

/// What the picker needs from a Places web service, whatever its version.
///
/// Each method returns the picker's own models, so the widget does not care
/// which API answered.
abstract class PlacesClient {
  factory PlacesClient({
    required PlacesApiVersion version,
    String? apiKey,
    String? baseUrl,
    http.Client? httpClient,
    Map<String, String>? apiHeaders,
  }) {
    switch (version) {
      case PlacesApiVersion.newApi:
        return NewPlacesClient(
          GoogleMapsPlacesNewService(
            apiKey: apiKey,
            baseUrl: baseUrl,
            httpClient: httpClient,
            apiHeaders: apiHeaders,
          ),
        );
      case PlacesApiVersion.legacy:
        return LegacyPlacesClient(
          GoogleMapsPlacesService(
            apiKey: apiKey,
            baseUrl: baseUrl,
            httpClient: httpClient,
            apiHeaders: apiHeaders,
          ),
        );
    }
  }

  /// Suggestions for [input]. An empty list means no results.
  ///
  /// [location] is the point results are biased to (or restricted to, with
  /// [GoogleAPIParameters.strictbounds]).
  Future<List<AutoCompleteItem>> autocomplete(
    String input, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
    LatLng? location,
  });

  /// Coordinates of [placeId], or null when Google returns none.
  Future<LatLng?> details(
    String placeId, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
  });

  /// Places around [location] within [radius] meters.
  Future<List<NearbyPlace>> nearby(
    LatLng location, {
    required num radius,
    String? language,
    String? region,
  });

  /// Closes the HTTP client, unless it was passed in from outside.
  void dispose();
}

/// [PlacesClient] for Places API (New).
class NewPlacesClient implements PlacesClient {
  NewPlacesClient(this.service);

  final GoogleMapsPlacesNewService service;

  /// Largest circle radius the API accepts, in meters.
  static const _maxRadius = 50000.0;

  @override
  Future<List<AutoCompleteItem>> autocomplete(
    String input, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
    LatLng? location,
  }) async {
    final countries = parameters.components
        .where((c) => c.component == Component.country)
        .map((c) => c.value.toLowerCase())
        .take(15)
        .toList();

    final radius = parameters.radius?.toDouble();
    // A restriction needs a radius above 0, otherwise Google returns nothing.
    final restrict = parameters.strictbounds && radius != null && radius > 0;

    final body = <String, dynamic>{
      'input': input,
      'sessionToken': sessionToken,
      'languageCode': ?language,
      'regionCode': ?parameters.region,
      if (parameters.types.isNotEmpty)
        'includedPrimaryTypes': parameters.types.take(5).toList(),
      if (countries.isNotEmpty) 'includedRegionCodes': countries,
      if (parameters.offset != null) 'inputOffset': parameters.offset!.toInt(),
      if (parameters.origin != null) 'origin': _latLng(parameters.origin!),
      if (location != null)
        (restrict ? 'locationRestriction' : 'locationBias'): {
          'circle': {
            'center': _latLng(location),
            'radius': math.min(radius ?? 0.0, _maxRadius),
          },
        },
    };

    final json = _decode(await service.autocomplete(body));
    final suggestions = json['suggestions'] as List? ?? const [];

    final items = <AutoCompleteItem>[];
    for (final suggestion in suggestions) {
      final prediction = suggestion is Map
          ? suggestion['placePrediction']
          : null;
      if (prediction is! Map) continue;

      final text = prediction['text'] as Map?;
      final fullText = text?['text'] as String?;
      final structured = prediction['structuredFormat'] as Map?;
      final matches = text?['matches'] as List?;
      final firstMatch = matches?.whereType<Map>().firstOrNull;

      // Google leaves startOffset out when it is 0.
      final start = (firstMatch?['startOffset'] as num?)?.toInt() ?? 0;
      final end = (firstMatch?['endOffset'] as num?)?.toInt() ?? start;

      items.add(
        AutoCompleteItem(
          id: prediction['placeId'] as String?,
          text: fullText,
          offset: start,
          length: end - start,
          mainText: (structured?['mainText'] as Map?)?['text'] as String?,
          secondaryText:
              (structured?['secondaryText'] as Map?)?['text'] as String?,
        ),
      );
    }
    return items;
  }

  @override
  Future<LatLng?> details(
    String placeId, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
  }) async {
    final json = _decode(
      await service.details(
        placeId,
        fields: parameters.fields,
        sessionToken: sessionToken,
        language: language,
        region: parameters.region,
      ),
    );
    return _parseLatLng(json['location']);
  }

  @override
  Future<List<NearbyPlace>> nearby(
    LatLng location, {
    required num radius,
    String? language,
    String? region,
  }) async {
    final body = <String, dynamic>{
      'locationRestriction': {
        'circle': {
          'center': _latLng(location),
          'radius': radius.toDouble().clamp(1.0, _maxRadius),
        },
      },
      'maxResultCount': 20,
      'languageCode': ?language,
      'regionCode': ?region,
    };

    final json = _decode(await service.searchNearby(body));
    final places = json['places'] as List? ?? const [];

    return [
      for (final place in places.whereType<Map>())
        NearbyPlace(
          name: (place['displayName'] as Map?)?['text'] as String?,
          icon: place['iconMaskBaseUri'] != null
              ? '${place['iconMaskBaseUri']}.png'
              : null,
          iconBackgroundColor: place['iconBackgroundColor'] as String?,
          latLng: _parseLatLng(place['location']),
        ),
    ];
  }

  @override
  void dispose() => service.dispose();

  static Map<String, double> _latLng(LatLng latLng) => {
    'latitude': latLng.latitude,
    'longitude': latLng.longitude,
  };

  static LatLng? _parseLatLng(dynamic location) {
    if (location is! Map) return null;
    final lat = location['latitude'];
    final lng = location['longitude'];
    if (lat is! num || lng is! num) return null;
    return LatLng(lat.toDouble(), lng.toDouble());
  }

  /// Decodes a response, throwing [GoogleApiException] for errors.
  ///
  /// Errors look like `{"error": {"code": 403, "message": ..., "status": ...}}`.
  static Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json;
    try {
      json = response.body.isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    } on FormatException {
      throw GoogleApiException('${response.statusCode}', response.body);
    }

    if (response.statusCode != 200) {
      final error = json['error'] as Map?;
      throw GoogleApiException(
        error?['status'] as String? ?? '${response.statusCode}',
        error?['message'] as String?,
      );
    }
    return json;
  }
}

/// [PlacesClient] for Places API (Legacy).
class LegacyPlacesClient implements PlacesClient {
  LegacyPlacesClient(this.service);

  final GoogleMapsPlacesService service;

  @override
  Future<List<AutoCompleteItem>> autocomplete(
    String input, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
    LatLng? location,
  }) async {
    final json = _decode(
      await service.autocomplete(
        input,
        sessionToken: sessionToken,
        offset: parameters.offset,
        origin: parameters.origin,
        location: location,
        radius: parameters.radius,
        language: language,
        types: parameters.types,
        components: parameters.components,
        strictBounds: parameters.strictbounds,
        region: parameters.region,
      ),
    );

    final predictions = json['predictions'] as List? ?? const [];
    final items = <AutoCompleteItem>[];
    for (final prediction in predictions.whereType<Map>()) {
      final matches = prediction['matched_substrings'] as List?;
      final firstMatch = matches?.whereType<Map>().firstOrNull;
      final structured = prediction['structured_formatting'] as Map?;

      items.add(
        AutoCompleteItem(
          id: prediction['place_id'] as String?,
          text: prediction['description'] as String?,
          offset: (firstMatch?['offset'] as num?)?.toInt() ?? 0,
          length: (firstMatch?['length'] as num?)?.toInt() ?? 0,
          mainText: structured?['main_text'] as String?,
          secondaryText: structured?['secondary_text'] as String?,
        ),
      );
    }
    return items;
  }

  @override
  Future<LatLng?> details(
    String placeId, {
    required GoogleAPIParameters parameters,
    required String sessionToken,
    String? language,
  }) async {
    final json = _decode(
      await service.details(
        placeId,
        sessionToken: sessionToken,
        // Without fields Google bills for every field. The picker needs only
        // the geometry.
        fields: parameters.fields.isEmpty
            ? const ['geometry']
            : parameters.fields,
        language: language,
        region: parameters.region,
      ),
    );

    final location =
        ((json['result'] as Map?)?['geometry'] as Map?)?['location'];
    if (location is! Map) return null;
    final lat = location['lat'];
    final lng = location['lng'];
    if (lat is! num || lng is! num) return null;
    return LatLng(lat.toDouble(), lng.toDouble());
  }

  @override
  Future<List<NearbyPlace>> nearby(
    LatLng location, {
    required num radius,
    String? language,
    String? region,
  }) async {
    final json = _decode(
      await service.nearbySearch(location, radius: radius, language: language),
    );

    final results = json['results'] as List? ?? const [];
    final places = <NearbyPlace>[];
    for (final item in results.whereType<Map>()) {
      final point = (item['geometry'] as Map?)?['location'] as Map?;
      final lat = point?['lat'];
      final lng = point?['lng'];
      places.add(
        NearbyPlace(
          name: item['name'] as String?,
          icon: item['icon'] as String?,
          latLng: (lat is num && lng is num)
              ? LatLng(lat.toDouble(), lng.toDouble())
              : null,
        ),
      );
    }
    return places;
  }

  @override
  void dispose() => service.dispose();

  /// Decodes a response, throwing [GoogleApiException] unless the status is
  /// `OK` or `ZERO_RESULTS`.
  static Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode != 200) {
      throw GoogleApiException('${response.statusCode}', response.body);
    }
    final json = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    final status = json['status'] as String?;
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      throw GoogleApiException(
        status ?? 'UNKNOWN_ERROR',
        json['error_message'] as String?,
      );
    }
    return json;
  }
}
