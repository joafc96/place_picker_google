import 'dart:async';

// The platform interface, not package:geolocator, whose main library exports
// a web only file. pub.dev reads that import as "no Android support". The
// geolocator plugins are still registered, as package:geolocator stays a
// dependency.
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// What [DeviceLocation.locate] found.
sealed class LocationLookup {
  const LocationLookup();
}

/// The device's position.
final class Located extends LocationLookup {
  const Located(this.latLng);

  final LatLng latLng;
}

/// Location services are turned off on the device.
final class ServicesOff extends LocationLookup {
  const ServicesOff();
}

/// The user did not allow the app to read the location.
final class LocationDenied extends LocationLookup {
  const LocationDenied();
}

/// The device could not tell where it is, even from its last known position.
final class LocationUnknown extends LocationLookup {
  const LocationUnknown();
}

/// The device's location, through the geolocator package.
///
/// The one place the picker talks to geolocator, so the widget decides what
/// to show and this class decides how to ask.
class DeviceLocation {
  const DeviceLocation({this.timeLimit = const Duration(seconds: 10)});

  /// How long to wait for a fresh position before using the last known one.
  final Duration timeLimit;

  GeolocatorPlatform get _geolocator => GeolocatorPlatform.instance;

  /// Asks for permission if it has not been answered yet, then reads the
  /// position.
  Future<LocationLookup> locate() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      return const ServicesOff();
    }
    if (!await _hasPermission()) return const LocationDenied();

    final position = await _currentOrLastKnown();
    return position == null
        ? const LocationUnknown()
        : Located(LatLng(position.latitude, position.longitude));
  }

  /// Opens the system's location settings. True when they opened.
  Future<bool> openSettings() => _geolocator.openLocationSettings();

  /// Opens this app's page in the system settings, where location access
  /// can be allowed. True when it opened.
  Future<bool> openAppSettings() => _geolocator.openAppSettings();

  Future<bool> _hasPermission() async {
    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<Position?> _currentOrLastKnown() async {
    try {
      return await _geolocator.getCurrentPosition(
        locationSettings: LocationSettings(timeLimit: timeLimit),
      );
    } on TimeoutException {
      // No fix in time. The last known position is better than none.
    } on Exception {
      // Services turned off or permission taken away while asking.
      return null;
    }

    try {
      return await _geolocator.getLastKnownPosition();
    } on Exception {
      // Not supported on the web.
      return null;
    }
  }
}
