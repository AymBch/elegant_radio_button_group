// Apps that have not moved to package:material_ui yet still build with the
// Material library inside the Flutter SDK. The button has to work there too.
// ignore_for_file: deprecated_member_use
import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('works inside a package:flutter/material.dart app', (
    WidgetTester tester,
  ) async {
    final List<int?> changes = <int?>[];
    await tester.pumpWidget(
      legacy.MaterialApp(
        home: legacy.Scaffold(
          body: ElegantRadioButton<int>(value: 1, onChanged: changes.add),
        ),
      ),
    );
    await tester.tap(find.byType(ElegantRadioButton<int>));
    expect(changes, <int?>[1]);
    expect(tester.takeException(), isNull);
  });
}
