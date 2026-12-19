// The picker is built on material_ui. These pin down which theme it sees in
// apps on either Material library, and the workaround the README gives apps
// still on flutter/material.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:place_picker_google/place_picker_google.dart';

const _ink = Color(0xFF123456);

const _selectedPlace = SelectedPlace(
  onTap: null,
  locationName: 'Home',
  selectedPlaceConfig: SelectedPlaceConfig(),
);

/// The colour the place name was drawn in, which comes from the theme.
Color? _nameColor(WidgetTester tester) =>
    tester.widget<Text>(find.text('Home')).style?.color;

void main() {
  testWidgets('uses the theme of an app on material_ui', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: const ColorScheme.light(onSurface: _ink)),
        home: const Material(child: _selectedPlace),
      ),
    );

    expect(_nameColor(tester), _ink);
  });

  testWidgets('does not see the theme of an app still on flutter/material', (
    tester,
  ) async {
    // The two libraries keep separate themes. If Flutter ever joins them,
    // this fails, and the README's workaround can go.
    await tester.pumpWidget(
      legacy.MaterialApp(
        theme: legacy.ThemeData(
          colorScheme: const legacy.ColorScheme.light(onSurface: _ink),
        ),
        home: const legacy.Material(child: _selectedPlace),
      ),
    );

    expect(_nameColor(tester), isNot(_ink));
  });

  testWidgets(
    'an app still on flutter/material styles it with a material_ui Theme',
    (tester) async {
      await tester.pumpWidget(
        legacy.MaterialApp(
          home: Theme(
            data: ThemeData(
              colorScheme: const ColorScheme.light(onSurface: _ink),
            ),
            child: const Material(child: _selectedPlace),
          ),
        ),
      );

      expect(_nameColor(tester), _ink);
    },
  );
}
