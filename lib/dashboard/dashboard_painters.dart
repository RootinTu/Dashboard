import 'dart:math' as math;

import 'package:flutter/material.dart';

const clusterRed = Color(0xFFFF2028);
const clusterOrange = Color(0xFFFF9500);
const clusterGreen = Color(0xFF32E600);
const clusterMuted = Color(0xFFB0B0B4);

/// Vector reconstruction of the photographed TFT, in an 800 x 390 space.
/// This is a traced approximation, not an original manufacturer artwork.
class SupersportClusterPainter extends CustomPainter {
  const SupersportClusterPainter({
    required this.rpm,
    required this.coolantTempC,
  });

  final double rpm;
  final double coolantTempC;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 800, size.height / 390);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 800, 390));
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 800, 390),
      Paint()..color = Colors.black,
    );
    _ambientLines(canvas);
    _road(canvas);
    _tachometer(canvas);
    _temperature(canvas);
    _fuelPanel(canvas);
    _bottom(canvas);
    canvas.restore();
  }

  Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  void _ambientLines(Canvas canvas) {
    // Thin amber rules, with the glow below rather than a bright orange haze.
    for (final rule in <(double, double, double)>[
      (10, 37, 790),
      (84, 346, 749),
    ]) {
      final rect = Rect.fromLTRB(rule.$1, rule.$2, rule.$3, rule.$2 + 1);
      final shader = const LinearGradient(
        colors: [
          Colors.transparent,
          Color(0xFF493009),
          clusterOrange,
          Color(0xFF493009),
          Colors.transparent,
        ],
        stops: [0, .18, .51, .83, 1],
      ).createShader(rect);
      canvas.drawRect(
        Rect.fromLTRB(rule.$1, rule.$2, rule.$3, rule.$2 + 3),
        Paint()
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawRect(rect, Paint()..shader = shader);
    }
  }

  void _road(Canvas canvas) {
    // Photo crop (846,487)..(1846,974), reduced to the logical TFT space.
    final road = _polygon(const [
      Offset(0, 228),
      Offset(251, 228),
      Offset(490, 98),
      Offset(800, 98),
      Offset(800, 154),
      Offset(588, 154),
      Offset(328, 281),
      Offset(0, 281),
    ]);
    canvas.drawPath(road, Paint()..color = const Color(0xFF11171B));

    // Two fine lower rails leave a black separation, as in the reference.
    final lower = Path()
      ..moveTo(0, 280)
      ..lineTo(327, 280)
      ..lineTo(587, 153)
      ..lineTo(800, 153);
    canvas.drawPath(lower, _stroke(const Color(0xFF393A3C), 1.3));
    final lowerOutside = Path()
      ..moveTo(0, 285)
      ..lineTo(330, 285)
      ..lineTo(590, 158)
      ..lineTo(800, 158);
    canvas.drawPath(lowerOutside, _stroke(const Color(0xFF454548), 1.1));

    // The right-hand red wedge is a filled shape, not two oversized strokes.
    canvas.drawPath(
      _polygon(const [
        Offset(755, 100),
        Offset(800, 100),
        Offset(800, 154),
        Offset(793, 154),
      ]),
      Paint()..color = clusterRed,
    );
    canvas.drawLine(
      const Offset(751, 101),
      const Offset(789, 153),
      _stroke(Colors.black, 2.5),
    );
    canvas.drawLine(
      const Offset(490, 98),
      const Offset(800, 98),
      _stroke(clusterRed, 1.8),
    );
    _text(
      canvas,
      '× 1000 rpm',
      const Offset(687, 140),
      10,
      color: const Color(0xFFE1E0E3),
      italic: true,
    );
  }

  void _tachometer(Canvas canvas) {
    // All luminous segments follow their local direction. Partial segments
    // shorten their polygon along that direction; no horizontal clip masks.
    // The photographed rail has four broad diagonal cells, sitting just
    // above the road edge at the left and converging at the upper elbow.
    const start = Offset(276, 208);
    const elbow = Offset(490, 98);
    const end = Offset(754, 98);
    final safeRpm = rpm.isFinite ? rpm.clamp(0.0, 13.0) : 0.0;
    for (var i = 0; i < 4; i++) {
      final from = Offset.lerp(start, elbow, i / 4)!;
      final to = Offset.lerp(start, elbow, (i + 1) / 4)!;
      _rpmSegment(
        canvas,
        from,
        to,
        ((safeRpm / 10) * 4 - i).clamp(0.0, 1.0).toDouble(),
        Colors.white,
      );
    }
    for (var i = 0; i < 3; i++) {
      final from = Offset.lerp(elbow, end, i / 3)!;
      final to = Offset.lerp(elbow, end, (i + 1) / 3)!;
      _rpmSegment(
        canvas,
        from,
        to,
        (safeRpm - 10 - i).clamp(0.0, 1.0).toDouble(),
        clusterRed,
        redZone: true,
      );
    }

    const lowerTicks = <Offset>[
      Offset(10, 282),
      Offset(50, 282),
      Offset(120, 282),
      Offset(191, 282),
      Offset(261, 282),
      Offset(330, 282),
      Offset(389, 254),
      Offset(446, 227),
      Offset(501, 200),
      Offset(555, 174),
    ];
    for (var i = 0; i < lowerTicks.length; i++) {
      final p = lowerTicks[i];
      _text(
        canvas,
        '$i',
        Offset(p.dx - 7, p.dy + 5),
        15,
        color: const Color(0xFF67686B),
        italic: true,
      );
      if (i > 0) {
        canvas.drawLine(
          Offset(p.dx - 4, p.dy - 2.4),
          Offset(p.dx - .4, p.dy - .6),
          _stroke(clusterRed, 1.8),
        );
      }
    }
    for (var i = 10; i <= 13; i++) {
      final x = 552.0 + (i - 10) * 68;
      _text(
        canvas,
        '$i',
        Offset(x - 15, 80),
        16,
        color: clusterRed,
        italic: true,
      );
      canvas.drawLine(
        Offset(x, 100),
        Offset(x + 3, 104),
        _stroke(clusterRed, 1.5),
      );
    }
  }

  void _rpmSegment(
    Canvas canvas,
    Offset from,
    Offset to,
    double amount,
    Color activeColor, {
    bool redZone = false,
  }) {
    final delta = to - from;
    final direction = delta / delta.distance;
    final normal = Offset(-direction.dy, direction.dx);
    final a = from + direction * 1.8;
    final b = to - direction * 1.8;
    Path band(Offset stop, double halfWidth) => _polygon([
      a - normal * halfWidth,
      stop - normal * halfWidth,
      stop + normal * halfWidth,
      a + normal * halfWidth,
    ]);
    canvas.drawPath(band(b, redZone ? 3.1 : 4.0), Paint()..color = Colors.black);
    canvas.drawPath(
      band(b, redZone ? 3.1 : 4.0),
      _stroke(redZone ? const Color(0xFF9B1019) : const Color(0xFF454548), 1),
    );
    if (amount <= 0) return;
    final tip = Offset.lerp(a, b, amount)!;
    canvas.drawPath(
      band(tip, redZone ? 2.25 : 3.1),
      Paint()..color = activeColor,
    );
  }

  void _temperature(Canvas canvas) {
    canvas.drawPath(
      _polygon(const [
        Offset(548, 177),
        Offset(588, 154),
        Offset(800, 154),
        Offset(800, 164),
        Offset(621, 164),
        Offset(608, 177),
      ]),
      Paint()..color = const Color(0xFF383438),
    );
    final temperature = coolantTempC.isFinite ? coolantTempC : 0.0;
    final hotSegments = temperature <= 0
        ? 0
        : (1 + ((temperature - 60) / 15).ceil()).clamp(1, 8);
    for (var i = 0; i < 8; i++) {
      final x = 622.0 + i * 22;
      final segment = _polygon([
        Offset(x + 8, 156),
        Offset(x + 27, 156),
        Offset(x + 19, 161),
        Offset(x, 161),
      ]);
      canvas.drawPath(segment, Paint()..color = Colors.black);
      canvas.drawPath(
        segment,
        _stroke(
          i < hotSegments ? const Color(0xFFBA1727) : const Color(0xFF565155),
          1,
        ),
      );
    }
    final thermometer = _stroke(const Color(0xFFE2DFE2), 1.5);
    canvas.drawLine(
      const Offset(595, 158),
      const Offset(595, 169),
      thermometer,
    );
    canvas.drawCircle(const Offset(595, 171), 2.2, thermometer);
    for (var i = 0; i < 3; i++) {
      final y = 160.0 + i * 3;
      canvas.drawLine(Offset(598, y), Offset(601, y), thermometer);
    }
    for (var row = 0; row < 2; row++) {
      final y = 173.0 + row * 3;
      final wave = Path()..moveTo(585, y);
      for (var i = 0; i < 4; i++) {
        final x = 585.0 + i * 5;
        wave.cubicTo(x + 1.5, y + 2, x + 3.5, y - 2, x + 5, y);
      }
      canvas.drawPath(wave, thermometer);
    }
  }

  void _fuelPanel(Canvas canvas) {
    canvas.drawPath(
      _polygon(const [
        Offset(0, 211),
        Offset(211, 211),
        Offset(182, 228),
        Offset(0, 228),
      ]),
      Paint()..color = clusterOrange,
    );
    canvas.drawPath(
      _polygon(const [
        Offset(182, 228),
        Offset(211, 211),
        Offset(230, 202),
        Offset(279, 202),
        Offset(253, 228),
      ]),
      Paint()..color = const Color(0xFF39373A),
    );
    final white = Paint()..color = const Color(0xFFE2E0E3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(233, 205, 13, 19),
        const Radius.circular(1.2),
      ),
      white,
    );
    canvas.drawRect(
      const Rect.fromLTWH(236, 207, 7, 6),
      Paint()..color = const Color(0xFF39373A),
    );
    final hose = Path()
      ..moveTo(246, 208)
      ..cubicTo(253, 208, 247, 222, 252, 222)
      ..cubicTo(257, 222, 254, 215, 254, 211)
      ..lineTo(250, 205);
    canvas.drawPath(hose, _stroke(const Color(0xFFE2E0E3), 1.3));
  }

  void _bottom(Canvas canvas) {
    // Helmet, visor, shoulders and outlined mode star: explicit paths, no glyphs.
    final orange = _stroke(clusterOrange, 2.1)..strokeJoin = StrokeJoin.round;
    final shell = Path()
      ..moveTo(33, 341)
      ..cubicTo(30, 327, 40, 333, 47, 332)
      ..cubicTo(58, 331, 67, 335, 66, 345)
      ..cubicTo(65, 355, 59, 363, 49, 364)
      ..cubicTo(39, 362, 34, 354, 33, 341)
      ..close();
    canvas.drawPath(shell, orange);
    final visor = Path()
      ..moveTo(36, 343)
      ..quadraticBezierTo(49, 348, 63, 342)
      ..quadraticBezierTo(61, 354, 50, 355)
      ..quadraticBezierTo(39, 354, 36, 343)
      ..close();
    canvas.drawPath(visor, Paint()..color = clusterOrange);
    final shoulders = Path()
      ..moveTo(21, 380)
      ..lineTo(21, 372)
      ..quadraticBezierTo(22, 367, 35, 364)
      ..quadraticBezierTo(48, 374, 61, 365)
      ..lineTo(66, 368);
    canvas.drawPath(shoulders, orange);
    final star = <Offset>[];
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? 10.0 : 4.6;
      star.add(
        Offset(73 + math.cos(angle) * radius, 374 + math.sin(angle) * radius),
      );
    }
    final starPath = _polygon(star);
    canvas.drawPath(starPath, Paint()..color = Colors.black);
    canvas.drawPath(starPath, orange);

    final green = _stroke(clusterGreen, 3)..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(762, 329), 7, green);
    canvas.drawLine(const Offset(754, 329), const Offset(731, 329), green);
    canvas.drawLine(const Offset(735, 329), const Offset(735, 334), green);
    canvas.drawLine(const Offset(742, 329), const Offset(742, 333), green);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(729, 354, 44, 28),
        const Radius.circular(5),
      ),
      Paint()..color = clusterGreen,
    );
    final black = _stroke(Colors.black, 1.4)..strokeJoin = StrokeJoin.round;
    final q = Path()
      ..moveTo(748, 374)
      ..lineTo(739, 374)
      ..quadraticBezierTo(736, 374, 736, 371)
      ..lineTo(736, 366)
      ..quadraticBezierTo(736, 364, 739, 364)
      ..lineTo(748, 364)
      ..lineTo(748, 374)
      ..lineTo(742, 369);
    final s = Path()
      ..moveTo(766, 364)
      ..lineTo(755, 364)
      ..quadraticBezierTo(752, 364, 752, 367)
      ..quadraticBezierTo(752, 369, 755, 369)
      ..lineTo(762, 369)
      ..quadraticBezierTo(766, 369, 766, 372)
      ..quadraticBezierTo(766, 374, 763, 374)
      ..lineTo(752, 374);
    canvas.drawPath(q, black);
    canvas.drawPath(s, black);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.butt
    ..strokeJoin = StrokeJoin.miter;

  void _text(
    Canvas canvas,
    String value,
    Offset at,
    double size, {
    Color color = Colors.white,
    bool italic = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: 'Michroma',
          fontSize: size,
          color: color,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
    painter.dispose();
  }

  @override
  bool shouldRepaint(SupersportClusterPainter oldDelegate) =>
      oldDelegate.rpm != rpm || oldDelegate.coolantTempC != coolantTempC;
}
