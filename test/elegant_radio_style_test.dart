import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _button(
  ElegantRadioStyle style, {
  bool selected = true,
  Color color = Colors.black,
}) => MaterialApp(
  home: Center(
    child: ElegantRadioButton<int>(
      value: 1,
      groupValue: selected ? 1 : null,
      onChanged: (_) {},
      activeColor: color,
      style: style,
    ),
  ),
);

void main() {
  final Finder button = find.byType(ElegantRadioButton<int>);

  testWidgets('uses the sizes of the style', (WidgetTester tester) async {
    await tester.pumpWidget(
      _button(
        const ElegantRadioStyle(dotRadius: 9, ringRadius: 14, ringWidth: 3),
      ),
    );
    expect(
      tester.renderObject(button),
      paints
        ..circle(radius: 9)
        ..circle(radius: 14, strokeWidth: 3),
    );
  });

  testWidgets('draws no ring when its width is 0', (WidgetTester tester) async {
    await tester.pumpWidget(_button(const ElegantRadioStyle(ringWidth: 0)));
    expect(
      tester.renderObject(button),
      paintsExactlyCountTimes(#drawCircle, 1),
    );
  });

  testWidgets('takes the duration of the style', (WidgetTester tester) async {
    const ElegantRadioStyle slow = ElegantRadioStyle(
      duration: Duration(seconds: 1),
    );
    await tester.pumpWidget(_button(slow, selected: false));
    await tester.pumpWidget(_button(slow));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('bouncy overshoots and settles, both ways', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_button(ElegantRadioStyle.bouncy, selected: false));
    await tester.pumpWidget(_button(ElegantRadioStyle.bouncy));
    await tester.pump(const Duration(milliseconds: 240));
    final RadioButtonPainter painter =
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: button,
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as RadioButtonPainter;
    expect(painter.position.value, greaterThan(1));
    await tester.pumpAndSettle();
    expect(
      tester.renderObject(button),
      paints
        ..circle()
        ..circle(radius: 10),
    );

    await tester.pumpWidget(_button(ElegantRadioStyle.bouncy, selected: false));
    await tester.pumpAndSettle(const Duration(milliseconds: 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws the check mark only when selected, in contrast', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_button(ElegantRadioStyle.check, selected: false));
    expect(tester.renderObject(button), isNot(paints..path()));

    await tester.pumpWidget(_button(ElegantRadioStyle.check));
    await tester.pumpAndSettle();
    expect(tester.renderObject(button), paints..path(color: Colors.white));

    await tester.pumpWidget(
      _button(ElegantRadioStyle.check, color: Colors.yellow),
    );
    expect(tester.renderObject(button), paints..path(color: Colors.black));
  });

  testWidgets('draws the icon only when selected', (WidgetTester tester) async {
    const ElegantRadioStyle star = ElegantRadioStyle(icon: Icons.star);
    await tester.pumpWidget(_button(star, selected: false));
    expect(tester.renderObject(button), isNot(paints..paragraph()));
    await tester.pumpWidget(_button(star));
    await tester.pumpAndSettle();
    expect(tester.renderObject(button), paints..paragraph());
  });

  test('rejects a check mark together with an icon', () {
    expect(
      () => ElegantRadioStyle(showCheck: true, icon: Icons.star),
      throwsAssertionError,
    );
  });
}
