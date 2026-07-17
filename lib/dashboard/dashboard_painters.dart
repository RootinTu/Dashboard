import 'package:flutter/material.dart';

const referenceCyan = Color(0xFF87F8FF);
const referenceCyanSoft = Color(0xFF72EAF3);
const referenceWhite = Color(0xFFE9FFFF);
const referenceGreen = Color(0xFF31FF49);
const referenceYellow = Color(0xFFE9F641);
const referenceOrange = Color(0xFFFFB33D);
const referenceRed = Color(0xFFFF5E45);

class ClusterSurfacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF383939), Color(0xFF262829), Color(0xFF3F4245)],
          stops: [0, .5, 1],
        ).createShader(bounds),
    );

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.12, -.12),
          radius: 1.15,
          colors: [
            Colors.white.withValues(alpha: .075),
            Colors.transparent,
            Colors.black.withValues(alpha: .32),
          ],
          stops: const [0, .55, 1],
        ).createShader(bounds),
    );

    final texture = Paint()
      ..color = Colors.black.withValues(alpha: .07)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 12) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        texture,
      );
    }

    final fine = Paint()
      ..color = Colors.white.withValues(alpha: .02)
      ..strokeWidth = .8;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, 0), Offset(x + 85, size.height), fine);
    }
  }

  @override
  bool shouldRepaint(ClusterSurfacePainter oldDelegate) => false;
}

class GearPanelPainter extends CustomPainter {
  const GearPanelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Path()
      ..moveTo(0, 0)
      ..lineTo(70, 0)
      ..lineTo(92, 42)
      ..lineTo(92, 80)
      ..lineTo(54, 66)
      ..lineTo(0, 66)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            referenceGreen.withValues(alpha: 0),
            referenceCyan.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );

    final line = Paint()
      ..color = referenceCyan.withValues(alpha: .52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.square;

    final frame = Path()
      ..moveTo(92, 42)
      ..lineTo(92, 80)
      ..lineTo(54, 66)
      ..lineTo(0, 66);
    canvas.drawPath(frame, line);

    canvas.drawPath(
      frame,
      Paint()
        ..color = referenceCyan.withValues(alpha: .22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }

  @override
  bool shouldRepaint(GearPanelPainter oldDelegate) => false;
}

class ReferenceTachometerPainter extends CustomPainter {
  const ReferenceTachometerPainter({
    required this.rpm,
    required this.numberStyle,
    required this.captionStyle,
  });

  final double rpm;
  final TextStyle numberStyle;
  final TextStyle captionStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final top = _railPath(size, yOffset: 0);
    final bottom = _railPath(size, yOffset: 20);
    final redTop = _railPath(size, yOffset: 0, fromValue: 10);

    final band = _railBand(size);
    canvas.drawPath(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            referenceCyan.withValues(alpha: .1),
            referenceCyan.withValues(alpha: .035),
            Colors.transparent,
          ],
        ).createShader(Offset.zero & size),
    );

    final lowerGuide = _lowerGuidePath(size);
    final lowerBand = _lowerBandPath(size);
    canvas.drawPath(
      lowerBand,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: .34),
            const Color(0xFF203F49).withValues(alpha: .62),
            const Color(0xFF3B7C88).withValues(alpha: .48),
          ],
          stops: const [0, .12, 1],
        ).createShader(Rect.fromLTWH(0, 66, size.width, 48)),
    );
    canvas.drawPath(lowerGuide, _glowPaint(referenceCyan, 6, alpha: .13));
    canvas.drawPath(
      lowerGuide,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: .34),
            const Color(0xFF203F49).withValues(alpha: .62),
            const Color(0xFF3B7C88).withValues(alpha: .48),
          ],
          stops: const [0, .12, 1],
        ).createShader(Rect.fromLTWH(0, 90, size.width, 90))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.square,
    );

    canvas.drawPath(top, _glowPaint(referenceWhite, 8, alpha: .18));
    canvas.drawPath(bottom, _glowPaint(referenceWhite, 7, alpha: .14));

    canvas.drawPath(top, _linePaint(referenceWhite, 3.7));
    canvas.drawPath(bottom, _linePaint(referenceWhite, 3.2));

    canvas.drawPath(redTop, _linePaint(referenceRed, 4));

    for (final value in <int>[1, 3, 5, 7, 9, 11, 12, 14]) {
      final isRed = value >= 11;
      if (value <= 11) {
        if (value != 1) {
          _paintTopTickGap(canvas, size, value);
        }
        final tick = _tickForValue(size, value);
        canvas.drawLine(
          tick.$1,
          tick.$2,
          _linePaint(isRed ? referenceRed : referenceWhite, 2.2),
        );
      }

      final label = _labelOffsetForValue(size, value);
      _paintText(
        canvas,
        '$value',
        numberStyle.copyWith(color: isRed ? referenceRed : referenceWhite),
        label,
      );
    }

    _paintText(canvas, '*1000RPM', captionStyle, Offset(size.width - 112, 96));
  }

  Path _railPath(Size size, {required double yOffset, double fromValue = 0}) {
    if (fromValue < 3) {
      return Path()
        ..moveTo(0, 154 + yOffset)
        ..lineTo(106, 68 + yOffset)
        ..quadraticBezierTo(128, 45 + yOffset, 164, 45 + yOffset)
        ..lineTo(size.width - 4, 45 + yOffset);
    }

    final start = _pointForValue(size, fromValue, yOffset: yOffset);
    return Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(size.width - 4, 45 + yOffset);
  }

  Path _railBand(Size size) {
    return Path()
      ..moveTo(0, 156)
      ..lineTo(106, 70)
      ..quadraticBezierTo(128, 47, 164, 47)
      ..lineTo(size.width - 4, 47)
      ..lineTo(size.width - 4, 66)
      ..lineTo(166, 66)
      ..quadraticBezierTo(130, 66, 108, 87)
      ..lineTo(0, 151)
      ..close();
  }

  Path _lowerGuidePath(Size size) {
    return Path()
      ..moveTo(0, 199)
      ..lineTo(106, 122)
      ..quadraticBezierTo(128, 99, 164, 99)
      ..lineTo(size.width - 174, 99)
      ..lineTo(size.width - 154, 116)
      ..lineTo(size.width - 4, 116);
  }

  Path _lowerBandPath(Size size) {
    return Path()
      ..moveTo(0, 174)
      ..lineTo(106, 88)
      ..quadraticBezierTo(128, 66, 164, 66)
      ..lineTo(size.width, 66)
      ..lineTo(size.width, 111)
      ..lineTo(size.width - 154, 111)
      ..lineTo(size.width - 174, 94)
      ..lineTo(164, 94)
      ..quadraticBezierTo(128, 94, 106, 117)
      ..lineTo(0, 187)
      ..close();
  }

  Offset _pointForValue(Size size, double value, {required double yOffset}) {
    if (value <= 0) return Offset(0, 140 + yOffset);
    if (value <= 1) return Offset(58 * value, 96 + yOffset);

    const railStartX = 164.0;
    final railEndX = size.width - 28;
    final t = _tachometerProgress(value);
    return Offset(railStartX + (railEndX - railStartX) * t, 45 + yOffset);
  }

  double _tachometerProgress(double value) {
    if (value <= 3) return 0;
    if (value <= 9) return ((value - 3) / 6) * .50;
    if (value <= 11) return .50 + ((value - 9) / 2) * .20;
    if (value <= 12) return .70 + (value - 11) * .15;
    return .85 + ((value - 12) / 2) * .15;
  }

  (Offset, Offset) _tickForValue(Size size, int value) {
    if (value == 1) {
      return (const Offset(56, 109), const Offset(56, 129));
    }
    final x = _pointForValue(size, value.toDouble(), yOffset: 0).dx;
    return (Offset(x, 45), Offset(x, 65));
  }

  Offset _labelOffsetForValue(Size size, int value) {
    if (value == 1) return const Offset(48, 66);
    final x = _pointForValue(size, value.toDouble(), yOffset: 0).dx;
    if (value == 11) return Offset(x - 18, 15);
    if (value == 12) return Offset(x - 16, 15);
    if (value == 14) return Offset(x - 24, 15);
    return Offset(x - 12, 15);
  }

  Paint _linePaint(Color color, double width) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.square;
  }

  void _paintTopTickGap(Canvas canvas, Size size, int value) {
    final gapPaint = Paint()
      ..color = const Color(0xFF2D3031)
      ..style = PaintingStyle.stroke
      ..strokeWidth = value == 1 ? 5.4 : 5.8
      ..strokeCap = StrokeCap.butt;

    if (value == 1) {
      canvas.drawLine(
        const Offset(52.5, 98.8),
        const Offset(55.5, 96.4),
        gapPaint,
      );
      return;
    }

    final x = _pointForValue(size, value.toDouble(), yOffset: 0).dx;
    canvas.drawLine(Offset(x - 4.2, 45), Offset(x - 1.2, 45), gapPaint);
  }

  Paint _glowPaint(Color color, double width, {required double alpha}) {
    return Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
  }

  void _paintText(Canvas canvas, String text, TextStyle style, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(ReferenceTachometerPainter oldDelegate) {
    return oldDelegate.rpm != rpm;
  }
}

class ReferenceGaugePainter extends CustomPainter {
  const ReferenceGaugePainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..color = referenceCyan.withValues(alpha: .52)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square;
    final active = Paint()
      ..color = referenceWhite
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.square
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);

    canvas.drawLine(Offset.zero, Offset(size.width, 0), base);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width * value.clamp(0, 1), 0),
      active,
    );
  }

  @override
  bool shouldRepaint(ReferenceGaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

class BottomInfoPanelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final panel = Path()
      ..moveTo(6, 0)
      ..lineTo(size.width - 6, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 6)
      ..lineTo(size.width, size.height - 5)
      ..lineTo(0, size.height - 5)
      ..lineTo(0, 6)
      ..quadraticBezierTo(0, 0, 6, 0)
      ..close();

    canvas.drawPath(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xB5306570), Color(0x8A202C35)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      panel,
      Paint()
        ..color = referenceCyan.withValues(alpha: .36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.drawLine(
      const Offset(0, 1),
      Offset(size.width, 1),
      Paint()
        ..color = Colors.white.withValues(alpha: .12)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(BottomInfoPanelPainter oldDelegate) => false;
}

class SegmentedGaugePainter extends CustomPainter {
  const SegmentedGaugePainter({required this.value, this.redAtEnd = false});

  final double value;
  final bool redAtEnd;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 10;
    const gap = 2.5;
    final segmentWidth = (size.width - gap * (count - 1)) / count;
    final active = (value.clamp(0.0, 1.0) * count).round();

    for (var i = 0; i < count; i++) {
      final x = i * (segmentWidth + gap);
      final path = Path()
        ..moveTo(x + 3, 0)
        ..lineTo(x + segmentWidth, 0)
        ..lineTo(x + segmentWidth - 3, size.height)
        ..lineTo(x, size.height)
        ..close();
      final color = i < active
          ? (redAtEnd && i >= count - 2 ? referenceRed : referenceCyan)
          : const Color(0xFF30383A);
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(SegmentedGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.redAtEnd != redAtEnd;
  }
}
