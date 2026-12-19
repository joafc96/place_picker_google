import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:place_picker_google/place_picker_google.dart';
import 'package:place_picker_google/src/services/index.dart';
import 'package:place_picker_google/src/utils/index.dart';
import 'package:place_picker_google/src/widgets/picker_message.dart';
import 'package:place_picker_google/src/widgets/skeleton.dart';
import 'package:place_picker_google/src/widgets/skin/measure_size.dart';
import 'package:place_picker_google/src/widgets/web/map_pointer_shield.dart';
import 'package:place_picker_google/src/widgets/skin/picker_motion.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

typedef SelectedPlaceWidgetBuilder = Widget Function(
  BuildContext context,
  SearchingState state,
  LocationResult? selectedPlace,
);

typedef PinWidgetBuilder = Widget Function(
  BuildContext context,
  PinState state,
);

typedef BackWidgetBuilder = Widget Function(BuildContext context);

/// Google place picker widget made with map widget from
/// [google_maps_flutter](https://pub.dev/packages/google_maps_flutter)
/// and calls to [Places API (New)](https://developers.google.com/maps/documentation/places/web-service/op-overview).
///
/// The API key should have `Maps SDK for Android`, `Maps SDK for iOS`,
/// `Places API (New)` and `Geocoding API` enabled. Set [placesApiVersion] to
/// [PlacesApiVersion.legacy] if your project still uses the legacy Places API.
class PlacePicker extends StatefulWidget {
  static const LatLng defaultLocation = LatLng(37.4219983, -122.084);

  /// API key generated from Google Cloud Console. You can get an API key
  /// [here](https://cloud.google.com/maps-platform/)
  final String apiKey;

  /// Base url of the Geocoding API, and of the Places API when
  /// [placesApiVersion] is [PlacesApiVersion.legacy].
  final String? mapsBaseUrl;

  /// Which Places web service to call. Defaults to [PlacesApiVersion.newApi].
  ///
  /// Google no longer lets new Cloud projects enable the legacy Places API.
  final PlacesApiVersion placesApiVersion;

  /// Base url of Places API (New). Defaults to
  /// `https://places.googleapis.com/v1/`. Point it at your own proxy if you
  /// don't want the API key in the app.
  final String? placesBaseUrl;

  /// HTTP client used for Places and Geocoding requests. When given, the
  /// picker does not close it.
  final http.Client? mapsHttpClient;

  /// Extra headers sent with Places and Geocoding requests.
  ///
  /// Use it with an API key restricted to your app: send `X-Android-Package`
  /// and `X-Android-Cert` on Android, or `X-Ios-Bundle-Identifier` on iOS.
  /// The [google_api_headers](https://pub.dev/packages/google_api_headers)
  /// package builds them for you.
  final Map<String, String>? mapsApiHeaders;

  /// Callback method for when the map is ready to be used.
  ///
  /// Used to receive a [GoogleMapController] for this [GoogleMap].
  final MapCreatedCallback? onMapCreated;

  /// Type of map to be displayed
  ///
  /// Defaults to [MapType.normal]
  final MapType mapType;

  /// Location to be displayed when screen is showed. If this is set or not null, the
  /// map does not pan to the user's current location.
  final LatLng? initialLocation;

  /// Map minimum zoom level & maximum zoom level
  final MinMaxZoomPreference minMaxZoomPreference;

  /// Localization Config for passing localized values
  final LocalizationConfig localizationConfig;

  /// Callback with `LocationResult` for when user clicks the confirm button
  final ValueChanged<LocationResult>? onPlacePicked;

  /// Called when a lookup fails: search, place details, nearby places or
  /// reverse geocoding. Google's errors arrive as a [GoogleApiException],
  /// whose status says why (e.g. `REQUEST_DENIED` for a key that is wrong,
  /// restricted, or lacks the API). Without it, a failure only shows as
  /// "No results found".
  final ValueChanged<Object>? onError;

  /// Search Input
  final bool showSearchInput;
  final SearchInputConfig searchInputConfig;
  final SearchInputDecorationConfig searchInputDecorationConfig;

  /// Nearby Places
  final TextStyle? nearbyPlaceItemStyle;
  final TextStyle? nearbyPlaceStyle;
  final bool enableNearbyPlaces;

  /// Selected Place
  final SelectedPlaceConfig selectedPlaceConfig;

  /// The platform look: Apple Maps like on iOS and Google Maps like on
  /// Android by default. Force one with [PickerStyle.cupertino] or
  /// [PickerStyle.material].
  final PickerStyle style;

  /// Hide the selected place and nearby places panels while the keyboard is
  /// open, so they are not covered by it. Defaults to true.
  final bool hideBottomPanelsWhenKeyboardOpen;

  /// Let users type coordinates such as `29.3786, 47.9903` into the search
  /// field to jump to that point. Defaults to true.
  final bool enableCoordinateSearch;

  /// Builder method for selected place widget
  final SelectedPlaceWidgetBuilder? selectedPlaceWidgetBuilder;

  /// True if a "My Location" layer should be shown on the map.
  ///
  /// This layer includes a location indicator at the current device location,
  /// as well as a My Location button.
  /// * The indicator is a small blue dot if the device is stationary, or a
  /// chevron if the device is moving.
  /// * The My Location button animates to focus on the user's current location
  /// if the user's location is currently known.
  ///
  /// Enabling this feature requires adding location permissions to both native
  /// platforms of your app.
  /// * On Android add either
  /// `<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />`
  /// or `<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />`
  /// to your `AndroidManifest.xml` file. `ACCESS_COARSE_LOCATION` returns a
  /// location with an accuracy approximately equivalent to a city block, while
  /// `ACCESS_FINE_LOCATION` returns as precise a location as possible, although
  /// it consumes more battery power. You will also need to request these
  /// permissions during run-time. If they are not granted, the My Location
  /// feature will fail silently.
  /// * On iOS add a `NSLocationWhenInUseUsageDescription` key to your
  /// `Info.plist` file. This will automatically prompt the user for permissions
  /// when the map tries to turn on the My Location layer.
  final bool myLocationEnabled;

  /// Enables or disables the my-location button.
  ///
  /// The my-location button causes the camera to move such that the user's
  /// location is in the center of the map. If the button is enabled, it is
  /// only shown when the my-location layer is enabled.
  ///
  /// By default, the my-location button is enabled (and hence shown when the
  /// my-location layer is enabled).
  ///
  /// See also:
  ///   * [myLocationEnabled] parameter.
  final bool myLocationButtonEnabled;

  /// Config of my location FAB
  final MyLocationFABConfig myLocationFABConfig;

  /// The elevation provided for the autocomplete overlay.
  @Deprecated(
    'The suggestions panel follows the platform look now, '
    'shadow included. Will be removed in 2.0.0.',
  )
  final double autoCompleteOverlayElevation;

  /// Whether to set the selection to tappable or scrollable
  final bool usePinPointingSearch;

  /// Places api call debounce time in milli seconds
  /// works only for [usePinPointingSearch] is enabled
  final int pinPointingDebounceDuration;

  /// Builder method for pinPointing Pin widget
  final PinWidgetBuilder? pinPointingPinWidgetBuilder;

  /// Builder method for back button widget
  final BackWidgetBuilder? backWidgetBuilder;

  /// True if the map view should respond to rotate gestures.
  final bool rotateGesturesEnabled;

  /// True if the map view should respond to scroll gestures.
  final bool scrollGesturesEnabled;

  /// True if the map view should show zoom controls. This includes two buttons
  /// to zoom in and zoom out. The default value is to show zoom controls.
  ///
  /// This is only supported on Android. And this field is silently ignored on iOS.
  final bool zoomControlsEnabled;

  /// True if the map view should respond to zoom gestures.
  final bool zoomGesturesEnabled;

  /// True if the map view should respond to tap gestures.
  final bool tapGesturesEnabled;

  /// True if the map view should be in lite mode. Android only.
  ///
  /// See https://developers.google.com/maps/documentation/android-sdk/lite#overview_of_lite_mode for more details.
  final bool liteModeEnabled;

  /// True if the map view should respond to tilt gestures.
  final bool tiltGesturesEnabled;

  /// True if 45 degree imagery should be enabled. Web only.
  final bool fortyFiveDegreeImageryEnabled;

  /// True if the map should show a compass when rotated.
  final bool compassEnabled;

  /// True if the map should show a toolbar when you interact with the map. Android only.
  final bool mapToolbarEnabled;

  /// Enables or disables the indoor view from the map
  final bool indoorViewEnabled;

  /// Enables or disables showing 3D buildings where available
  final bool buildingsEnabled;

  /// Enables or disables the traffic layer of the map
  final bool trafficEnabled;

  /// Identifier that's associated with a specific cloud-based map style.
  ///
  /// See https://developers.google.com/maps/documentation/get-map-id
  /// for more details.
  final String? mapId;

  /// Use [mapId] instead.
  @Deprecated('Use mapId instead. Will be removed in 2.0.0.')
  final String? cloudMapId;

  /// Called every time a [GoogleMap] is long pressed.
  final ArgumentCallback<LatLng>? onLongPress;

  /// Polygons to be placed on the map.
  final Set<Polygon> polygons;

  /// Polylines to be placed on the map.
  final Set<Polyline> polylines;

  /// Tile overlays to be placed on the map.
  final Set<TileOverlay> tileOverlays;

  /// Circles to be placed on the map.
  final Set<Circle> circles;

  /// This setting controls how the API handles gestures on the map. Web only.
  ///
  /// See [WebGestureHandling] for more details.
  final WebGestureHandling? webGestureHandling;

  /// Which gestures should be consumed by the map.
  ///
  /// It is possible for other gesture recognizers to be competing with the map on pointer
  /// events, e.g if the map is inside a [ListView] the [ListView] will want to handle
  /// vertical drags. The map will claim gestures that are recognized by any of the
  /// recognizers on this list.
  ///
  /// When this set is empty, the map will only handle pointer events for gestures that
  /// were not claimed by any other gesture recognizer.
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers;

  /// Geographical bounding box for the camera target.
  final CameraTargetBounds cameraTargetBounds;

  /// Configuration for Google Maps Places and Geocoding API requests,
  /// including language, region, radius and bounds.
  final GoogleAPIParameters googleAPIParameters;

  /// Use free place-marks service from geocoding package to get address from coordinates,
  /// instead of the priced one provided by Google.
  final bool useFreeGeocoding;

  const PlacePicker({
    super.key,
    required this.apiKey,
    this.mapsBaseUrl = 'https://maps.googleapis.com/maps/api/',
    this.placesApiVersion = PlacesApiVersion.newApi,
    this.placesBaseUrl,
    this.mapsApiHeaders,
    this.mapsHttpClient,
    this.onMapCreated,
    this.initialLocation,
    this.onPlacePicked,
    this.onError,
    this.mapType = MapType.normal,
    this.minMaxZoomPreference = const MinMaxZoomPreference(0, 16.0),
    this.localizationConfig = const LocalizationConfig.init(),
    this.showSearchInput = true,
    this.searchInputConfig = const SearchInputConfig(),
    this.searchInputDecorationConfig = const SearchInputDecorationConfig(),
    this.enableNearbyPlaces = true,
    this.nearbyPlaceItemStyle,
    this.nearbyPlaceStyle,
    this.selectedPlaceWidgetBuilder,
    this.selectedPlaceConfig = const SelectedPlaceConfig(),
    this.style = PickerStyle.adaptive,
    this.hideBottomPanelsWhenKeyboardOpen = true,
    this.enableCoordinateSearch = true,
    this.myLocationFABConfig = const MyLocationFABConfig(),
    this.autoCompleteOverlayElevation = 0,
    this.usePinPointingSearch = false,
    this.pinPointingDebounceDuration = 500,
    this.pinPointingPinWidgetBuilder,
    this.rotateGesturesEnabled = true,
    this.scrollGesturesEnabled = true,
    this.zoomControlsEnabled = true,
    this.zoomGesturesEnabled = true,
    this.tapGesturesEnabled = true,
    this.liteModeEnabled = false,
    this.tiltGesturesEnabled = true,
    this.fortyFiveDegreeImageryEnabled = false,
    this.myLocationEnabled = false,
    this.myLocationButtonEnabled = false,
    this.compassEnabled = true,
    this.mapToolbarEnabled = true,
    this.buildingsEnabled = true,
    this.indoorViewEnabled = false,
    this.trafficEnabled = false,
    this.mapId,
    @Deprecated('Use mapId instead. Will be removed in 2.0.0.') this.cloudMapId,
    this.onLongPress,
    this.polygons = const <Polygon>{},
    this.polylines = const <Polyline>{},
    this.tileOverlays = const <TileOverlay>{},
    this.gestureRecognizers = const <Factory<OneSequenceGestureRecognizer>>{},
    this.circles = const <Circle>{},
    this.webGestureHandling,
    this.cameraTargetBounds = CameraTargetBounds.unbounded,
    this.googleAPIParameters = const GoogleAPIParameters(),
    this.backWidgetBuilder,
    this.useFreeGeocoding = false,
  });

  @override
  State<StatefulWidget> createState() => PlacePickerState();
}

/// Place picker state
class PlacePickerState extends State<PlacePicker> with WidgetsBindingObserver {
  /// Map Controller Completer
  final Completer<GoogleMapController> mapController = Completer();

  /// Autocomplete, place details and nearby places, for the chosen API.
  late final PlacesClient _placesClient = PlacesClient(
    version: widget.placesApiVersion,
    apiKey: widget.apiKey,
    baseUrl: widget.placesApiVersion == PlacesApiVersion.newApi
        ? widget.placesBaseUrl
        : widget.mapsBaseUrl,
    httpClient: widget.mapsHttpClient,
    apiHeaders: widget.mapsApiHeaders,
  );

  /// Turns a point into addresses: the device's geocoder when
  /// [PlacePicker.useFreeGeocoding] is on, Google's otherwise.
  late final ReverseGeocoder _reverseGeocoder = widget.useFreeGeocoding
      ? DeviceReverseGeocoder()
      : GoogleReverseGeocoder(
          GoogleGeocodingService(
            apiKey: widget.apiKey,
            baseUrl: widget.mapsBaseUrl,
            httpClient: widget.mapsHttpClient,
            apiHeaders: widget.mapsApiHeaders,
          ),
          language: () => _language,
          region: widget.googleAPIParameters.region,
        );

  /// The user's own position, for the first camera and "locate me".
  final DeviceLocation _deviceLocation = const DeviceLocation();

  /// Focus node of the search input
  late final FocusNode _focusNode;

  /// True when the picker created [_focusNode] and so must dispose it.
  late final bool _ownsFocusNode;

  /// Controller for the search input
  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchInputConfig.initialValue ?? '',
  );

  /// Current location of the marker
  LatLng? _currentLocation;

  /// Flag to toggle whether map can be shown or not
  bool _canLoadMap = false;

  /// Indicator for the selected location
  final Set<Marker> markers = {};

  /// GeoCoding result returned after user completes selection
  LocationResult? _geocodingResult;

  /// Overlay to display autocomplete suggestions
  OverlayEntry? _suggestionsOverlayEntry;

  /// List to populate nearby places from places api
  List<NearbyPlace> nearbyPlaces = [];

  /// Session token for autocomplete. Renewed after each place details call,
  /// which ends Google's billing session.
  String sessionToken = Uuid().generateV4();

  /// To find the render box of search input
  GlobalKey searchInputKey = GlobalKey(debugLabel: "__search_input_box__");

  String previousSearchTerm = '';

  /// Unique link used for composited target and follower
  final _layerLink = LayerLink();

  /// initial zoom level
  late double _zoom = widget.minMaxZoomPreference.maxZoom ?? 16.0;

  /// debounce timer to stop unwanted places api calls
  Timer? _debounce;

  /// internal state to handle the pin
  PinState _pinState = PinState.preparing;

  /// internal state to handle the searching state
  SearchingState _searchingState = SearchingState.idle;

  /// simple getter to check whether searchingState is searching
  bool get isSearching => _searchingState == SearchingState.searching;

  /// True while the on-screen keyboard is open.
  bool _keyboardVisible = false;

  /// True while the search field has focus.
  bool _searchFocused = false;

  /// True while "locate me" waits for the device's position.
  bool _locating = false;

  /// How the last address lookup went.
  _AddressStatus _addressStatus = _AddressStatus.pending;

  /// The spot last looked up, so a failed lookup can be tried again.
  ({LatLng latLng, AutoCompleteItem? item})? _lastLookup;

  /// Why the picker could not use the device's position, if it couldn't.
  _LocationNotice? _locationNotice;

  /// True while nearby places load.
  bool _nearbyLoading = false;

  /// Height of the sheet drawn over the bottom of the map. The map is padded
  /// by it, so its centre, and the pin, sit in the part left visible.
  double _sheetHeight = 0;

  /// The platform look, from [PlacePicker.style] and the theme's platform.
  PickerSkin get _skin =>
      PickerSkin.resolve(widget.style, Theme.of(context).platform);

  /// True when the bottom sheet is shown: it hides while the keyboard is up.
  bool get _showsSheet =>
      !(widget.hideBottomPanelsWhenKeyboardOpen && _keyboardVisible);

  /// How much of the map, from the bottom, the sheet covers.
  double get _sheetInset => _showsSheet ? _sheetHeight : 0;

  /// To prevent infinite loop
  /// The onCameraIdle callback in Google Maps Flutter for Android,
  /// can be triggered infinitely if there is some unintended feedback loop in the code.
  bool _isAnimating = false;

  /// Camera Position
  /// The position of the map "camera", the view point from which the world is shown in the map view.
  CameraPosition? cameraPosition;

  /// The selected nearby place if enabled.
  NearbyPlace? selectedNearbyPlace;

  /// Where the map opens: the caller's location, else the user's, else
  /// [PlacePicker.defaultLocation].
  LatLng get _startLocation =>
      widget.initialLocation ?? _currentLocation ?? PlacePicker.defaultLocation;

  /// Session token sent to Google: the caller's, or the picker's own.
  String get _sessionToken =>
      widget.googleAPIParameters.sessionToken ?? sessionToken;

  /// Language for Google results: the caller's, or the app's locale.
  String? get _language =>
      widget.googleAPIParameters.language ??
      Localizations.maybeLocaleOf(context)?.languageCode;

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.searchInputConfig.focusNode == null;
    _focusNode = widget.searchInputConfig.focusNode ?? FocusNode();
    WidgetsBinding.instance.addObserver(this);
    _focusNode.addListener(_onSearchFocusChange);
    _initializePositionAndMarkers();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.removeListener(_onSearchFocusChange);
    _debounce?.cancel();
    _hideOverlay();
    if (_ownsFocusNode) _focusNode.dispose();
    _searchController.dispose();
    _placesClient.dispose();
    _reverseGeocoder.dispose();
    super.dispose();
  }

  void _onSearchFocusChange() {
    if (_searchFocused != _focusNode.hasFocus) {
      setState(() => _searchFocused = _focusNode.hasFocus);
    }
  }

  @override
  void didChangeMetrics() {
    final view = View.maybeOf(context);
    if (view == null) return;
    final visible = view.viewInsets.bottom > 0;
    if (visible != _keyboardVisible) {
      setState(() => _keyboardVisible = visible);
    }
  }

  Future<void> _initializePositionAndMarkers() async {
    final position = widget.initialLocation ?? await _userPosition();
    if (!mounted) return;

    setState(() {
      _currentLocation = position;

      if (!widget.usePinPointingSearch && widget.initialLocation != null) {
        markers.add(
          Marker(
            position: widget.initialLocation!,
            markerId: const MarkerId("selected-location"),
          ),
        );
      }

      _canLoadMap = true;
    });
  }

  /// The user's position, or null when it can't be read.
  ///
  /// With location services off, offers to turn them on first.
  Future<LatLng?> _userPosition() async {
    final lookup = await _deviceLocation.locate();
    if (!mounted) return null;
    setState(() {
      _locationNotice = switch (lookup) {
        LocationDenied() => _LocationNotice.denied,
        LocationUnknown() => _LocationNotice.unknown,
        Located() || ServicesOff() => null,
      };
    });
    switch (lookup) {
      case Located(:final latLng):
        return latLng;
      case ServicesOff():
        await _offerLocationSettings();
        return null;
      case LocationDenied():
      case LocationUnknown():
        return null;
    }
  }

  /// Asks the user to turn location services on. The picker closes when they
  /// agree, because they leave the app for the settings.
  Future<void> _offerLocationSettings() async {
    if (!mounted) return;
    final texts = widget.localizationConfig;
    final agreed =
        await _skin.confirm(
          context,
          title: texts.locationDisabledTitle,
          // iOS can't open the location settings for the user, so its
          // message says where to go.
          message: PlatformInfo.isiOS
              ? texts.locationDisabledMessageIOS
              : texts.locationDisabledMessage,
          cancel: texts.cancel,
          ok: texts.ok,
        ) ??
        false;
    if (!agreed) return;
    if (!PlatformInfo.isiOS) await _deviceLocation.openSettings();
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Logs a failed lookup and hands it to [PlacePicker.onError].
  ///
  /// A [GoogleApiException] with `REQUEST_DENIED` or `PERMISSION_DENIED`
  /// usually means the API is not enabled for the key, or the key is
  /// restricted to the app and `mapsApiHeaders` is not set.
  void _reportError(String what, Object error) {
    debugPrint('PlacePicker: $what: $error');
    widget.onError?.call(error);
  }

  /// Removes the suggestions overlay, if shown.
  void _hideOverlay() {
    _suggestionsOverlayEntry
      ?..remove()
      ..dispose();
    _suggestionsOverlayEntry = null;
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    _searchController.clear();
    _hideOverlay();
  }

  /// On the web the map is an HTML element that would take clicks meant for
  /// widgets drawn over it. This stops that. Does nothing on other platforms.
  Widget _blockMapPointers(Widget child) {
    return shieldFromMap(child);
  }

  @override
  Widget build(BuildContext context) {
    return PickerSkinScope(
      skin: _skin,
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _dismissKeyboard,
          child: _buildMapContent(),
        ),
      ),
    );
  }

  Widget _buildMapContent() {
    return Stack(
      children: [
        _canLoadMap
            ? _buildGoogleMap()
            : _MapPlaceholder(label: widget.localizationConfig.findingPlace),
        if (widget.usePinPointingSearch) _buildPinPointingIndicator(),
        if (widget.showSearchInput) _buildSearchInput(),
        if (widget.myLocationButtonEnabled) _buildMyLocationButton(),
        if (_showsSheet) _buildBottomSheet(),
      ],
    );
  }

  Widget _buildGoogleMap() {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _startLocation,
        zoom: _getInitialZoom(),
      ),
      minMaxZoomPreference: widget.minMaxZoomPreference,
      mapType: widget.mapType,
      onTap: (coordinates) {
        _dismissKeyboard();
        onTap(coordinates);
      },
      markers: markers,
      onMapCreated: onMapCreated,
      onCameraIdle: onCameraIdle,
      onCameraMoveStarted: onCameraMoveStarted,
      onCameraMove: onCameraMove,
      rotateGesturesEnabled: widget.rotateGesturesEnabled,
      scrollGesturesEnabled: widget.scrollGesturesEnabled,
      zoomControlsEnabled: widget.zoomControlsEnabled,
      zoomGesturesEnabled: widget.zoomGesturesEnabled,
      liteModeEnabled: widget.liteModeEnabled,
      tiltGesturesEnabled: widget.tiltGesturesEnabled,
      fortyFiveDegreeImageryEnabled: widget.fortyFiveDegreeImageryEnabled,
      myLocationEnabled: widget.myLocationEnabled,
      // The picker draws its own locate button, so Google's stays off.
      myLocationButtonEnabled: false,
      compassEnabled: widget.compassEnabled,
      mapToolbarEnabled: widget.mapToolbarEnabled,
      buildingsEnabled: widget.buildingsEnabled,
      trafficEnabled: widget.trafficEnabled,
      mapId: widget.mapId ?? widget.cloudMapId,
      onLongPress: widget.onLongPress,
      polygons: widget.polygons,
      polylines: widget.polylines,
      circles: widget.circles,
      cameraTargetBounds: widget.cameraTargetBounds,
      tileOverlays: widget.tileOverlays,
      webGestureHandling: widget.webGestureHandling,
      gestureRecognizers: (widget.tapGesturesEnabled)
          ? widget.gestureRecognizers
          : <Factory<OneSequenceGestureRecognizer>>{
              Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
              Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
              Factory<HorizontalDragGestureRecognizer>(
                () => HorizontalDragGestureRecognizer(),
              ),
              Factory<VerticalDragGestureRecognizer>(
                () => VerticalDragGestureRecognizer(),
              ),
            },
      indoorViewEnabled: widget.indoorViewEnabled,
      padding: EdgeInsets.only(bottom: _sheetInset),
    );
  }

  double _getInitialZoom() {
    return (_currentLocation == null && widget.initialLocation == null)
        ? 4
        : _zoom;
  }

  Widget _buildSearchInput() {
    final skin = _skin;
    return SafeArea(
      child: Padding(
        padding:
            widget.searchInputConfig.padding ??
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            if (widget.backWidgetBuilder != null)
              Builder(
                builder: (ctx) =>
                    _blockMapPointers(widget.backWidgetBuilder!(ctx)),
              ),
            Expanded(
              child: CompositedTransformTarget(
                link: _layerLink,
                child: KeyedSubtree(
                  key: searchInputKey,
                  child: _blockMapPointers(
                    skin.searchBar(
                      context,
                      field: SearchInput(
                        inputConfig: widget.searchInputConfig,
                        onSearchInput: searchPlace,
                        decorationConfig: widget.searchInputDecorationConfig,
                        editController: _searchController,
                        focusNode: _focusNode,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ?skin.cancelSearchButton(
              context,
              visible: _searchFocused,
              label: widget.localizationConfig.cancel,
              onPressed: _dismissKeyboard,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinPointingIndicator() {
    return Positioned(
      left: 0,
      top: 0,
      right: 0,
      bottom: _sheetInset,
      child: UnconstrainedBox(
        child: FractionalTranslation(
          translation: const Offset(0, -0.5),
          child: _buildPinWidget(),
        ),
      ),
    );
  }

  /// Nearby Places
  Widget _buildNearbyPlaces() {
    return NearbyPlaces(
      onNearbyPlaceClicked: (NearbyPlace nearbyPlace) {
        /// update the nearby place state variable and animate to location.
        selectedNearbyPlace = nearbyPlace;
        animateToLocation(nearbyPlace.latLng!);
        _searchController.clear();
      },
      nearbyPlaces: nearbyPlaces,
      nearbyPlaceText: widget.localizationConfig.nearBy,
      nearbyPlaceStyle: widget.nearbyPlaceStyle,
      nearbyPlaceItemStyle: widget.nearbyPlaceItemStyle,
      isLoading: _nearbyLoading,
      loadingLabel: widget.localizationConfig.findingPlace,
    );
  }

  /// GOOGLE MAPS FLUTTER CALLBACKS
  /// On map created
  void onMapCreated(GoogleMapController controller) {
    if (!mapController.isCompleted) mapController.complete(controller);

    moveToCurrentUserLocation();

    if (widget.usePinPointingSearch) {
      setState(() {
        _pinState = PinState.idle;
        _searchingState = SearchingState.idle;
      });
    }

    /// invoke the `onMapCreated` callback
    widget.onMapCreated?.call(controller);
  }

  /// On Camera idle
  void onCameraIdle() {
    if (_isAnimating) return;

    /// if not pin pointing search
    /// set pin state as dragging and update and
    /// call the places API after the debounce is completed.
    if (widget.usePinPointingSearch &&
        _pinState == PinState.dragging &&
        cameraPosition != null) {
      _debouncePinPointing(cameraPosition!.target);
    }

    setState(() {
      _pinState = PinState.idle;
    });
  }

  /// On Camera move started
  void onCameraMoveStarted() {
    if (_isAnimating) return;

    setState(() {
      _pinState = PinState.dragging;
      if (widget.usePinPointingSearch) {
        _searchingState = SearchingState.searching;
      }
    });
  }

  /// On Camera move
  void onCameraMove(CameraPosition position) {
    if (_isAnimating) return;

    /// set current camera position
    /// when map is dragging
    cameraPosition = position;

    /// set zoom level
    _zoom = position.zoom;
  }

  /// On user taps map
  void onTap(LatLng position) {
    if (!widget.usePinPointingSearch) {
      setState(() {
        _searchingState = SearchingState.searching;
      });
    }

    _hideOverlay();

    /// remove selected nearby place
    selectedNearbyPlace = null;
    animateToLocation(position);
    _searchController.clear();
  }

  /// Debounce function for pin-pointing search
  void _debouncePinPointing(LatLng target) {
    _debounce?.cancel();
    _debounce = Timer(
      Duration(milliseconds: widget.pinPointingDebounceDuration),
      () {
        if (!mounted) return;

        /// remove selected nearby place
        selectedNearbyPlace = null;

        // The user put the map here: resolve it without moving the camera.
        _selectLocation(target);
      },
    );
  }

  /// My Location Widget
  Widget _buildMyLocationButton() {
    final config = widget.myLocationFABConfig;

    return AnimatedPositioned(
      duration: PickerMotion.of(context, PickerMotion.fade),
      top: config.top,
      bottom: config.bottom ?? _sheetInset + 12,
      right: config.right ?? 12,
      left: config.left,
      child: _blockMapPointers(
        _skin.locateButton(
          context,
          onPressed: _locateMe,
          busy: _locating,
          config: config,
        ),
      ),
    );
  }

  /// The sheet over the bottom of the map: the selected place and, when
  /// enabled, the nearby places. Its height pads the map.
  Widget _buildBottomSheet() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: MeasureSize(
        onChange: (size) {
          if (mounted && size.height != _sheetHeight) {
            setState(() => _sheetHeight = size.height);
          }
        },
        child: _blockMapPointers(
          widget.selectedPlaceWidgetBuilder == null
              ? _skin.sheet(
                  context,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ?_buildLocationNotice(),
                      _buildSelectedPlace(),
                      if (widget.enableNearbyPlaces) _buildNearbyPlaces(),
                    ],
                  ),
                )
              : Builder(
                  builder: (ctx) => widget.selectedPlaceWidgetBuilder!(
                    ctx,
                    _searchingState,
                    _geocodingResult,
                  ),
                ),
        ),
      ),
    );
  }

  /// Selected Place Widget
  Widget _buildSelectedPlace() {
    final result = _geocodingResult;
    final texts = widget.localizationConfig;
    final lastLookup = _lastLookup;
    return SelectedPlace(
      locationName: getLocationName(),
      formattedAddress: getFormattedLocationName(),
      isLoading: isSearching || _addressStatus == _AddressStatus.pending,
      loadingLabel: texts.findingPlace,
      errorText: switch (_addressStatus) {
        _AddressStatus.failed => texts.addressError,
        _AddressStatus.notFound => texts.noAddressFound,
        _AddressStatus.pending || _AddressStatus.found => null,
      },
      // Trying again only helps when the lookup failed. With no address
      // here, the user moves the pin instead.
      onRetry: _addressStatus == _AddressStatus.failed && lastLookup != null
          ? () => _selectLocation(
              lastLookup.latLng,
              autoCompleteResult: lastLookup.item,
            )
          : null,
      retryLabel: texts.retry,
      onTap: result == null ? null : () => widget.onPlacePicked?.call(result),
      selectedPlaceConfig: widget.selectedPlaceConfig,
    );
  }

  static const _noticePadding = EdgeInsets.fromLTRB(20, 0, 12, 8);

  /// A line above the place saying why the map didn't start at the user, or
  /// null when it did.
  Widget? _buildLocationNotice() {
    final texts = widget.localizationConfig;
    return switch (_locationNotice) {
      null => null,
      _LocationNotice.denied => PickerMessage(
        icon: Icons.location_disabled_outlined,
        text: texts.locationDenied,
        actionLabel: texts.openSettings,
        onAction: _deviceLocation.openAppSettings,
        padding: _noticePadding,
      ),
      _LocationNotice.unknown => PickerMessage(
        icon: Icons.location_searching,
        text: texts.locationUnknown,
        actionLabel: texts.retry,
        onAction: _locateMe,
        padding: _noticePadding,
      ),
    };
  }

  /// Pin Widget for Pin point selection
  Widget _buildPinWidget() {
    if (widget.pinPointingPinWidgetBuilder == null) {
      return AnimatedPin(state: _pinState);
    } else {
      return Builder(
        builder: (ctx) => widget.pinPointingPinWidgetBuilder!(ctx, _pinState),
      );
    }
  }

  /// Begins the search process by displaying a "wait" overlay then
  /// proceeds to fetch the autocomplete list.
  ///
  /// Coordinates such as `29.3786, 47.9903` skip the API and offer to move
  /// the map to that point.
  void searchPlace(String place) {
    /// on keyboard dismissal, the search was being triggered again
    /// this is to cap that.
    if (place == previousSearchTerm) return;

    previousSearchTerm = place;

    _hideOverlay();

    if (place.isEmpty || !mounted) return;

    final coordinates = widget.enableCoordinateSearch
        ? parseCoordinates(place)
        : null;
    if (coordinates != null) {
      displayAutoCompleteSuggestions([_coordinatesSuggestion(coordinates)]);
      return;
    }

    _showSearching();
    autoCompleteSearch(place);
  }

  /// One suggestion that moves the map to typed coordinates.
  RichSuggestion _coordinatesSuggestion(LatLng latLng) {
    final text = '${latLng.latitude}, ${latLng.longitude}';
    return RichSuggestion(
      autoCompleteItem: AutoCompleteItem(
        text: text,
        offset: 0,
        length: text.length,
      ),
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        _hideOverlay();
        selectedNearbyPlace = null;
        animateToLocation(latLng);
        _searchController.clear();
      },
    );
  }

  /// Shows placeholder rows under the search field while results load.
  void _showSearching() {
    _showSuggestions(
      RowsSkeleton(label: widget.localizationConfig.findingPlace),
    );
  }

  /// Shows [text] under the search field, with [onRetry] as "Try again".
  void _showSearchProblem(String text, VoidCallback onRetry) {
    _showSuggestions(
      PickerMessage(
        text: text,
        actionLabel: widget.localizationConfig.retry,
        onAction: onRetry,
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      ),
    );
  }

  /// Shows [content] in a panel under the search field, replacing whatever
  /// was shown there. The panel fades and slides in.
  void _showSuggestions(Widget content) {
    if (!mounted) return;
    _hideOverlay();

    final skin = _skin;
    final theme = Theme.of(context);
    final appear = PickerMotion.of(context, PickerMotion.fade);
    final searchInputBox =
        searchInputKey.currentContext?.findRenderObject() as RenderBox?;

    // The overlay sits above the picker, so it gets the skin and theme
    // handed down again.
    _suggestionsOverlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: searchInputBox?.size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, (searchInputBox?.size.height ?? 0) + 8),
          child: Theme(
            data: theme,
            child: PickerSkinScope(
              skin: skin,
              child: _blockMapPointers(
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: appear,
                  curve: Curves.easeOutCubic,
                  builder: (context, t, panel) => Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1 - t)),
                      child: panel,
                    ),
                  ),
                  child: Builder(
                    builder: (context) => skin.suggestionsPanel(
                      context,
                      // The overlay is outside the picker's Material, and the
                      // rows' ink needs one. It sits inside the panel so the
                      // ink draws over the panel's background.
                      child: Material(
                        type: MaterialType.transparency,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: content,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_suggestionsOverlayEntry!);
  }

  /// Turns autocomplete items into `RichSuggestion` widgets, or a single
  /// "no results" row when there are none.
  List<RichSuggestion> _suggestionRows(List<AutoCompleteItem> items) {
    if (items.isEmpty) {
      return [
        RichSuggestion(
          autoCompleteItem: AutoCompleteItem(
            text: widget.localizationConfig.noResultsFound,
            offset: 0,
            length: 0,
          ),
        ),
      ];
    }

    return items.map((item) {
      return RichSuggestion(
        autoCompleteItem: item,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          getDetailsAndSelectPlace(item);
        },
      );
    }).toList();
  }

  /// Display autocomplete suggestions with the overlay.
  void displayAutoCompleteSuggestions(List<RichSuggestion> suggestions) {
    _showSuggestions(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: suggestions,
      ),
    );
  }

  /// Moves the marker to the indicated lat,lng
  void setMarker(LatLng latLng) {
    setState(() {
      markers.clear();
      markers.add(
        Marker(markerId: const MarkerId("selected-location"), position: latLng),
      );
    });
  }

  /// Animates the camera to the provided location and
  /// updates other UI features to
  /// match the location.
  ///
  /// Safe to call after the picker is closed: it then does nothing.
  Future<void> animateToLocation(
    LatLng latLng, {
    AutoCompleteItem? autoCompleteResult,
  }) async {
    if (!mounted) return;

    // Camera callbacks are ignored until the place is resolved, so the end of
    // this glide is not taken for a drag by the user.
    _isAnimating = true;
    try {
      await _glideCameraTo(latLng);
      await _selectLocation(latLng, autoCompleteResult: autoCompleteResult);
    } catch (e) {
      _reportError('Moving the map failed', e);
    } finally {
      _isAnimating = false;
    }
  }

  /// Glides the camera to [latLng] at the current zoom; jumps there under
  /// Reduce Motion.
  Future<void> _glideCameraTo(LatLng latLng) async {
    final controller = await mapController.future;

    /// The picker may have been closed while waiting. Using the controller
    /// of a disposed map throws a StateError.
    if (!mounted) return;

    final update = CameraUpdate.newCameraPosition(
      CameraPosition(target: latLng, zoom: _zoom),
    );
    if (PickerMotion.reduced(context)) {
      await controller.moveCamera(update);
    } else {
      await controller.animateCamera(update, duration: PickerMotion.camera);
    }
  }

  /// Makes [latLng] the selected place: moves the marker there, looks up its
  /// address and nearby places. Leaves the camera where it is.
  Future<void> _selectLocation(
    LatLng latLng, {
    AutoCompleteItem? autoCompleteResult,
  }) async {
    if (!mounted) return;
    _lastLookup = (latLng: latLng, item: autoCompleteResult);
    setState(() => _searchingState = SearchingState.searching);
    try {
      if (!widget.usePinPointingSearch) setMarker(latLng);
      await _reverseGeocodeLatLng(
        latLng,
        autoCompleteResult: autoCompleteResult,
      );
      if (mounted && widget.enableNearbyPlaces) await _getNearbyPlaces(latLng);
    } catch (e) {
      _reportError('Looking up the place failed', e);
      _geocodingResult = null;
      _addressStatus = _AddressStatus.failed;
    } finally {
      if (mounted) setState(() => _searchingState = SearchingState.idle);
    }
  }

  void moveToCurrentUserLocation() => animateToLocation(_startLocation);

  /// Callback if user has enabled [myLocationButtonEnabled].
  /// Function will animate the camera to current location, given user has provided
  /// permission for location access.
  Future<void> _locateMe() async {
    setState(() => _locating = true);
    final position = await _userPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (position == null) return;

    selectedNearbyPlace = null;
    animateToLocation(position);
    _searchController.clear();
  }

  /// Looks up the addresses at [latLng] and selects the most precise one.
  ///
  /// Each address is named after what the user picked, the suggestion or
  /// the nearby place, when they picked one. Keeps the previous address when
  /// the lookup finds nothing or fails.
  Future<void> _reverseGeocodeLatLng(
    LatLng latLng, {
    AutoCompleteItem? autoCompleteResult,
  }) async {
    final List<LocationResult> results;
    try {
      results = await _reverseGeocoder.addressesAt(latLng);
    } catch (e) {
      _reportError('Reverse geocoding failed for $latLng', e);
      // Never leave the previous place selected: Confirm would pick it.
      _geocodingResult = null;
      _addressStatus = _AddressStatus.failed;
      return;
    }

    final pickedName =
        autoCompleteResult?.mainText ?? selectedNearbyPlace?.name;
    for (final result in results) {
      result
        ..name = pickedName ?? result.name
        ..nearbyPlace = selectedNearbyPlace;
    }

    _geocodingResult = results.firstOrNull;
    _addressStatus = results.isEmpty
        ? _AddressStatus.notFound
        : _AddressStatus.found;
  }

  /// Fetches the place autocomplete list with the query [place].
  Future<void> autoCompleteSearch(String place) async {
    final language = _language;
    final List<AutoCompleteItem> items;

    try {
      items = await _placesClient.autocomplete(
        place,
        parameters: widget.googleAPIParameters,
        sessionToken: _sessionToken,
        language: language,
        location: _geocodingResult?.latLng,
      );
    } catch (e) {
      _reportError('Places autocomplete failed for "$place"', e);
      if (!mounted || place != previousSearchTerm) return;
      _showSearchProblem(widget.localizationConfig.searchError, () {
        _showSearching();
        autoCompleteSearch(place);
      });
      return;
    }

    /// Drop answers to an older query, or after the field was cleared.
    if (!mounted || place != previousSearchTerm) return;

    displayAutoCompleteSuggestions(_suggestionRows(items));
  }

  /// To navigate to the selected place from the autocomplete list to the map,
  /// the lat,lng is required. This method fetches the lat,lng of the place and
  /// proceeds to moving the map to that location.
  Future<void> getDetailsAndSelectPlace(
    AutoCompleteItem autoCompleteResult,
  ) async {
    _hideOverlay();

    final placeId = autoCompleteResult.id;
    if (placeId == null) return;

    final language = _language;

    // The sheet shows the placeholder while the place's position loads.
    setState(() => _searchingState = SearchingState.searching);

    LatLng? latLng;
    try {
      latLng = await _placesClient.details(
        placeId,
        parameters: widget.googleAPIParameters,
        sessionToken: _sessionToken,
        language: language,
      );

      /// A details call ends Google's autocomplete session, so the next
      /// search starts a new one.
      sessionToken = Uuid().generateV4();
    } catch (e) {
      _reportError('Places details failed for $placeId', e);
    }
    if (!mounted) return;

    if (latLng == null) {
      setState(() => _searchingState = SearchingState.idle);
      _showSearchProblem(
        widget.localizationConfig.placeError,
        () => getDetailsAndSelectPlace(autoCompleteResult),
      );
      return;
    }

    /// remove selected nearby place
    selectedNearbyPlace = null;
    await animateToLocation(latLng, autoCompleteResult: autoCompleteResult);
    if (mounted) _searchController.clear();
  }

  /// Fetches and updates the nearby places to the provided lat,lng
  Future<void> _getNearbyPlaces(LatLng latLng) async {
    final language = _language;
    setState(() => _nearbyLoading = true);

    try {
      final places = await _placesClient.nearby(
        latLng,
        radius: widget.googleAPIParameters.radius ?? 150,
        language: language,
        region: widget.googleAPIParameters.region,
      );
      if (mounted) setState(() => nearbyPlaces = places);
    } catch (e) {
      _reportError('Nearby places failed for $latLng', e);
      if (mounted) setState(() => nearbyPlaces = []);
    } finally {
      if (mounted) setState(() => _nearbyLoading = false);
    }
  }

  /// Utility function to get clean readable name of a location. First checks
  /// for a human-readable name from the nearby list. This helps in the cases
  /// that the user selects from the nearby list (and expects to see that as a
  /// result, instead of road name). If no name is found from the nearby list,
  /// then the road name returned is used instead.
  String? getLocationName() {
    if (_geocodingResult == null) {
      return widget.localizationConfig.unnamedLocation;
    }

    if (selectedNearbyPlace != null) {
      return selectedNearbyPlace?.name;
    }

    return _geocodingResult?.name;
  }

  /// Utility function to get clean readable formatted address of a location.
  String getFormattedLocationName() {
    if (_geocodingResult == null) {
      return widget.localizationConfig.unnamedLocation;
    }

    return "${_geocodingResult?.formattedAddress}";
  }
}

/// How the last address lookup went.
enum _AddressStatus {
  /// Nothing looked up yet.
  pending,
  found,

  /// Google has no address for the spot.
  notFound,
  failed,
}

/// Why the picker could not use the device's position.
enum _LocationNotice { denied, unknown }

/// Stands in for the map until the first position is known: a calm,
/// pulsing surface, with the search bar and sheet already in place.
class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final skin = PickerSkin.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: Skeleton(
          label: label,
          child: ColoredBox(
            color: skin.skeletonColor(context).withValues(alpha: .5),
          ),
        ),
      ),
    );
  }
}
