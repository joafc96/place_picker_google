import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/place_picker_google.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'dart:io' show Platform;

/// Google Maps keys, passed in at build time from example/.env with
/// `flutter run --dart-define-from-file=.env`.
const _androidKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY_ANDROID');
const _iosKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY_IOS');
const _webKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY_WEB');

void main() {
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Google Place Picker Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GooglePlacePickerExample(),
    );
  }
}

class GooglePlacePickerExample extends StatefulWidget {
  const GooglePlacePickerExample({super.key});

  @override
  State<GooglePlacePickerExample> createState() =>
      _GooglePlacePickerExampleState();
}

class _GooglePlacePickerExampleState extends State<GooglePlacePickerExample> {
  GoogleMapController? mapController;
  bool _useFreeGeocoding = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SwitchListTile(
            title: const Text("Use Free Geocoding"),
            value: _useFreeGeocoding,
            onChanged: (value) {
              setState(() {
                _useFreeGeocoding = value;
              });
            },
          ),
          ElevatedButton(
            child: const Text("Pick Delivery location"),
            onPressed: () {
              showPlacePicker();
            },
          ),
        ],
      ),
    );
  }

  void showPlacePicker() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) {
          return PlacePicker(
            useFreeGeocoding: _useFreeGeocoding,
            mapsBaseUrl: kIsWeb
                ? 'https://cors-anywhere.herokuapp.com/https://maps.googleapis.com/maps/api/'
                : "https://maps.googleapis.com/maps/api/",
            usePinPointingSearch: true,
            apiKey: kIsWeb
                ? _webKey
                : Platform.isAndroid
                    ? _androidKey
                    : _iosKey,
            onPlacePicked: (LocationResult result) {
              debugPrint("Place picked: ${result.formattedAddress}");
              Navigator.of(context).pop();
            },
            enableNearbyPlaces: false,
            showSearchInput: true,
            initialLocation: const LatLng(
              29.378586,
              47.990341,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onMapCreated: (controller) {
              mapController = controller;
            },
            searchInputConfig: const SearchInputConfig(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              autofocus: false,
              textDirection: TextDirection.ltr,
            ),
            searchInputDecorationConfig: const SearchInputDecorationConfig(
              hintText: "Search for a building, street or ...",
            ),
            // selectedPlaceWidgetBuilder: (ctx, state, result) {
            //   return const SizedBox.shrink();
            // },
            googleAPIParameters: const GoogleAPIParameters(radius: 150),
          );
        },
      ),
    );
  }
}
