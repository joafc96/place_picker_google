import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('Home screen shows the picker button', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Pick Delivery location'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
  });
}
