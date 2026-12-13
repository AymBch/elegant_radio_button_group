import 'package:flutter/widgets.dart';

const double _kRingRadius = 10.0;
const double _kRingWidth = 2.0;
const double _kDotRadius = 6.2;

/// Paints an elegant radio button: a solid dot that is always visible, and a
/// ring that grows around it as the button becomes selected.
class RadioButtonPainter extends ToggleablePainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    paintRadialReaction(canvas: canvas, origin: center);

    final Color color = Color.lerp(inactiveColor, activeColor, position.value)!;
    canvas.drawCircle(center, _kDotRadius, Paint()..color = color);

    if (!position.isDismissed) {
      canvas.drawCircle(
        center,
        _kRingRadius * position.value,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _kRingWidth,
      );
    }
  }
}
