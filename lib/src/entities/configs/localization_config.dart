/// Texts shown by the picker. Pass your own values to translate them.
class LocalizationConfig {
  final String? nearBy;
  final String findingPlace;
  final String noResultsFound;
  final String unnamedLocation;

  /// Title of the dialog shown when location services are turned off.
  final String locationDisabledTitle;

  /// Message of that dialog on iOS, where the app can't open the settings.
  final String locationDisabledMessageIOS;

  /// Message of that dialog on Android and other platforms.
  final String locationDisabledMessage;

  /// Cancel button of that dialog.
  final String cancel;

  /// Confirm button of that dialog.
  final String ok;

  /// Shown in the sheet when the address lookup failed.
  final String addressError;

  /// Shown in the sheet when Google has no address for the spot.
  final String noAddressFound;

  /// Shown under the search field when the search failed.
  final String searchError;

  /// Shown under the search field when a picked suggestion couldn't be opened.
  final String placeError;

  /// Button that repeats a failed lookup.
  final String retry;

  /// Shown in the sheet when the app may not read the location.
  final String locationDenied;

  /// Shown in the sheet when the position couldn't be read.
  final String locationUnknown;

  /// Button that opens the app's settings, to allow location.
  final String openSettings;

  static const _addressError = "Couldn't load this address.";
  static const _noAddressFound = 'No address found here. Move the pin a little.';
  static const _searchError = "Search isn't working right now.";
  static const _placeError = "Couldn't open this place.";
  static const _retry = 'Try again';
  static const _locationDenied = 'Location access is off for this app.';
  static const _locationUnknown = "Couldn't find your location.";
  static const _openSettings = 'Settings';

  const LocalizationConfig({
    this.nearBy,
    required this.findingPlace,
    required this.noResultsFound,
    required this.unnamedLocation,
    this.locationDisabledTitle = 'Location is disabled',
    this.locationDisabledMessageIOS =
        'To use location, go to your Settings App > Privacy > Location Services.',
    this.locationDisabledMessage =
        'The app needs to access your location. Please enable location service.',
    this.cancel = 'Cancel',
    this.ok = 'OK',
    this.addressError = _addressError,
    this.noAddressFound = _noAddressFound,
    this.searchError = _searchError,
    this.placeError = _placeError,
    this.retry = _retry,
    this.locationDenied = _locationDenied,
    this.locationUnknown = _locationUnknown,
    this.openSettings = _openSettings,
  });

  const LocalizationConfig.init({
    this.nearBy = 'Nearby Places',
    this.findingPlace = 'Finding place...',
    this.noResultsFound = 'No results found',
    this.unnamedLocation = 'Unnamed location',
    this.locationDisabledTitle = 'Location is disabled',
    this.locationDisabledMessageIOS =
        'To use location, go to your Settings App > Privacy > Location Services.',
    this.locationDisabledMessage =
        'The app needs to access your location. Please enable location service.',
    this.cancel = 'Cancel',
    this.ok = 'OK',
    this.addressError = _addressError,
    this.noAddressFound = _noAddressFound,
    this.searchError = _searchError,
    this.placeError = _placeError,
    this.retry = _retry,
    this.locationDenied = _locationDenied,
    this.locationUnknown = _locationUnknown,
    this.openSettings = _openSettings,
  });
}
