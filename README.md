# elegant_radio_button_group

A radio button for Flutter: a solid dot, with a ring that grows around it when
it is selected.

![Selecting plans and styles with elegant radio buttons](https://raw.githubusercontent.com/AymBch/elegant_radio_button_group/master/doc/demo.gif)

- Works with Flutter's `RadioGroup`: one `onChanged` for the whole group,
  arrow-key navigation and screen reader support.
- Comes with a list tile, where tapping the label also selects.
- Change the sizes and the animation, or add a check mark or icon.
- Takes its colors from your `ThemeData` and `RadioTheme`, in Material 3 and
  Material 2.
- Runs on Android, iOS, web, macOS, Windows and Linux.

## Usage

```sh
flutter pub add elegant_radio_button_group
```

Put the buttons under a `RadioGroup` of the same type:

```dart
import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';

RadioGroup<int>(
  groupValue: selected,
  onChanged: (int? value) => setState(() => selected = value),
  child: const Column(
    children: <Widget>[
      ElegantRadioButton<int>(value: 1),
      ElegantRadioButton<int>(value: 2),
      ElegantRadioButton<int>(value: 3, enabled: false),
    ],
  ),
)
```

Or give each button the selection yourself:

```dart
ElegantRadioButton<int>(
  value: 1,
  groupValue: selected,
  onChanged: (int? value) => setState(() => selected = value),
)
```

### With a label

`ElegantRadioListTile` puts the button in a list row. Tapping anywhere on the
row selects it:

```dart
RadioGroup<int>(
  groupValue: selected,
  onChanged: (int? value) => setState(() => selected = value),
  child: const Column(
    children: <Widget>[
      ElegantRadioListTile<int>(value: 1, title: Text('One')),
      ElegantRadioListTile<int>(value: 2, title: Text('Two')),
    ],
  ),
)
```

### Styles

Pass a `style` to the button or the list tile. Use a preset:

| Preset | Look |
| --- | --- |
| `ElegantRadioStyle.standard` | A dot with a ring. The default. |
| `ElegantRadioStyle.check` | A larger dot, with a check mark that draws itself. |
| `ElegantRadioStyle.bouncy` | A ring that grows a little too far, then settles. |

Or make your own:

```dart
const ElegantRadioButton<int>(
  value: 1,
  style: ElegantRadioStyle(
    dotRadius: 9,
    ringRadius: 13,
    ringWidth: 2,
    icon: Icons.favorite,
    duration: Duration(milliseconds: 300),
    curve: Curves.easeOutBack,
  ),
)
```

The check mark or icon is black or white, whichever reads better on the dot.

### Options

| Parameter | What it does |
| --- | --- |
| `style` | Sizes, animation, and check mark or icon. |
| `activeColor` | Color when selected. |
| `fillColor` | Color for each state (selected, hovered, disabled...). Wins over `activeColor`. |
| `overlayColor`, `hoverColor`, `focusColor`, `splashRadius` | The splash around the button. |
| `toggleable` | Lets the user tap the selected button again to clear it. |
| `enabled` | Set to `false` to disable one button of a group. |
| `visualDensity`, `materialTapTargetSize` | Size of the tap target. |

These are the options of `ElegantRadioButton`. See
[the example app](https://github.com/AymBch/elegant_radio_button_group/blob/master/example/lib/main.dart)
for everything together.

## Requirements

Flutter 3.47 or later. The package uses
[`material_ui`](https://pub.dev/packages/material_ui), the new home of Flutter's
Material library.

If your app still imports `package:flutter/material.dart`, the buttons work, but
they cannot read that library's theme. Set their colors with `activeColor` or
`fillColor`. `ElegantRadioListTile` needs `material_ui`'s `Material` above it, so use
the plain button in those apps.
