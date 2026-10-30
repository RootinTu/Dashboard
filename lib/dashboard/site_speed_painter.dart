import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'reference_digits.dart';

/// Continuous skewed zero outlines matching the SVG, with live numeric values.
class SiteSpeedPainter extends CustomPainter {
  const SiteSpeedPainter({required this.speed, this.warning = false});

  final int speed;
  final bool warning;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 96);
    final value = speed.clamp(0, 999);
    final digits = value.toString().padLeft(3, '0');
    for (var i = 0; i < 3; i++) {
      final dim = (i == 0 && value < 100) || (i == 1 && value < 10);
      final color = dim
          ? const Color(0xFF515153)
          : warning
          ? const Color(0xFFFF2028)
          : Colors.white;
      if (digits[i] == '0') {
        canvas.save();
        // Convert the SVG's absolute skew into this readout's local origin.
        canvas.translate(-18, -134);
        final skew = Matrix4.identity()
          ..setEntry(0, 1, -math.tan(9 * math.pi / 180));
        canvas.transform(skew.storage);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(61 + i * 120, 140, 96, 84),
            const Radius.circular(23),
          ),
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 11,
        );
        canvas.restore();
      } else {
        // The existing outlined digit grid preserves the live speed display.
        paintReferenceDigit(
          canvas,
          int.parse(digits[i]),
          Offset(i * 120 + 3, .5),
          94,
          color: color,
          squeeze: .75,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SiteSpeedPainter oldDelegate) =>
      oldDelegate.speed != speed || oldDelegate.warning != warning;
}
