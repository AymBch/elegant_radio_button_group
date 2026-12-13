import 'package:flutter/widgets.dart';

/// The shape and animation of an elegant radio button.
///
/// Start from one of the presets, [standard], [check] or [bouncy], or set the
/// values yourself:
///
/// ```dart
/// ElegantRadioButton<int>(
///   value: 1,
///   style: ElegantRadioStyle(dotRadius: 9, ringRadius: 13, icon: Icons.star),
/// )
/// ```
///
/// Colors are not part of the style. Set them on the button.
@immutable
class ElegantRadioStyle {
  /// Creates a style.
  const ElegantRadioStyle({
    this.dotRadius = 6.2,
    this.ringRadius = 10,
    this.ringWidth = 2,
    this.showCheck = false,
    this.icon,
    this.duration = const Duration(milliseconds: 200),
    this.curve = Curves.easeIn,
  }) : assert(dotRadius >= 0),
       assert(ringRadius >= 0),
       assert(ringWidth >= 0),
       assert(!showCheck || icon == null, 'Use showCheck or icon, not both.');

  /// A dot, with a ring that grows around it.
  static const ElegantRadioStyle standard = ElegantRadioStyle();

  /// A larger dot, with a check mark that draws itself.
  static const ElegantRadioStyle check = ElegantRadioStyle(
    dotRadius: 8,
    ringRadius: 12,
    showCheck: true,
  );

  /// A ring that grows a little too far, then settles.
  static const ElegantRadioStyle bouncy = ElegantRadioStyle(
    duration: Duration(milliseconds: 400),
    curve: Curves.easeOutBack,
  );

  /// The radius of the dot.
  final double dotRadius;

  /// The radius of the ring, measured to the middle of its line.
  final double ringRadius;

  /// The width of the ring's line. Use 0 for no ring.
  final double ringWidth;

  /// Whether a check mark is drawn in the dot when the button is selected.
  final bool showCheck;

  /// An icon shown in the dot when the button is selected.
  final IconData? icon;

  /// How long it takes to select or unselect the button.
  final Duration duration;

  /// The curve of the animation when the button is selected.
  ///
  /// It runs backwards when the button is unselected.
  final Curve curve;
}
