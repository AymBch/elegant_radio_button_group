import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Color _red = Color(0xFFFF0000);
const Color _green = Color(0xFF00FF00);

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  home: Scaffold(body: Center(child: child)),
);

Finder _button(int value) => find.byWidgetPredicate(
  (Widget w) => w is ElegantRadioButton<int> && w.value == value,
);

RadioButtonPainter _painter(WidgetTester tester, int value) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: _button(value),
                matching: find.byWidgetPredicate(
                  (Widget w) =>
                      w is CustomPaint && w.painter is RadioButtonPainter,
                ),
              ),
            )
            .painter!
        as RadioButtonPainter;

/// Two buttons under a [RadioGroup] that keeps the selection.
class _Group extends StatefulWidget {
  const _Group({this.toggleable = false, this.secondEnabled});

  final bool toggleable;
  final bool? secondEnabled;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  int? selected = 1;

  @override
  Widget build(BuildContext context) => RadioGroup<int>(
    groupValue: selected,
    onChanged: (int? value) => setState(() => selected = value),
    child: Row(
      children: <Widget>[
        ElegantRadioButton<int>(value: 1, toggleable: widget.toggleable),
        ElegantRadioButton<int>(value: 2, enabled: widget.secondEnabled),
      ],
    ),
  );
}

int? _selected(WidgetTester tester) =>
    tester.state<_GroupState>(find.byType(_Group)).selected;

void main() {
  group('with groupValue and onChanged', () {
    Widget button({int? groupValue, ValueChanged<int?>? onChanged}) => _app(
      ElegantRadioButton<int>(
        value: 1,
        groupValue: groupValue,
        onChanged: onChanged,
      ),
    );

    testWidgets('reports its value when tapped', (WidgetTester tester) async {
      final List<int?> changes = <int?>[];
      await tester.pumpWidget(button(groupValue: 2, onChanged: changes.add));
      await tester.tap(_button(1));
      expect(changes, <int?>[1]);
    });

    testWidgets('stays silent when already selected', (
      WidgetTester tester,
    ) async {
      final List<int?> changes = <int?>[];
      await tester.pumpWidget(button(groupValue: 1, onChanged: changes.add));
      await tester.tap(_button(1));
      expect(changes, isEmpty);
    });

    testWidgets('animates the ring when groupValue changes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(button(groupValue: 2, onChanged: (_) {}));
      expect(_painter(tester, 1).position.value, 0);

      await tester.pumpWidget(button(groupValue: 1, onChanged: (_) {}));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_painter(tester, 1).position.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_painter(tester, 1).position.value, 1);
    });

    testWidgets('is disabled without onChanged', (WidgetTester tester) async {
      await tester.pumpWidget(button(groupValue: 1));
      await tester.tap(_button(1));
      expect(tester.takeException(), isNull);
      final ColorScheme colors = Theme.of(tester.element(_button(1)))
          .colorScheme;
      expect(
        _painter(tester, 1).activeColor,
        colors.onSurface.withValues(alpha: 0.38),
      );
    });

    testWidgets('rejects enabled without a way to change', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(const ElegantRadioButton<int>(value: 1, enabled: true)),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });

  group('under a RadioGroup', () {
    testWidgets('selects on tap', (WidgetTester tester) async {
      await tester.pumpWidget(_app(const _Group()));
      await tester.tap(_button(2));
      await tester.pumpAndSettle();
      expect(_selected(tester), 2);
      expect(_painter(tester, 1).position.value, 0);
      expect(_painter(tester, 2).position.value, 1);
    });

    testWidgets('clears the selection when toggleable', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(const _Group(toggleable: true)));
      await tester.tap(_button(1));
      await tester.pumpAndSettle();
      expect(_selected(tester), isNull);
    });

    testWidgets('can disable a single button', (WidgetTester tester) async {
      await tester.pumpWidget(_app(const _Group(secondEnabled: false)));
      await tester.tap(_button(2));
      expect(_selected(tester), 1);
    });

    testWidgets('moves the selection with the arrow keys', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(const _Group()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_selected(tester), 2);
    });

    testWidgets('is announced as a checked radio button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(const _Group()));
      expect(
        tester.getSemantics(_button(1)),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(tester.getSemantics(_button(2)), isSemantics(isChecked: false));
    });
  });

  group('colors', () {
    Widget button({Color? activeColor, WidgetStateProperty<Color?>? fill}) =>
        ElegantRadioButton<int>(
          value: 1,
          groupValue: 1,
          onChanged: (_) {},
          activeColor: activeColor,
          fillColor: fill,
        );

    for (final bool material3 in <bool>[true, false]) {
      testWidgets('default to the color scheme (Material 3: $material3)', (
        WidgetTester tester,
      ) async {
        final ThemeData theme = ThemeData(useMaterial3: material3);
        await tester.pumpWidget(_app(button(), theme: theme));
        final RadioButtonPainter painter = _painter(tester, 1);
        final ColorScheme colors = theme.colorScheme;
        expect(
          painter.activeColor,
          material3 ? colors.primary : colors.secondary,
        );
        expect(
          painter.inactiveColor,
          material3 ? colors.onSurfaceVariant : theme.unselectedWidgetColor,
        );
      });
    }

    testWidgets('come from a local RadioTheme', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          RadioTheme(
            data: const RadioThemeData(fillColor: WidgetStatePropertyAll(_red)),
            child: button(),
          ),
        ),
      );
      expect(_painter(tester, 1).activeColor, _red);
    });

    testWidgets('prefer fillColor over activeColor', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(button(activeColor: _red)));
      expect(_painter(tester, 1).activeColor, _red);
      await tester.pumpWidget(
        _app(
          button(activeColor: _red, fill: const WidgetStatePropertyAll(_green)),
        ),
      );
      expect(_painter(tester, 1).activeColor, _green);
    });
  });

  testWidgets('draws a dot, and a ring only when selected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(const _Group()));
    expect(
      tester.renderObject(_button(1)),
      paints
        ..circle(radius: 6.2, style: PaintingStyle.fill)
        ..circle(radius: 10, style: PaintingStyle.stroke, strokeWidth: 2),
    );
    expect(
      tester.renderObject(_button(2)),
      paintsExactlyCountTimes(#drawCircle, 1),
    );
  });

  testWidgets('sizes itself from tap target and density', (
    WidgetTester tester,
  ) async {
    Future<Size> sizeOf(MaterialTapTargetSize target, VisualDensity d) async {
      await tester.pumpWidget(
        _app(
          ElegantRadioButton<int>(
            value: 1,
            materialTapTargetSize: target,
            visualDensity: d,
          ),
        ),
      );
      return tester.getSize(_button(1));
    }

    expect(
      await sizeOf(MaterialTapTargetSize.padded, VisualDensity.standard),
      const Size.square(48),
    );
    expect(
      await sizeOf(MaterialTapTargetSize.shrinkWrap, VisualDensity.compact),
      const Size.square(32),
    );
  });
}
