import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:place_picker_google/src/widgets/skin/cupertino_picker_skin.dart';
import 'package:place_picker_google/src/widgets/skin/material_picker_skin.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

void main() {
  group('PickerSkin.resolve', () {
    test('adaptive follows the platform', () {
      expect(
        PickerSkin.resolve(PickerStyle.adaptive, TargetPlatform.iOS),
        isA<CupertinoPickerSkin>(),
      );
      expect(
        PickerSkin.resolve(PickerStyle.adaptive, TargetPlatform.android),
        isA<MaterialPickerSkin>(),
      );
    });

    test('a forced style wins over the platform', () {
      expect(
        PickerSkin.resolve(PickerStyle.material, TargetPlatform.iOS),
        isA<MaterialPickerSkin>(),
      );
      expect(
        PickerSkin.resolve(PickerStyle.cupertino, TargetPlatform.android),
        isA<CupertinoPickerSkin>(),
      );
    });
  });

  group('AnimatedPin', () {
    const head = Key('head');

    Widget pin(PinState state, {bool reduceMotion = false}) => MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: Center(
              child: AnimatedPin(
                state: state,
                child: const SizedBox(key: head, width: 10, height: 10),
              ),
            ),
          ),
        );

    setUp(() {
      // The landing taps a haptic, which goes to the platform.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    });

    testWidgets('lifts while dragging and lands back when idle',
        (tester) async {
      await tester.pumpWidget(pin(PinState.idle));
      final resting = tester.getTopLeft(find.byKey(head));

      await tester.pumpWidget(pin(PinState.dragging));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(head)).dy, resting.dy - 14);

      await tester.pumpWidget(pin(PinState.idle));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(head)), resting);
    });

    testWidgets('moves at once under Reduce Motion', (tester) async {
      await tester.pumpWidget(pin(PinState.idle, reduceMotion: true));
      final resting = tester.getTopLeft(find.byKey(head));

      await tester.pumpWidget(pin(PinState.dragging, reduceMotion: true));
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(head)).dy, resting.dy - 14);
    });

    testWidgets('draws nothing while preparing', (tester) async {
      await tester.pumpWidget(pin(PinState.preparing));
      expect(find.byKey(head), findsNothing);
    });
  });

  group('SelectedPlace', () {
    Widget place({required bool isLoading}) => MaterialApp(
          home: Material(
            child: SelectedPlace(
              onTap: () {},
              isLoading: isLoading,
              loadingLabel: 'Finding place...',
              locationName: 'Liberation Tower',
              formattedAddress: 'Kuwait City',
              selectedPlaceConfig: const SelectedPlaceConfig(),
            ),
          ),
        );

    testWidgets('disables Confirm and hides the text while loading',
        (tester) async {
      await tester.pumpWidget(place(isLoading: true));

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.text('Liberation Tower'), findsNothing);
      expect(find.bySemanticsLabel('Finding place...'), findsOneWidget);
    });

    testWidgets('shows the place and enables Confirm once loaded',
        (tester) async {
      await tester.pumpWidget(place(isLoading: false));

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);
      expect(find.text('Liberation Tower'), findsOneWidget);
      expect(find.text('Kuwait City'), findsOneWidget);
    });
  });

  group('SearchInput', () {
    Widget field(TextEditingController controller, List<String> searches) =>
        MaterialApp(
          home: Material(
            child: SearchInput(
              editController: controller,
              onSearchInput: searches.add,
              inputConfig: const SearchInputConfig(),
              decorationConfig: const SearchInputDecorationConfig(),
            ),
          ),
        );

    testWidgets('does not search again when only the cursor moves',
        (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final searches = <String>[];
      await tester.pumpWidget(field(controller, searches));

      await tester.enterText(find.byType(TextFormField), 'Sharq');
      await tester.pump(const Duration(milliseconds: 600));
      expect(searches, ['Sharq']);

      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.pump(const Duration(milliseconds: 600));
      expect(searches, ['Sharq']);
    });

    testWidgets('leaves a controller it was given usable', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller, []));
      await tester.pumpWidget(const SizedBox());

      expect(() => controller.text = 'still alive', returnsNormally);
    });
  });
}
