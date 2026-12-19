import 'package:flutter_test/flutter_test.dart';
import 'package:place_picker_google/src/utils/uuid.dart';

void main() {
  test('Uuid.generateV4 makes a version 4 UUID', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final first = Uuid().generateV4();
    expect(first, matches(pattern));
    expect(Uuid().generateV4(), isNot(first));
  });
}
