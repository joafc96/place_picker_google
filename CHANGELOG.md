## [1.0.1] - 2026-12-19

### Fixed
* pub.dev listed only iOS as a supported platform. The picker now imports geolocator's platform
  interface instead of `package:geolocator`, whose main library exports a web only file, and loads
  `pointer_interceptor` only on the web. Nothing changes at runtime.
* Code formatted with `dart format`.

## [1.0.0] - 2026-12-19

### Breaking
* Places calls now use **Places API (New)** by default (#51). Google no longer lets new Cloud projects
  enable the legacy Places API. Enable "Places API (New)" for your key, or set
  `placesApiVersion: PlacesApiVersion.legacy` to keep the old endpoints.
* Requires Flutter 3.47 and Dart 3.13 (needed by google_maps_flutter 2.20, material_ui and cupertino_ui).
* Built on `material_ui` and `cupertino_ui` instead of `package:flutter/material.dart`. An app still on
  `flutter/material` no longer styles the picker through its `MaterialApp` theme: migrate the app with
  `dart fix --apply --code=migrate_design_widgets`, or wrap the picker in a `material_ui` `Theme`
  (see the README).
* `GoogleAPIParameters.language` and `region` are now nullable and default to null. The language follows the
  app's locale and no region is sent, instead of always `en` and `us`.
* `GoogleAPIParameters.fields` takes Places API (New) field names when using the new API.
* Removed fields deprecated since 0.0.15 and 0.0.17: `selectedLocationNameStyle`,
  `selectedFormattedAddressStyle`, `selectedActionButtonChild`, `autocompletePlacesSearchRadius`
  and `LocalizationConfig.selectActionLocation`. Also removed the unused `LocalizationConfig.languageCode`.
* New default look, native per platform: like Apple Maps on iOS and macOS, like Google Maps on Android and
  everywhere else. Set `style: PickerStyle.material` or `PickerStyle.cupertino` to force one.
* The selected place and nearby places now sit in a sheet over the bottom of the map, and the map is padded
  by it, so the pin stays centred in the visible part. A `selectedPlaceWidgetBuilder` widget is now drawn
  over the map too, so give it its own background.
* `selectedPlaceConfig` defaults to `const SelectedPlaceConfig()`, whose unset styles follow the platform
  look. Pass `SelectedPlaceConfig.init()` for the old grey text.
* Dragging the map no longer snaps the camera back to the pin's spot when it stops.
* `SearchInputDecorationConfig.filled` is now nullable. It defaults to filled only when a fill colour is
  set there or in the app's `InputDecorationTheme`, since the platform look draws the bar around it.
* Removed the unused `PlacesAutocompleteStatus`, `PlacesDetailsStatus`, `NearbySearchStatus` and
  `AddressComponentTypes` enums.

### Added
* `style` on `PlacePicker` (`PickerStyle.adaptive`, `cupertino`, `material`).
* Motion: the camera glides to picked places, the pin lifts while the map is dragged and drops back with
  a small bounce and a haptic tap, the address shows a pulsing placeholder while it loads and fades in,
  and suggestions fade and slide in. All of it follows the system Reduce Motion setting.
* Confirm is disabled while the address is loading, so a half resolved place can't be picked.
* On iOS, a "Cancel" button beside the focused search field, as in Apple Maps.
* "Locate me" shows a spinner while it waits for the position.
* Loading placeholders everywhere: a pulsing surface while the picker opens, placeholder rows while
  search results and nearby places load, and the address placeholder in the sheet.
* Failures are shown to the user, not only sent to `onError`:
  * Address lookup failed: the sheet says so, offers "Try again" and keeps Confirm disabled.
  * No address for the spot: the sheet asks to move the pin.
  * Search failed: says so under the search field, instead of "No results found", with "Try again".
  * A picked suggestion couldn't be opened: says so, with "Try again".
  * Location access off: a line in the sheet with a button to the app's settings.
  * Position unknown: a line in the sheet with "Try again".
* New `LocalizationConfig` texts for these: `addressError`, `noAddressFound`, `searchError`,
  `placeError`, `retry`, `locationDenied`, `locationUnknown`, `openSettings`.
* `placesApiVersion` and `placesBaseUrl` on `PlacePicker`.
* `onError` on `PlacePicker`: failed lookups reach the app, with Google's status in a `GoogleApiException`,
  instead of only showing as "No results found".
* `AutoCompleteItem` has a constructor with named fields.
* `mapId` on `PlacePicker`, matching google_maps_flutter. `cloudMapId` still works but is deprecated.
* Search by coordinates: typing `29.3786, 47.9903` offers to move the map there (#22).
  Turn off with `enableCoordinateSearch: false`.
* `SearchInputDecorationConfig.elevation`, `shadowColor` and `borderRadius` for a shadow around the search
  field (#25). Its border and fill color now fall back to the app's `InputDecorationTheme`.
* Selected place and nearby places panels hide while the keyboard is open (#38).
  Turn off with `hideBottomPanelsWhenKeyboardOpen: false`.
* On the web, the search field, suggestions, buttons and panels no longer pass clicks through to the
  map (#52), using `pointer_interceptor`.
* Dialog texts for disabled location services are now in `LocalizationConfig`.
* Nearby places show the new API's icons on their background color.

### Deprecated
* `autoCompleteOverlayElevation`: the suggestions panel takes its shadow from the platform look.

### Fixed
* Crash `GoogleMapController used after GoogleMap widget disposed` when the picker closes during a camera
  move (#53). Timers, overlays and HTTP clients are now cleaned up on dispose.
* Search text with spaces was sent to Google with literal `+` signs.
* `GoogleAPIParameters.origin` was sent as `LatLng(...)` instead of `lat,lng`.
* `GoogleAPIParameters.strictbounds` was never sent.
* Autocomplete answers arriving out of order could overwrite newer results.
* Autocomplete session tokens are renewed after each place is picked, as Google's billing expects.
  Legacy place details now ask only for `geometry`, so Google no longer bills every field.
* `polylines`, `buildingsEnabled` and `webGestureHandling` were accepted but never passed to the map.
* A focus node or text controller passed in from outside is no longer disposed by the picker.
* The clear icon in the search field now updates when the text is cleared from code.
* `LocationResult.fromJson` failed on `political`. `NearbyPlace` JSON now stores `latLng` as a map.
* Suggestion highlighting no longer throws on out of range offsets.
* Nearby place items with no icon no longer crash.
* The loading spinner after a failed "locate me" no longer stays on screen.
* With `useFreeGeocoding`, the selected place now takes the name of the suggestion or nearby place the user
  picked, as it already did with Google geocoding.
* Google's own locate button no longer shows behind the picker's locate button.
* After a failed address lookup, the previous place stayed selected and Confirm picked it.
* When no position can be read, the map opens zoomed out on the default location instead of at full zoom.

### Changed
* Internals split by job: `PlacesClient` (Places API (New) or legacy), `ReverseGeocoder` (Google or device)
  and `DeviceLocation` (geolocator), so the widget only decides what to show.
* google_maps_flutter ^2.20.1, geolocator ^14.2.0, geocoding ^5.1.0, http ^1.7.0, flutter_lints ^6.0.0.
* Updated http from 1.4.0 to 1.5.0, made Google entities const and moved config models to a configs
  folder (unreleased 0.0.21 changes).

## [0.0.20] - 04 Aug 2025
* Added political attribute. @samfzb
* Updated _reverseGeocodeLatLng method.
* Added geocoding package to use the free Geocoding services provided by the iOS and Android platforms. @giorgio79
* A new boolean flag `useFreeGeocoding` in the PlacePicker widget, so user could use free geocoding if required. @giorgio79
* Updated Readme

## [0.0.19] - 23 Jul 2025
* Updated geolocator version from 14.0.0 to 14.0.2
* Updated google_maps_flutter version from 2.12.2 to 2.12.3
* Updated INVALID_REQUEST error from Places API due to incorrect location format @Domenic-MZS
* searchbar does not respond to picking action @VOIDCRUSHER

## [0.0.18] - 23 May 2025
* Updated `geolocator` version from 13.0.4 to 14.0.0

## [0.0.17] - 23 May 2025

* Updated `google_maps_flutter` version from 2.11.0 to 2.12.2
* Updated `geolocator` version from 13.0.3 to 13.0.4
* Updated `http` version from 1.3.0 to 1.4.0
* Added `nearbyPlace` to `LocationResult` @stact
* Updated `name` in `LocationResult` when a nearbyPlace is selected @stact
* Added builder method for back button widget `BackWidgetBuilder`
* Added `cloudMapId` and other fields
* Separated common API services to `GoogleMapsCommonService`
* Added `GoogleAPIParameters` that can be added as optional params for different Maps APIs @Mithunms1234

## [0.0.16] - 23 Apr 2025

* Handled ZERO_RESULTS gracefully for autoCompleteSearch. @giorgio79
* Added `zoomControlsEnabled` and some other Google Maps property. @KD-Dhiren

## [0.0.15] - 25 Mar 2025

* Updated third party packages versions to the latest ones.
* Updated dart and flutter sdk versions.
* Added hero tag for floating action button.
* Added new administrative and sub locality levels.
* Added selected place config and updated selected place widget UI handling.

## [0.0.14] - 18 Dec 2024

* Added Logs/Future.Error for Errors from cloud console like Billing Not enabled or others. [#14](https://github.com/joafc96/place_picker_google/issues/14).
* Updated `SearchInputConfig` with `FocusNode`, `autofocus` etc

## [0.0.13] - 28 Nov 2024

* Added dart serialization `fromJson` and `toJson` to `LocationResult` & `AddressComponent` [#11](https://github.com/joafc96/place_picker_google/issues/11).

## [0.0.12] - 22 Nov 2024

* Added `MapType` to support different types of map.
* Updated minimum supported SDK version to Flutter 3.22.0 & Dart 3.4.0.
* Updated `google_maps_flutter` to 2.10.0.
* Updated `geolocator` to 13.0.2.

## [0.0.11] - 09 Oct 2024

* Bumped up the versions of third party packages used (`http`, `google_maps_flutter`, & `geolocator`).
* Updated the flutter and dart sdk versions.
* Removed `timeLimit: const Duration(seconds: 30)` from `getCurrentPosition` method of `geolocator` package.

## [0.0.10] - 26 Sep 2024

* Updated background color of auto place suggestions to `Theme.of(context).canvasColor`.

## [0.0.9] - 11 Sep 2024

* Exposed `mapsBaseUrl` in the package so web users can use a proxy server to adding necessary headers.
* Exposed `mapsHttpClient` in the package so users can provide their own http client.
* Exposed `mapsApiHeaders` in the package so users can provide their own http headers.
* Abstracted networking code out from the main package.
* Fixed infinite loop caused due to `animateCamera` and `onCameraMove` callback.
* Added new prop `autocompletePlacesSearchRadius` to narrow down the autocomplete search results to current location by providing radius in meters if needed.

## [0.0.8] - 08 Sep 2024

* Created dart classes for geocoding api results to make the code null safe and concise.
* Updated the logic to fetch and convert the json to dart classes. 
* Added `route` and `streetNumber` as fields in `LocalizationResult`.

## [0.0.7] - 01 Sep 2024

* Downgraded third party versions due to conflicts.
* Added camera animation zoom level as an internal state for real time zoom updates.
* Added `usePinPointingSearch` for toggling between tap selection and pin point (dragging) selection.
* Removed all platform specific code from `io`. 
* Added `SearchingState` to `SelectedPlaceWidgetBuilder` so user can update the builder according to `searching` and `idle` state.
* Removed `Uuid` third party package used for `sessionToken` generation.

## [0.0.6] - 17 Aug 2024

* Added `Web` support.
* Removed platform specific code.
* Breaking change: Updated `showNearbyPlaces` to `enableNearbyPlaces`.

## [0.0.5] - 17 Aug 2024

* Added `SearchInputConfig` & `SearchInputDecorationConfig` to help update the UI of `Search Input` if required.
* Added `My Location Button`, so users can easily navigate to their current location. 
* Added `MyLocationFABConfig` to help update the UI of `myLocationButton`.

## [0.0.4] - 16 Aug 2024

* Updated `LocationResult` object with correct `AddressComponents`.

## [0.0.3] - 15 Aug 2024

* Updated Dart version constraints.

## [0.0.2] - 15 Aug 2024

* Updated README.

## [0.0.1] - 15 Aug 2024

* Initial release with logic, widget and example.
