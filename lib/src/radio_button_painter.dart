import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import 'elegant_radio_style.dart';

/// Paints an elegant radio button: a solid dot that is always visible, and a
/// ring that grows around it as the button becomes selected.
class RadioButtonPainter extends ToggleablePainter {
  /// The shape to paint.
  ElegantRadioStyle get style => _style;
  ElegantRadioStyle _style = ElegantRadioStyle.standard;
  set style(ElegantRadioStyle value) {
    if (value == _style) {
      return;
    }
    _style = value;
    notifyListeners();
  }

  /// The color of the check mark or icon in the dot.
  Color get markColor => _markColor;
  Color _markColor = const Color(0xFFFFFFFF);
  set markColor(Color value) {
    if (value == _markColor) {
      return;
    }
    _markColor = value;
    notifyListeners();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    paintRadialReaction(canvas: canvas, origin: center);

    // Curves like Curves.easeOutBack go past 0 and 1. The ring may overshoot,
    // colors and marks may not.
    final double growth = math.max(0, position.value);
    final double progress = growth.clamp(0, 1);
    final Color color = Color.lerp(inactiveColor, activeColor, progress)!;

    canvas.drawCircle(center, style.dotRadius, Paint()..color = color);
    if (progress == 0) {
      return;
    }
    if (style.ringWidth > 0) {
      canvas.drawCircle(
        center,
        style.ringRadius * growth,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = style.ringWidth,
      );
    }
    if (style.showCheck) {
      _paintCheck(canvas, center, progress);
    } else if (style.icon case final IconData icon) {
      _paintIcon(canvas, center, progress, icon);
    }
  }

  void _paintCheck(Canvas canvas, Offset center, double progress) {
    final double r = style.dotRadius;
    final Path check = Path()
      ..moveTo(center.dx - r * 0.45, center.dy + r * 0.02)
      ..lineTo(center.dx - r * 0.12, center.dy + r * 0.36)
      ..lineTo(center.dx + r * 0.48, center.dy - r * 0.32);
    final PathMetric metric = check.computeMetrics().single;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = markColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.24
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintIcon(
    Canvas canvas,
    Offset center,
    double progress,
    IconData icon,
  ) {
    final TextPainter text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          color: markColor,
          fontSize: style.dotRadius * 1.5,
          fontFamily: icon.fontFamily,
          fontFamilyFallback: icon.fontFamilyFallback,
          package: icon.fontPackage,
          height: 1,
        ),
      ),
    )..layout();
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(progress);
    text.paint(canvas, -text.size.center(Offset.zero));
    canvas.restore();
    text.dispose();
  }
}
