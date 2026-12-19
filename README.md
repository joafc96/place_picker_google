[![Pub Version](https://img.shields.io/pub/v/place_picker_google?color=8A2BE2)](https://pub.dev/packages/place_picker_google)
[![Pub Likes](https://img.shields.io/pub/likes/place_picker_google?color=8A2BE2)](https://pub.dev/packages/place_picker_google/score)

# Place Picker Google

A comprehensive, cross-platform google maps place picker library for Flutter.

The package provides common operations for Place picking, 
Places autocomplete, My Location, and Nearby places from google maps given you have enabled 
`Places API (New)`, `Maps SDK for Android`, `Maps SDK for iOS` and `Geocoding API` for your API key.

Requires Flutter 3.47 or newer. The picker is built on `material_ui` and `cupertino_ui`, Flutter's
Material and Cupertino packages that replace `package:flutter/material.dart` and
`package:flutter/cupertino.dart`.

### Apps still on `package:flutter/material.dart`

The two Material libraries keep separate themes, so the picker does not see the theme of a
`MaterialApp` from `package:flutter/material.dart` and draws with default colors. Either migrate your
app:

```shell
dart fix --apply --code=migrate_design_widgets
```

or add `material_ui` to your app and give the picker its theme:

```dart
import 'package:material_ui/material_ui.dart' as material_ui;

material_ui.Theme(
  data: material_ui.ThemeData(colorSchemeSeed: Colors.deepPurple),
  child: PlacePicker(apiKey: 'YOUR_KEY'),
)
```

## Upgrading to 1.0.0

1.0.0 moves from the legacy Places API to **Places API (New)**. Google no longer lets new Cloud
projects enable the legacy Places API, so new keys only work with the new one.

* Enable `Places API (New)` for your key in the Google Cloud Console.
* If your project still has the legacy Places API and you are not ready to switch, set
  `placesApiVersion: PlacesApiVersion.legacy`.
* `GoogleAPIParameters.language` now follows the app's locale and `region` is not sent unless you set it.
* If you pass `GoogleAPIParameters.fields`, use the new field names (`formattedAddress`, `addressComponents`, ...).
* The picker is built on `material_ui`. If your app still uses `package:flutter/material.dart`, see
  [Apps still on `package:flutter/material.dart`](#apps-still-on-packagefluttermaterialdart).
* Fields deprecated in 0.0.15 and 0.0.17 are removed. See the [CHANGELOG](CHANGELOG.md).
* The default look is new and native per platform. See [Look and motion](#look-and-motion).

## Look and motion

The picker looks native on each platform: like Apple Maps on iOS and macOS (blurred bars and sheet,
no ripples, a "Cancel" button while searching) and like Google Maps on Android and everywhere else
(pill search bar, rounded sheet, ripples). Colours and text come from your app's theme.

```dart
PlacePicker(
  style: PickerStyle.adaptive, // default. Or PickerStyle.cupertino / PickerStyle.material
  ...
)
```

The camera glides to picked places, the pin lifts while the map is dragged and drops back with a
haptic tap, and the address fades in after a loading placeholder. With Reduce Motion on in the
system settings, all of these change without animating.

## Screenshots

### iOS & Android

| <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/iOS_place_picker_google_basic.png" alt="iOS basic" width="210"> | <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/Android_place_picker_google_basic.png" alt="Android basic" width="210"> | 
|:---:|:---:|

### Places Autocomplete & Nearby Places

| <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/iOS_place_picker_google_autocomplete.png" width="210"> | <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/iOS_place_picker_google_nearby_places.png" width="210"> | 
|:---:|:---:|

### My Location & Preview
| <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/iOS_place_picker_google_my_location.png" width="210"> | <img src="https://github.com/joafc96/place_picker_google/raw/main/assets/place_picker_google.gif" width="210"> |
|:---:|:---:|

## Getting Started

* Get an API key at <https://cloud.google.com/maps-platform/>.

* Enable Google Map SDK for each platform.
    * Go to [Google Developers Console](https://console.cloud.google.com/).
    * Choose the project that you want to enable Google Maps on.
    * Select the navigation menu and then select "Google Maps".
    * Select "APIs" under the Google Maps menu.
    * To enable Google Maps for Android, select "Maps SDK for Android" in the "Additional APIs" section, then select "ENABLE".
    * To enable Google Maps for iOS, select "Maps SDK for iOS" in the "Additional APIs" section, then select "ENABLE".
    * Make sure the APIs you enabled are under the "Enabled APIs" section.

* You can also find detailed steps to get started with Google Maps Platform [here](https://developers.google.com/maps/gmp-get-started).

### Android

Specify your API key in the application manifest `android/app/src/main/AndroidManifest.xml`:

1. Set the `minSdkVersion` in `android/app/build.gradle`:

```groovy
android {
    defaultConfig {
        minSdkVersion 24
    }
}
```

This means that app will only be available for users that run `Android SDK - 24` or higher,
which `google_maps_flutter` requires.

2. Specify your API key in the application manifest `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...
    <application ...
        <!-- TODO: Add your Google Maps API key here -->
        <meta-data android:name="com.google.android.geo.API_KEY"
               android:value="YOUR ANDROID KEY HERE"/>
        <activity ..../>
    </application>
</manifest>
```

### Note

The following permissions are not required to use Google Maps Android API v2, but are recommended.

`android.permission.ACCESS_COARSE_LOCATION` Allows the API to use WiFi or mobile cell data (or both) to determine the
device's location. The API returns the location with an accuracy approximately equivalent to a city block.

`android.permission.ACCESS_FINE_LOCATION` Allows the API to determine as precise a location as possible from the
available location providers, including the Global Positioning System (GPS) as well as WiFi and mobile cell data.

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

### iOS

Specify your API key in the application delegate `ios/Runner/AppDelegate.m`:

```objectivec
#include "AppDelegate.h"
#include "GeneratedPluginRegistrant.h"
#import "GoogleMaps/GoogleMaps.h"
@implementation AppDelegate
- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
  // TODO: Add your Google Maps API key
  [GMSServices provideAPIKey:@"YOUR KEY HERE"];
  [GeneratedPluginRegistrant registerWithRegistry:self];
  return [super application:application didFinishLaunchingWithOptions:launchOptions];
}
@end
```

Or in your swift code, specify your API key in the application delegate `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // TODO: Add your Google Maps API key
    GMSServices.provideAPIKey("YOUR KEY HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

The default iOS implementation of `google_maps_flutter` is a legacy one without Swift Package Manager
support. See the [google_maps_flutter README](https://pub.dev/packages/google_maps_flutter) for the
`google_maps_flutter_ios_sdk10` (iOS 16+) and `google_maps_flutter_ios_sdk9` (iOS 15+) packages.

### Note

On iOS you'll need to add the following entries to your Info.plist file (located under ios/Runner) in order to access the device's location.

Simply open your Info.plist file and add the following:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to location when open.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs access to location when in the background.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs access to location when open and in the background.</string>
```

### Web

You'll need to modify the `web/index.html` file of your Flutter Web application to include the Google Maps JS SDK.

Get an API Key for Google Maps JavaScript API. 
Get started [here](https://developers.google.com/maps/documentation/javascript/get-api-key).

Modify the `<head>` tag of your `web/index.html` to load the Google Maps JavaScript API, like so:

```html

<head>
    <!-- // Other stuff -->
  <!-- TODO: Add your Google Maps API key -->
    <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY"></script>
</head>
```

Check the [`google_maps_flutter_web` README](https://pub.dev/packages/google_maps_flutter_web)
for the latest information on how to prepare your App to use Google Maps on the
web.

### Note

- Browser-based apps can't use `dart:io` library for the `Platform` API.
  Only servers, command-line scripts, and Flutter mobile apps can import and use `dart:io`.

  A native solution to switch between the platforms would be to use the `flutter/foundation` library.

```dart
import 'package:flutter/foundation.dart';

if (kIsWeb) {
/// Web specific code
}
else if (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android) {
/// Android/iOS specific code
}
```

- Load the Maps JavaScript API script synchronously (no `async` or `loading=async`), as
  `google_maps_flutter_web` needs it ready before the app starts.

- Places API (New) answers browser requests (CORS), so search, place details and nearby places work on
  the web without a proxy. The legacy Places API does not: with `PlacesApiVersion.legacy` on the web you
  need a proxy, set through `mapsBaseUrl`.

- The Geocoding API rejects keys restricted by HTTP referrer, which is how web keys are usually
  restricted. On the web, either geocode through your own backend by pointing `mapsBaseUrl` at it, or use
  a separate key for geocoding there. `useFreeGeocoding` is not available on the web.

## Setup

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  place_picker_google: <latest_version>
```

Now in your `Dart` code, you can use:
```dart
import 'package:place_picker_google/place_picker_google.dart';
```

## Basic usage

You can use PlacePicker by pushing to a new page using Navigator, OR put as a child of any widget.  
When the user picks a place on the map, it will return result to `onPlacePicked` with `LocationResult` type.
Alternatively, you can build your own way with `selectedPlaceWidgetBuilder` and fetch result from it (See the instruction below).

```dart
PlacePicker(
        apiKey: Platform.isAndroid
            ? 'GOOGLE_MAPS_API_KEY_ANDROID'
            : 'GOOGLE_MAPS_API_KEY_IOS',
        onPlacePicked: (LocationResult result) {
          debugPrint("Place picked: ${result.formattedAddress}");
        },
        initialLocation: const LatLng(
          29.378586,
          47.990341,
        ),
        searchInputConfig: const SearchInputConfig(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 8.0,
          ),
          autofocus: false,
          textDirection: TextDirection.ltr,
        ),
        searchInputDecorationConfig: const SearchInputDecorationConfig(
          hintText: "Search for a building, street or ...",
        ),
    ),
```

## Errors

The picker shows failures to the user itself: a failed address lookup or search offers "Try again",
Confirm stays disabled until the place is known, and missing location access links to the app's
settings. The texts are in `LocalizationConfig`. `onError` also hands every failure to your app, for
logging.

To see why something failed, pass `onError`.
Google's errors arrive as a `GoogleApiException` with Google's status:

```dart
PlacePicker(
  apiKey: 'YOUR_KEY',
  onError: (error) {
    if (error is GoogleApiException) debugPrint('${error.status}: ${error.message}');
  },
)
```

`REQUEST_DENIED` or `PERMISSION_DENIED` usually means the API is not enabled for the key's project
(for search: `Places API (New)`, not the legacy `Places API`), billing is off, or the key is restricted
to your app and the headers below are missing.

## Restricted API keys

Places and Geocoding are called over HTTP, so an API key restricted to your Android or iOS app is
rejected unless the request says which app it comes from. Pass those headers in `mapsApiHeaders`.
The [google_api_headers](https://pub.dev/packages/google_api_headers) package builds them:

```dart
final headers = await GoogleApiHeaders().getHeaders();

PlacePicker(
  apiKey: 'YOUR_KEY',
  mapsApiHeaders: headers,
)
```

On Android the headers are `X-Android-Package` and `X-Android-Cert`, on iOS `X-Ios-Bundle-Identifier`.
These values can be read from your app, so for the strongest protection call Places from your own
backend instead (see `placesBaseUrl`).

## Search by coordinates

Typing coordinates such as `29.3786, 47.9903` into the search field offers to move the map to that
point. Turn it off with `enableCoordinateSearch: false`.

## Search field shadow and theme

The search field's border and fill color follow your app's `InputDecorationTheme` unless you set them.
To lift the field off the map, give it a shadow:

```dart
searchInputDecorationConfig: SearchInputDecorationConfig(
  elevation: 4,
  borderRadius: BorderRadius.circular(12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  ),
),
```

## Enabling nearby searches

If you do want to fetch places from a custom location or refresh them when the user moves the map, you must enable /nearbysearch queries in `Place Picker`.

To do that, enable `enableNearbyPlaces` flag in the package.

The selected place and nearby places panels hide while the keyboard is open, so the keyboard never
covers them. Set `hideBottomPanelsWhenKeyboardOpen: false` to keep them visible.

## Customizing selected place UI

By default, when a user selects a place by using auto complete search or dragging/tapping the map, 
we display the information in a sheet over the bottom of the map.

However, if you don't like this UI/UX, simply override the builder using `selectedPlaceWidgetBuilder`. 

**Note that using this customization WILL NOT INVOKE `onPlacePicked` callback**

Your widget is drawn over the bottom of the map, so give it its own background.

## Free Geocoding (Reduce Google API Billing)

This package supports free geocoding using the [geocoding](https://pub.dev/packages/geocoding) package, which leverages the device’s native geocoding capabilities on iOS and Android.

Set `useFreeGeocoding` in `PlacePicker` as true to access geocoding API's.

### Benefits
- Avoids Google Geocoding API calls → **Reduce billing costs**
- On-device geocoding for common address lookups
- Works offline for some platforms (cached or approximated results)

### Note:

- Native geocoding may provide less detailed results than Google Geocoding API.
- For precise or international addresses, use Google’s API as a fallback.
- Not available on the web.

## Packages Used

Below are the information about the packages used.

PACKAGE | INFO
---|---
[http](https://pub.dev/packages/http) | To consume HTTP resources
[geolocator](https://pub.dev/packages/geolocator) | Access to location services
[google_maps_flutter](https://pub.dev/packages/google_maps_flutter) | Access to Google Maps widget
[geocoding](https://pub.dev/packages/geocoding) | Access to free Geocoding services
[pointer_interceptor](https://pub.dev/packages/pointer_interceptor) | Stops clicks on widgets over the map reaching the map on the web

## Feature Requests and Issues

Please file feature requests and bugs at the [issue tracker][tracker].

[tracker]: https://github.com/joafc96/place_picker_google/issues/new

## Support

[![PayPal](https://img.shields.io/badge/PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/JomonJoshyGeorge)

## Contribute

Issues and PRs welcome. Unless otherwise specified, all contributions to this lib will be under MIT license.
