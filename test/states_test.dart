import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:place_picker_google/src/widgets/picker_message.dart';
import 'package:place_picker_google/src/widgets/skeleton.dart';

Widget _app(Widget child) => MaterialApp(home: Material(child: child));

void main() {
  group('SelectedPlace with an error', () {
    Widget place({VoidCallback? onRetry}) => _app(
          SelectedPlace(
            onTap: () {},
            locationName: 'Old place',
            errorText: "Couldn't load this address.",
            onRetry: onRetry,
            retryLabel: 'Try again',
            selectedPlaceConfig: const SelectedPlaceConfig(),
          ),
        );

    testWidgets('says what failed and keeps Confirm disabled', (tester) async {
      await tester.pumpWidget(place(onRetry: () {}));

      expect(find.text("Couldn't load this address."), findsOneWidget);
      expect(find.text('Old place'), findsNothing);
      final confirm = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(confirm.onPressed, isNull);
    });

    testWidgets('Try again looks the place up again', (tester) async {
      var retries = 0;
      await tester.pumpWidget(place(onRetry: () => retries++));

      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('offers no retry when there is nothing to retry',
        (tester) async {
      await tester.pumpWidget(place());

      expect(find.text('Try again'), findsNothing);
    });
  });

  testWidgets('PickerMessage shows its action only with a callback',
      (tester) async {
    await tester.pumpWidget(
      _app(const PickerMessage(text: 'Oops', actionLabel: 'Settings')),
    );
    expect(find.text('Settings'), findsNothing);

    var opened = false;
    await tester.pumpWidget(
      _app(
        PickerMessage(
          text: 'Oops',
          actionLabel: 'Settings',
          onAction: () => opened = true,
        ),
      ),
    );
    await tester.tap(find.text('Settings'));
    expect(opened, isTrue);
  });

  testWidgets('placeholder rows are announced once, not per row',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(const RowsSkeleton(label: 'Finding place...', count: 3)),
    );

    expect(find.bySemanticsLabel('Finding place...'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('NearbyPlaces shows placeholder rows while loading',
      (tester) async {
    await tester.pumpWidget(
      _app(
        const NearbyPlaces(
          nearbyPlaces: [],
          nearbyPlaceText: 'Nearby Places',
          isLoading: true,
        ),
      ),
    );

    expect(find.byType(RowsSkeleton), findsOneWidget);
  });

  test('LocalizationConfig has defaults for every new text', () {
    const texts = LocalizationConfig(
      findingPlace: 'f',
      noResultsFound: 'n',
      unnamedLocation: 'u',
    );
    expect(
      [
        texts.addressError,
        texts.noAddressFound,
        texts.searchError,
        texts.placeError,
        texts.retry,
        texts.locationDenied,
        texts.locationUnknown,
        texts.openSettings,
      ],
      everyElement(isNotEmpty),
    );
    expect(texts.retry, const LocalizationConfig.init().retry);
  });
}
