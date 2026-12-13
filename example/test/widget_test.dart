import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tapping a button or its label selects the plan', (
    WidgetTester tester,
  ) async {
    Plan? selected() => tester
        .widget<RadioGroup<Plan>>(find.byType(RadioGroup<Plan>))
        .groupValue;

    await tester.pumpWidget(const MyApp());
    expect(selected(), Plan.free);

    await tester.tap(find.byType(ElegantRadioButton<Plan>).at(1));
    await tester.pumpAndSettle();
    expect(selected(), Plan.pro);

    await tester.tap(find.text('Team (its own color)'));
    await tester.pumpAndSettle();
    expect(selected(), Plan.team);

    await tester.tap(find.text('Enterprise (disabled)'));
    expect(selected(), Plan.team);
  });
}
