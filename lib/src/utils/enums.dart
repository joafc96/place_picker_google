enum PinState {
  preparing,
  idle,
  dragging,
}

enum SearchingState {
  idle,
  searching,
}

/// Which Google Places web service the picker calls for autocomplete,
/// place details and nearby places.
enum PlacesApiVersion {
  /// Places API (New) at `https://places.googleapis.com/v1/`.
  ///
  /// Enable "Places API (New)" for your API key.
  newApi,

  /// Places API (Legacy) at `https://maps.googleapis.com/maps/api/place/`.
  ///
  /// Google no longer lets new Cloud projects enable it. Use it only if your
  /// project already has it enabled and you are not ready to switch yet.
  legacy,
}

/// Which platform look the picker draws.
enum PickerStyle {
  /// Follows the platform: [cupertino] on iOS and macOS, [material]
  /// everywhere else. Reads `Theme.of(context).platform`, so a theme's
  /// platform override applies.
  adaptive,

  /// Feels like Apple Maps: blurred materials, a sheet with a grabber.
  cupertino,

  /// Feels like Google Maps: Material 3, pill search bar, rounded sheet.
  material,
}
