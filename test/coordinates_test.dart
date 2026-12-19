import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:place_picker_google/src/utils/coordinates.dart';

void main() {
  test('reads coordinates separated by a comma or a space', () {
    expect(
      parseCoordinates('29.3786, 47.9903'),
      const LatLng(29.3786, 47.9903),
    );
    expect(parseCoordinates(' -33.86 151.21 '), const LatLng(-33.86, 151.21));
  });

  test('ignores text that is not coordinates', () {
    expect(parseCoordinates('Welfengarten 1'), isNull);
    expect(parseCoordinates('221 30167'), isNull, reason: 'needs decimals');
    expect(parseCoordinates('12.5'), isNull);
  });

  test('ignores coordinates out of range', () {
    expect(parseCoordinates('95.0, 10.0'), isNull);
    expect(parseCoordinates('10.0, 190.0'), isNull);
  });
}
