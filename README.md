# elegant_radio_button_group

A radio button for Flutter: a solid dot, with a ring that grows around it when
it is selected.

![Selecting different plans with elegant radio buttons](https://raw.githubusercontent.com/AymBch/elegant_radio_button_group/master/doc/demo.gif)

- Works with Flutter's `RadioGroup`: one `onChanged` for the whole group,
  arrow-key navigation and screen reader support.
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

### Options

| Parameter | What it does |
| --- | --- |
| `activeColor` | Color when selected. |
| `fillColor` | Color for each state (selected, hovered, disabled...). Wins over `activeColor`. |
| `overlayColor`, `hoverColor`, `focusColor`, `splashRadius` | The splash around the button. |
| `toggleable` | Lets the user tap the selected button again to clear it. |
| `enabled` | Set to `false` to disable one button of a group. |
| `visualDensity`, `materialTapTargetSize` | Size of the tap target. |

[The example app](https://github.com/AymBch/elegant_radio_button_group/blob/master/example/lib/main.dart)
shows the buttons in a list where tapping the label also selects.

## Requirements

Flutter 3.47 or later. The package uses
[`material_ui`](https://pub.dev/packages/material_ui), the new home of Flutter's
Material library.

If your app still imports `package:flutter/material.dart`, the buttons work, but
they cannot read that library's theme. Set their colors with `activeColor` or
`fillColor`.
