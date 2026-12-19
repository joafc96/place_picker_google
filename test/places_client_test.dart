import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:place_picker_google/src/services/index.dart';

/// Records every request and answers with [body] and [status].
MockClient _client(
  List<http.Request> requests,
  Object body, {
  int status = 200,
}) {
  return MockClient((request) async {
    requests.add(request);
    return http.Response(jsonEncode(body), status);
  });
}

void main() {
  group('NewPlacesClient', () {
    test(
      'autocomplete sends a JSON body with key and field mask headers',
      () async {
        final requests = <http.Request>[];
        final client = PlacesClient(
          version: PlacesApiVersion.newApi,
          apiKey: 'KEY',
          httpClient: _client(requests, {'suggestions': []}),
          apiHeaders: {'X-Android-Package': 'com.example'},
        );

        await client.autocomplete(
          'new york',
          parameters: const GoogleAPIParameters(
            radius: 1000,
            region: 'us',
            types: ['restaurant'],
            components: [Component(Component.country, 'US')],
            origin: LatLng(1, 2),
          ),
          sessionToken: 'token',
          language: 'en',
          location: const LatLng(40.7, -74),
        );

        final request = requests.single;
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://places.googleapis.com/v1/places:autocomplete',
        );
        expect(
          request.url.queryParameters,
          isEmpty,
          reason: 'the key must not be in the URL',
        );
        expect(request.headers['X-Goog-Api-Key'], 'KEY');
        expect(request.headers['X-Goog-FieldMask'], isNotEmpty);
        expect(request.headers['X-Android-Package'], 'com.example');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['input'], 'new york', reason: 'spaces stay spaces');
        expect(body['sessionToken'], 'token');
        expect(body['languageCode'], 'en');
        expect(body['regionCode'], 'us');
        expect(body['includedPrimaryTypes'], ['restaurant']);
        expect(body['includedRegionCodes'], ['us']);
        expect(body['origin'], {'latitude': 1.0, 'longitude': 2.0});
        expect(body['locationBias'], {
          'circle': {
            'center': {'latitude': 40.7, 'longitude': -74.0},
            'radius': 1000.0,
          },
        });
        expect(body.containsKey('locationRestriction'), isFalse);
      },
    );

    test('strictbounds with a radius restricts instead of biasing', () async {
      final requests = <http.Request>[];
      final client = PlacesClient(
        version: PlacesApiVersion.newApi,
        httpClient: _client(requests, {}),
      );

      await client.autocomplete(
        'cafe',
        parameters: const GoogleAPIParameters(radius: 500, strictbounds: true),
        sessionToken: 't',
        location: const LatLng(0, 0),
      );

      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(body.containsKey('locationRestriction'), isTrue);
      expect(body.containsKey('locationBias'), isFalse);
    });

    test(
      'autocomplete parses predictions, startOffset defaults to 0',
      () async {
        final client = PlacesClient(
          version: PlacesApiVersion.newApi,
          httpClient: _client([], {
            'suggestions': [
              {
                'placePrediction': {
                  'placeId': 'abc',
                  'text': {
                    'text': 'Amoeba Music, Haight Street, San Francisco',
                    'matches': [
                      {'endOffset': 6},
                    ],
                  },
                  'structuredFormat': {
                    'mainText': {'text': 'Amoeba Music'},
                    'secondaryText': {'text': 'Haight Street, San Francisco'},
                  },
                },
              },
              {
                'queryPrediction': {
                  'text': {'text': 'amoeba near me'},
                },
              },
            ],
          }),
        );

        final items = await client.autocomplete(
          'Amoeba',
          parameters: const GoogleAPIParameters(),
          sessionToken: 't',
        );

        expect(items, hasLength(1), reason: 'query predictions are skipped');
        final item = items.single;
        expect(item.id, 'abc');
        expect(item.text, 'Amoeba Music, Haight Street, San Francisco');
        expect(item.offset, 0);
        expect(item.length, 6);
        expect(item.mainText, 'Amoeba Music');
        expect(item.secondaryText, 'Haight Street, San Francisco');
      },
    );

    test('an empty response means no results', () async {
      final client = PlacesClient(
        version: PlacesApiVersion.newApi,
        httpClient: _client([], {}),
      );

      final items = await client.autocomplete(
        'zzzz',
        parameters: const GoogleAPIParameters(),
        sessionToken: 't',
      );

      expect(items, isEmpty);
    });

    test(
      'an error response throws GoogleApiException with its status',
      () async {
        final client = PlacesClient(
          version: PlacesApiVersion.newApi,
          httpClient: _client([], {
            'error': {
              'code': 403,
              'message': 'Places API (New) has not been used in project',
              'status': 'PERMISSION_DENIED',
            },
          }, status: 403),
        );

        expect(
          () => client.autocomplete(
            'x',
            parameters: const GoogleAPIParameters(),
            sessionToken: 't',
          ),
          throwsA(
            isA<GoogleApiException>().having(
              (e) => e.status,
              'status',
              'PERMISSION_DENIED',
            ),
          ),
        );
      },
    );

    test(
      'details asks only for the fields it needs and parses location',
      () async {
        final requests = <http.Request>[];
        final client = PlacesClient(
          version: PlacesApiVersion.newApi,
          apiKey: 'KEY',
          httpClient: _client(requests, {
            'id': 'abc',
            'location': {'latitude': 37.77, 'longitude': -122.43},
          }),
        );

        final latLng = await client.details(
          'abc',
          parameters: const GoogleAPIParameters(
            region: 'us',
            fields: ['formattedAddress'],
          ),
          sessionToken: 'token',
          language: 'en',
        );

        expect(latLng, const LatLng(37.77, -122.43));

        final request = requests.single;
        expect(request.method, 'GET');
        expect(request.url.path, '/v1/places/abc');
        expect(request.url.queryParameters, {
          'languageCode': 'en',
          'regionCode': 'us',
          'sessionToken': 'token',
        });
        expect(
          request.headers['X-Goog-FieldMask'],
          'id,location,formattedAddress',
        );
      },
    );

    test('nearby parses places and builds the icon URL', () async {
      final requests = <http.Request>[];
      final client = PlacesClient(
        version: PlacesApiVersion.newApi,
        httpClient: _client(requests, {
          'places': [
            {
              'id': 'p1',
              'displayName': {'text': 'Cafe One', 'languageCode': 'en'},
              'location': {'latitude': 1.5, 'longitude': 2.5},
              'iconMaskBaseUri': 'https://maps.gstatic.com/cafe_pinlet',
              'iconBackgroundColor': '#FF9E67',
            },
          ],
        }),
      );

      final places = await client.nearby(
        const LatLng(1, 2),
        radius: 150,
        language: 'en',
      );

      expect(places, hasLength(1));
      expect(places.single.name, 'Cafe One');
      expect(places.single.latLng, const LatLng(1.5, 2.5));
      expect(places.single.icon, 'https://maps.gstatic.com/cafe_pinlet.png');
      expect(places.single.iconBackgroundColor, '#FF9E67');

      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(body['locationRestriction']['circle']['radius'], 150.0);
      expect(body['maxResultCount'], 20);
    });

    test('nearby with no places returns an empty list', () async {
      final client = PlacesClient(
        version: PlacesApiVersion.newApi,
        httpClient: _client([], {}),
      );

      expect(await client.nearby(const LatLng(0, 0), radius: 150), isEmpty);
    });
  });

  group('LegacyPlacesClient', () {
    test('autocomplete sends origin as lat,lng and keeps spaces', () async {
      final requests = <http.Request>[];
      final client = PlacesClient(
        version: PlacesApiVersion.legacy,
        apiKey: 'KEY',
        httpClient: _client(requests, {'status': 'ZERO_RESULTS'}),
      );

      final items = await client.autocomplete(
        'new york',
        parameters: const GoogleAPIParameters(
          origin: LatLng(1.5, 2.5),
          radius: 100,
          strictbounds: true,
        ),
        sessionToken: 't',
        location: const LatLng(3, 4),
      );

      expect(items, isEmpty);
      final query = requests.single.url.queryParameters;
      expect(requests.single.url.path, '/maps/api/place/autocomplete/json');
      expect(query['input'], 'new york');
      expect(query['origin'], '1.5,2.5');
      expect(query['location'], '3.0,4.0');
      expect(query['strictbounds'], 'true');
      expect(query['key'], 'KEY');
    });

    test('autocomplete parses legacy predictions', () async {
      final client = PlacesClient(
        version: PlacesApiVersion.legacy,
        httpClient: _client([], {
          'status': 'OK',
          'predictions': [
            {
              'place_id': 'abc',
              'description': 'Paris, France',
              'matched_substrings': [
                {'offset': 0, 'length': 5},
              ],
              'structured_formatting': {
                'main_text': 'Paris',
                'secondary_text': 'France',
              },
            },
          ],
        }),
      );

      final items = await client.autocomplete(
        'Paris',
        parameters: const GoogleAPIParameters(),
        sessionToken: 't',
      );

      expect(items.single.id, 'abc');
      expect(items.single.length, 5);
      expect(items.single.mainText, 'Paris');
    });

    test('REQUEST_DENIED throws GoogleApiException', () async {
      final client = PlacesClient(
        version: PlacesApiVersion.legacy,
        httpClient: _client([], {
          'status': 'REQUEST_DENIED',
          'error_message': 'You must enable Billing',
        }),
      );

      expect(
        () => client.nearby(const LatLng(0, 0), radius: 150),
        throwsA(
          isA<GoogleApiException>().having(
            (e) => e.status,
            'status',
            'REQUEST_DENIED',
          ),
        ),
      );
    });

    test('details asks for geometry only by default', () async {
      final requests = <http.Request>[];
      final client = PlacesClient(
        version: PlacesApiVersion.legacy,
        httpClient: _client(requests, {
          'status': 'OK',
          'result': {
            'geometry': {
              'location': {'lat': 10, 'lng': 20},
            },
          },
        }),
      );

      final latLng = await client.details(
        'abc',
        parameters: const GoogleAPIParameters(),
        sessionToken: 't',
      );

      expect(latLng, const LatLng(10, 20));
      expect(requests.single.url.queryParameters['fields'], 'geometry');
    });
  });

  group('JSON round trips', () {
    test('LocationResult keeps political components and nearby place', () {
      final result = LocationResult(
        name: 'Home',
        latLng: const LatLng(1, 2),
        nearbyPlace: const NearbyPlace(name: 'Cafe', latLng: LatLng(3, 4)),
        political: const [AddressComponent(longName: 'Kerala')],
      );

      final decoded = LocationResult.fromJson(
        jsonDecode(jsonEncode(result.toJson())) as Map<String, dynamic>,
      );

      expect(decoded.name, 'Home');
      expect(decoded.latLng, const LatLng(1, 2));
      expect(decoded.nearbyPlace?.latLng, const LatLng(3, 4));
      expect(decoded.political?.single.longName, 'Kerala');
    });
  });
}
