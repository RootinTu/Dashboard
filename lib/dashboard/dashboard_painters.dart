import 'package:flutter/material.dart';

const apexCyan = Color(0xFF45DDF0);
const apexRed = Color(0xFFFF2336);
const apexGreen = Color(0xFF9AFF45);

class ClusterSurfacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.22, -0.18),
          radius: 1.3,
          colors: [Color(0xFF111719), Color(0xFF060A0B), Color(0xFF020404)],
          stops: [0, 0.62, 1],
        ).createShader(bounds),
    );

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.035),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.22),
          ],
          stops: const [0, 0.36, 1],
        ).createShader(bounds),
    );

    final scan = Paint()..color = Colors.white.withValues(alpha: 0.012);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 0.5), scan);
    }
  }

  @override
  bool shouldRepaint(ClusterSurfacePainter oldDelegate) => false;
}

class LinearTachometerPainter extends CustomPainter {
  const LinearTachometerPainter({
    required this.rpm,
    required this.numberStyle,
    required this.captionStyle,
    required this.captionNumberStyle,
  });

  final double rpm;
  final TextStyle numberStyle;
  final TextStyle captionStyle;
  final TextStyle captionNumberStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final plate = Path()
      ..moveTo(16, 0)
      ..lineTo(size.width - 16, 0)
      ..lineTo(size.width, 30)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, 30)
      ..close();
    canvas.drawPath(plate, Paint()..color = const Color(0x4D151B1D));
    canvas.drawPath(
      plate,
      Paint()
        ..color = const Color(0xFF1C2527)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    const left = 18.0;
    final right = size.width - 18;
    const lineY = 44.0;
    final trackWidth = right - left;
    final progress = (rpm / 16).clamp(0.0, 1.0);
    final activeX = left + trackWidth * progress;

    final base = Path()
      ..moveTo(0, size.height)
      ..lineTo(left, lineY)
      ..lineTo(right, lineY);
    canvas.drawPath(
      base,
      Paint()
        ..color = const Color(0xFF3A4346)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    for (var i = 0; i <= 32; i++) {
      final x = left + trackWidth * i / 32;
      final major = i.isEven;
      final redline = i >= 24;
      canvas.drawLine(
        Offset(x, lineY - (major ? 5 : 3)),
        Offset(x - 2, lineY),
        Paint()
          ..color = redline
              ? apexRed.withValues(alpha: major ? 0.9 : 0.55)
              : Colors.white.withValues(alpha: major ? 0.55 : 0.28)
          ..strokeWidth = major ? 1 : 0.7,
      );
    }

    final redlineStart = left + trackWidth * 0.75;
    canvas.drawLine(
      Offset(redlineStart, lineY + 1),
      Offset(right, lineY + 1),
      Paint()
        ..color = apexRed.withValues(alpha: 0.52)
        ..strokeWidth = 2,
    );

    final active = Path()
      ..moveTo(0, size.height)
      ..lineTo(left, lineY)
      ..lineTo(activeX, lineY);
    canvas.drawPath(
      active,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x0037E4FA), apexCyan, Colors.white],
          stops: [0, 0.88, 1],
        ).createShader(Rect.fromLTWH(0, lineY - 4, activeX, 8))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(
      Offset(activeX, lineY),
      4,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var value = 0; value <= 16; value += 2) {
      final x = left + trackWidth * value / 16;
      textPainter.text = TextSpan(
        text: '$value',
        style: numberStyle.copyWith(
          color: value >= 12 ? apexRed : Colors.white,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, 15));
    }

    textPainter.text = TextSpan(
      children: [
        TextSpan(text: 'x', style: captionStyle),
        TextSpan(text: '1000', style: captionNumberStyle),
        TextSpan(text: ' rpm', style: captionStyle),
      ],
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(right - textPainter.width, lineY + 6));
  }

  @override
  bool shouldRepaint(LinearTachometerPainter oldDelegate) {
    return oldDelegate.rpm != rpm;
  }
}

class DataRailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(14, 0)
      ..lineTo(size.width - 14, 0)
      ..lineTo(size.width, 13)
      ..lineTo(size.width, size.height - 13)
      ..lineTo(size.width - 14, size.height)
      ..lineTo(14, size.height)
      ..lineTo(0, size.height - 13)
      ..lineTo(0, 13)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0x78101718));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF263033)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    for (final x in [162.0, 337.0]) {
      canvas.drawLine(
        Offset(x, 12),
        Offset(x, size.height - 12),
        Paint()
          ..color = const Color(0xFF273033)
          ..strokeWidth = 0.8,
      );
    }
  }

  @override
  bool shouldRepaint(DataRailPainter oldDelegate) => false;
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
          ? (redAtEnd && i >= count - 2 ? apexRed : apexCyan)
          : const Color(0xFF30383A);
      canvas.drawPath(path, Paint()..color = color);
    }

    if (redAtEnd) {
      final x = size.width - segmentWidth;
      canvas.drawLine(
        Offset(x, size.height + 1),
        Offset(size.width, size.height + 1),
        Paint()
          ..color = apexRed
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(SegmentedGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.redAtEnd != redAtEnd;
  }
}
