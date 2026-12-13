## 0.1.0

- Fixes the package not compiling on current Flutter versions
  (`ThemeData.toggleableActiveColor` was removed).
- Adds support for `RadioGroup`, with arrow-key navigation and better screen
  reader support. `groupValue` and `onChanged` still work, and are now optional.
- Adds `enabled`, to disable a single button of a group.
- Uses Material 3 default colors, and a `RadioTheme` above the button.
- Fixes a leak: the painter is now disposed with its button.
- **Breaking**: requires Flutter 3.47, and uses `package:material_ui` instead of
  `package:flutter/material.dart`. Apps that have not moved to `material_ui` yet
  should set the colors with `activeColor` or `fillColor`.

## 0.0.1

- Initial Open Source release.
