import 'package:flutter/material.dart';

/// Geometric rounded-stroke racing speed digits matching the reference TFT.
class SiteSpeedPainter extends CustomPainter {
  const SiteSpeedPainter({required this.speed, this.warning = false});

  final int speed;
  final bool warning;

  static const double _digitWidth = 91;
  static const double _digitHeight = 82;
  static const double _strokeWidth = 12;
  static const double _cornerRadius = 22;
  static const double _skewX = -0.158384; // -tan(9 deg)
  static const double _cellPitch = 121.5;
  static const double _firstCenterX = 57.5;
  static const double _centerY = 47;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 96);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 360, 96));
    final value = speed.clamp(0, 999);
    final digits = value.toString().padLeft(3, '0');
    for (var i = 0; i < 3; i++) {
      final dim = (i == 0 && value < 100) || (i == 1 && value < 10);
      final color = dim
          ? const Color(0xFF515153)
          : warning
          ? const Color(0xFFFF2028)
          : Colors.white;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.save();
      canvas.translate(_firstCenterX + i * _cellPitch, _centerY);
      canvas.skew(_skewX, 0);
      canvas.translate(-_digitWidth / 2, -_digitHeight / 2);
      _drawDigit(canvas, int.parse(digits[i]), paint);
      canvas.restore();
    }
    canvas.restore();
  }

  void _drawDigit(Canvas canvas, int digit, Paint paint) {
    const w = _digitWidth;
    const h = _digitHeight;
    const r = _cornerRadius;
    const midY = h / 2;

    if (digit == 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, w, h),
          const Radius.circular(r),
        ),
        paint,
      );
      return;
    }

    final path = Path();
    switch (digit) {
      case 1:
        path
          ..moveTo(36, 15)
          ..lineTo(57, 0)
          ..lineTo(57, h);
      case 2:
        path
          ..moveTo(4, 18)
          ..quadraticBezierTo(4, 0, r + 4, 0)
          ..lineTo(w - r, 0)
          ..quadraticBezierTo(w, 0, w, 20)
          ..lineTo(w, 22)
          ..quadraticBezierTo(w, midY, w - r, midY)
          ..lineTo(r + 2, midY)
          ..quadraticBezierTo(2, midY, 2, 62)
          ..lineTo(2, h)
          ..lineTo(w, h);
      case 3:
        path
          ..moveTo(4, 14)
          ..quadraticBezierTo(6, 0, r + 4, 0)
          ..lineTo(w - r, 0)
          ..quadraticBezierTo(w, 0, w, 20)
          ..quadraticBezierTo(w, midY, w - r, midY)
          ..lineTo(30, midY)
          ..moveTo(w - r, midY)
          ..quadraticBezierTo(w, midY, w, 62)
          ..quadraticBezierTo(w, h, w - r, h)
          ..lineTo(r + 4, h)
          ..quadraticBezierTo(6, h, 4, h - 14);
      case 4:
        path
          ..moveTo(68, h)
          ..lineTo(68, 0)
          ..lineTo(3, 54)
          ..lineTo(w, 54);
      case 5:
        path
          ..moveTo(w - 2, 0)
          ..lineTo(6, 0)
          ..lineTo(6, midY - 1)
          ..lineTo(w - r, midY - 1)
          ..quadraticBezierTo(w, midY - 1, w, 61)
          ..quadraticBezierTo(w, h, w - r, h)
          ..lineTo(r + 2, h)
          ..quadraticBezierTo(6, h, 4, h - 14);
      case 6:
        path
          ..moveTo(w - 5, 12)
          ..quadraticBezierTo(w - 9, 0, w - r - 4, 0)
          ..lineTo(r + 2, 0)
          ..quadraticBezierTo(2, 0, 2, r)
          ..lineTo(2, h - r)
          ..quadraticBezierTo(2, h, r + 2, h)
          ..lineTo(w - r, h)
          ..quadraticBezierTo(w, h, w, 61)
          ..quadraticBezierTo(w, midY - 1, w - r, midY - 1)
          ..lineTo(2, midY - 1);
      case 7:
        path
          ..moveTo(4, 0)
          ..lineTo(w - 1, 0)
          ..lineTo(35, h);
      case 8:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2, 0, w - 4, midY),
            const Radius.circular(19),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, midY, w, h - midY),
            const Radius.circular(19),
          ),
          paint,
        );
        return;
      case 9:
        path
          ..moveTo(6, h - 12)
          ..quadraticBezierTo(10, h, r + 4, h)
          ..lineTo(w - r, h)
          ..quadraticBezierTo(w, h, w, h - r)
          ..lineTo(w, r)
          ..quadraticBezierTo(w, 0, w - r, 0)
          ..lineTo(r, 0)
          ..quadraticBezierTo(2, 0, 2, 21)
          ..quadraticBezierTo(2, midY + 1, r, midY + 1)
          ..lineTo(w, midY + 1);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SiteSpeedPainter oldDelegate) =>
      oldDelegate.speed != speed || oldDelegate.warning != warning;
}
