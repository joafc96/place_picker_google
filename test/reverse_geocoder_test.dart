import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:place_picker_google/src/services/index.dart';

GoogleReverseGeocoder _geocoder(
  Object body, {
  int status = 200,
  List<http.Request>? requests,
}) {
  return GoogleReverseGeocoder(
    GoogleGeocodingService(
      apiKey: 'KEY',
      httpClient: MockClient((request) async {
        requests?.add(request);
        return http.Response(jsonEncode(body), status);
      }),
    ),
    language: () => 'de',
    region: 'de',
  );
}

Map<String, dynamic> _component(String name, List<String> types) => {
  'long_name': name,
  'short_name': name,
  'types': types,
};

void main() {
  test('reads each address level once, by type', () async {
    final geocoder = _geocoder({
      'status': 'OK',
      'results': [
        {
          'formatted_address': 'Welfengarten 1, 30167 Hannover, Germany',
          'place_id': 'abc',
          'address_components': [
            _component('1', ['street_number']),
            _component('Welfengarten', ['route']),
            _component('Nordstadt', [
              'sublocality_level_1',
              'sublocality',
              'political',
            ]),
            _component('Hannover', ['locality', 'political']),
            _component('Niedersachsen', [
              'administrative_area_level_1',
              'political',
            ]),
            _component('Germany', ['country', 'political']),
            _component('30167', ['postal_code']),
          ],
        },
      ],
    });

    final result = (await geocoder.addressesAt(const LatLng(52.38, 9.72)))
        .single;

    expect(result.name, 'Welfengarten 1');
    expect(result.placeId, 'abc');
    expect(result.latLng, const LatLng(52.38, 9.72));
    expect(result.streetNumber?.longName, '1');
    expect(result.route?.longName, 'Welfengarten');
    expect(result.subLocalityLevel1?.longName, 'Nordstadt');
    expect(result.locality?.longName, 'Hannover');
    expect(result.administrativeAreaLevel1?.longName, 'Niedersachsen');
    expect(result.country?.longName, 'Germany');
    expect(result.postalCode?.longName, '30167');
    expect(result.administrativeAreaLevel2?.longName, isNull);
    expect(result.political?.map((c) => c.longName), [
      'Nordstadt',
      'Hannover',
      'Niedersachsen',
      'Germany',
    ]);
  });

  test('locality falls back to the state when there is none', () async {
    final geocoder = _geocoder({
      'status': 'OK',
      'results': [
        {
          'formatted_address': 'Kuwait City, Kuwait',
          'address_components': [
            _component('Al Asimah', [
              'administrative_area_level_1',
              'political',
            ]),
          ],
        },
      ],
    });

    final result = (await geocoder.addressesAt(const LatLng(29.37, 47.99)))
        .single;

    expect(result.locality?.longName, 'Al Asimah');
  });

  test('sends latlng, language and region', () async {
    final requests = <http.Request>[];
    final geocoder = _geocoder({'status': 'ZERO_RESULTS'}, requests: requests);

    final results = await geocoder.addressesAt(const LatLng(1.5, 2.5));

    expect(results, isEmpty);
    expect(requests.single.url.path, '/maps/api/geocode/json');
    expect(requests.single.url.queryParameters, {
      'key': 'KEY',
      'language': 'de',
      'latlng': '1.5,2.5',
      'region': 'de',
    });
  });

  test('REQUEST_DENIED throws GoogleApiException', () async {
    final geocoder = _geocoder({
      'status': 'REQUEST_DENIED',
      'error_message': 'The provided API key is invalid.',
    });

    expect(
      () => geocoder.addressesAt(const LatLng(0, 0)),
      throwsA(
        isA<GoogleApiException>().having(
          (e) => e.status,
          'status',
          'REQUEST_DENIED',
        ),
      ),
    );
  });
}
