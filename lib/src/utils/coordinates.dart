import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Decimal coordinates as people type them: `29.3786, 47.9903` or
/// `29.3786 47.9903`. Both numbers need decimals, so a house number and a
/// postcode are never read as a point.
final _coordinatesPattern = RegExp(
  r'^\s*(-?\d{1,2}\.\d+)\s*[,\s]\s*(-?\d{1,3}\.\d+)\s*$',
);

/// The point typed in [input], or null when [input] is not coordinates or
/// they are out of range.
LatLng? parseCoordinates(String input) {
  final match = _coordinatesPattern.firstMatch(input);
  if (match == null) return null;

  final latitude = double.parse(match.group(1)!);
  final longitude = double.parse(match.group(2)!);
  if (latitude.abs() > 90 || longitude.abs() > 180) return null;

  return LatLng(latitude, longitude);
}
