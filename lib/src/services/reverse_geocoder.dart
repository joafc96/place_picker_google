import 'dart:convert';

import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:place_picker_google/src/entities/address_component.dart';
import 'package:place_picker_google/src/entities/google/index.dart';
import 'package:place_picker_google/src/entities/location_result.dart';
import 'package:place_picker_google/src/services/google_api_exception.dart';
import 'package:place_picker_google/src/services/google_geocoding_service.dart';

/// Turns a point on the map into addresses, most precise first.
///
/// One implementation per source: Google's Geocoding API
/// ([GoogleReverseGeocoder]) or the phone's own geocoder
/// ([DeviceReverseGeocoder]). The picker picks one and never asks which.
abstract interface class ReverseGeocoder {
  /// Addresses at [latLng]. An empty list means Google or the device found
  /// none. Throws when the lookup itself fails.
  Future<List<LocationResult>> addressesAt(LatLng latLng);

  /// Releases what the geocoder holds, e.g. its HTTP client.
  void dispose();
}

/// [ReverseGeocoder] backed by Google's Geocoding API.
class GoogleReverseGeocoder implements ReverseGeocoder {
  GoogleReverseGeocoder(
    this._service, {
    required this._language,
    this._region,
  });

  final GoogleGeocodingService _service;

  /// Read at each lookup, because it follows the app's locale.
  final String? Function() _language;
  final String? _region;

  @override
  Future<List<LocationResult>> addressesAt(LatLng latLng) async {
    final response = await _service.reverseGeocode(
      latLng,
      language: _language(),
      region: _region,
    );

    if (response.statusCode != 200) {
      throw GoogleApiException('${response.statusCode}', response.body);
    }

    final json = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    final status = json['status'] as String?;
    if (status == 'ZERO_RESULTS') return const [];
    if (status != 'OK') {
      throw GoogleApiException(
        status ?? 'UNKNOWN_ERROR',
        json['error_message'] as String?,
      );
    }

    return [
      for (final result in GeocodingResponse.fromJson(json).results ?? [])
        if (result.addressComponents?.isNotEmpty ?? false)
          locationResultFromGoogle(result, latLng),
    ];
  }

  @override
  void dispose() => _service.dispose();
}

/// Address types read into [LocationResult], in the order they are tried.
///
/// A component listed under several types (e.g. `locality` and `political`)
/// fills the first of them found here.
const _addressTypes = [
  'street_number',
  'route',
  'country',
  'locality',
  'sublocality_level_1',
  'sublocality_level_2',
  'sublocality_level_3',
  'sublocality_level_4',
  'sublocality_level_5',
  'administrative_area_level_1',
  'administrative_area_level_2',
  'administrative_area_level_3',
  'administrative_area_level_4',
  'administrative_area_level_5',
  'administrative_area_level_6',
  'administrative_area_level_7',
  'postal_code',
  'plus_code',
];

/// Maps one Geocoding API result to a [LocationResult] at [latLng].
///
/// [LocationResult.name] is the first part of the formatted address. The
/// picker replaces it with the name of what the user picked, if anything.
LocationResult locationResultFromGoogle(
  GeocodingResultGG result,
  LatLng latLng,
) {
  final byType = <String, AddressComponent>{};
  final political = <AddressComponent>[];

  for (final raw in result.addressComponents ?? const <AddressComponentGG>[]) {
    final types = raw.types ?? const <String>[];
    final component = AddressComponent(
      longName: raw.longName,
      shortName: raw.shortName,
    );

    final type = _addressTypes.where(types.contains).firstOrNull;
    if (type != null) byType[type] = component;
    if (types.contains('political')) political.add(component);
  }

  AddressComponent of(String type) => byType[type] ?? const AddressComponent();

  return LocationResult(
    name: result.formattedAddress?.split(',').first,
    latLng: latLng,
    formattedAddress: result.formattedAddress,
    placeId: result.placeId,
    streetNumber: of('street_number'),
    route: of('route'),
    country: of('country'),
    // Some countries have no locality; the state is the closest answer.
    locality: byType['locality'] ?? of('administrative_area_level_1'),
    administrativeAreaLevel1: of('administrative_area_level_1'),
    administrativeAreaLevel2: of('administrative_area_level_2'),
    administrativeAreaLevel3: of('administrative_area_level_3'),
    administrativeAreaLevel4: of('administrative_area_level_4'),
    administrativeAreaLevel5: of('administrative_area_level_5'),
    administrativeAreaLevel6: of('administrative_area_level_6'),
    administrativeAreaLevel7: of('administrative_area_level_7'),
    subLocalityLevel1: of('sublocality_level_1'),
    subLocalityLevel2: of('sublocality_level_2'),
    subLocalityLevel3: of('sublocality_level_3'),
    subLocalityLevel4: of('sublocality_level_4'),
    subLocalityLevel5: of('sublocality_level_5'),
    postalCode: of('postal_code'),
    plusCode: of('plus_code'),
    political: political.isEmpty ? null : political,
  );
}

/// [ReverseGeocoder] backed by the phone's own geocoder, through the
/// geocoding package. Free, but less detailed than Google's, and not
/// available on the web.
class DeviceReverseGeocoder implements ReverseGeocoder {
  DeviceReverseGeocoder([geocoding.Geocoding? geocoder])
      : _geocoder = geocoder ?? geocoding.Geocoding();

  final geocoding.Geocoding _geocoder;

  @override
  Future<List<LocationResult>> addressesAt(LatLng latLng) async {
    final placemarks = await _geocoder.placemarkFromCoordinates(
      latLng.latitude,
      latLng.longitude,
    );
    return [
      for (final placemark in placemarks)
        locationResultFromPlacemark(placemark, latLng),
    ];
  }

  @override
  void dispose() {}
}

/// Maps one device placemark to a [LocationResult] at [latLng].
LocationResult locationResultFromPlacemark(
  geocoding.Placemark placemark,
  LatLng latLng,
) {
  AddressComponent same(String? name) =>
      AddressComponent(longName: name, shortName: name);

  return LocationResult(
    latLng: latLng,
    name: placemark.name,
    formattedAddress: [
      placemark.street,
      placemark.locality,
      placemark.postalCode,
      placemark.country,
    ].where((part) => (part ?? '').trim().isNotEmpty).join(', '),
    streetNumber: same(placemark.subThoroughfare),
    route: same(placemark.thoroughfare),
    locality: same(placemark.locality),
    administrativeAreaLevel1: same(placemark.administrativeArea),
    administrativeAreaLevel2: same(placemark.subAdministrativeArea),
    subLocalityLevel1: same(placemark.subLocality),
    country: AddressComponent(
      longName: placemark.country,
      shortName: placemark.isoCountryCode,
    ),
    postalCode: same(placemark.postalCode),
  );
}
