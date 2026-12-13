import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Three rows under a [RadioGroup] that keeps the selection.
class _Rows extends StatefulWidget {
  const _Rows({this.toggleable = false, this.secondEnabled});

  final bool toggleable;
  final bool? secondEnabled;

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  int? selected = 1;
  int changes = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: RadioGroup<int>(
        groupValue: selected,
        onChanged: (int? value) => setState(() {
          selected = value;
          changes++;
        }),
        child: Column(
          children: <Widget>[
            ElegantRadioListTile<int>(
              value: 1,
              title: const Text('One'),
              toggleable: widget.toggleable,
            ),
            ElegantRadioListTile<int>(
              value: 2,
              title: const Text('Two'),
              enabled: widget.secondEnabled,
            ),
            const ElegantRadioListTile<int>(value: 3, title: Text('Three')),
          ],
        ),
      ),
    ),
  );
}

void main() {
  _RowsState state(WidgetTester tester) => tester.state(find.byType(_Rows));

  testWidgets('selects once when the label or the button is tapped', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Rows());
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect((state(tester).selected, state(tester).changes), (2, 1));

    await tester.tap(find.byType(ElegantRadioButton<int>).last);
    await tester.pumpAndSettle();
    expect((state(tester).selected, state(tester).changes), (3, 2));

    await tester.tap(find.text('Three'));
    expect(state(tester).changes, 2);
  });

  testWidgets('clears the selection when toggleable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Rows(toggleable: true));
    await tester.tap(find.text('One'));
    expect(state(tester).selected, isNull);
  });

  testWidgets('arrow keys move between rows and skip a disabled one', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Rows(secondEnabled: false));
    await tester.tap(find.text('Two'));
    expect(state(tester).selected, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(state(tester).selected, 3);
  });

  testWidgets('is announced as one labelled radio button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Rows());
    expect(
      tester.getSemantics(find.text('One')),
      isSemantics(
        label: 'One',
        isInMutuallyExclusiveGroup: true,
        isChecked: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('works with groupValue and onChanged', (
    WidgetTester tester,
  ) async {
    final List<int?> changes = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ElegantRadioListTile<int>(
            value: 1,
            groupValue: 2,
            onChanged: changes.add,
            title: const Text('One'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('One'));
    await tester.tap(find.byType(ElegantRadioButton<int>));
    expect(changes, <int?>[1, 1]);
  });

  testWidgets('puts the button on the chosen side', (
    WidgetTester tester,
  ) async {
    Future<bool> buttonIsFirst(ListTileControlAffinity? affinity) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElegantRadioListTile<int>(
              value: 1,
              title: const Text('One'),
              controlAffinity: affinity,
            ),
          ),
        ),
      );
      return tester.getCenter(find.byType(ElegantRadioButton<int>)).dx <
          tester.getCenter(find.text('One')).dx;
    }

    expect(await buttonIsFirst(null), isTrue);
    expect(await buttonIsFirst(ListTileControlAffinity.trailing), isFalse);
  });
}
