import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'reference_digits.dart';

const clusterRed = Color(0xFFFF0000);
const clusterOrange = Color(0xFFFD8900);
const clusterAmber = Color(0xFFFFA016);
const clusterGreen = Color(0xFF32E600);
const clusterMuted = Color(0xFFB0B0B4);

/// Vector reconstruction of the photographed TFT, in an 800 x 390 space.
/// This is a traced approximation, not an original manufacturer artwork.
class SupersportClusterPainter extends CustomPainter {
  const SupersportClusterPainter({
    required this.rpm,
    required this.coolantTempC,
    this.fuel = 1,
  });

  final double rpm;
  final double coolantTempC;

  /// Fuel level, 0 to 1, shown by the segmented white rail on the road edge.
  final double fuel;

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
    _fuelRail(canvas);
    _tachometer(canvas);
    _temperature(canvas);
    _fuelPanel(canvas);
    _key(canvas);
    canvas.restore();
  }

  Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  void _ambientLines(Canvas canvas) {
    // Thin amber rules, with the glow below rather than a bright orange haze.
    // (left, top, right, thickness): the upper rule carries a soft halo, the
    // lower one is a crisp two pixel rule with no bloom.
    for (final rule in <(double, double, double, double, double)>[
      (10, 35.9, 790, 2, 1),
      (84, 343.5, 749, 2.1, 0),
    ]) {
      final rect = Rect.fromLTRB(rule.$1, rule.$2, rule.$3, rule.$2 + rule.$4);
      final shader = const LinearGradient(
        colors: [
          Colors.transparent,
          Color(0xFF493009),
          clusterAmber,
          Color(0xFF493009),
          Colors.transparent,
        ],
        stops: [0, .18, .51, .83, 1],
      ).createShader(rect);
      if (rule.$5 > 0) {
        canvas.drawRect(
          rect,
          Paint()
            ..shader = shader
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, rule.$5),
        );
      }
      canvas.drawRect(rect, Paint()..shader = shader);
    }
  }

  void _road(Canvas canvas) {
    // Band measured column by column on the photograph: flat top at y 228 up
    // to x 248, a -0.529 climb to the elbow at (505,91), then flat again; the
    // lower edge mirrors it at -0.509 between x 325 and x 600.
    canvas.drawPath(
      _polygon(const [
        Offset(0, 228),
        Offset(248, 228),
        Offset(505, 91),
        Offset(800, 91),
        Offset(800, 141),
        Offset(600, 141),
        Offset(325, 282),
        Offset(0, 282),
      ]),
      Paint()..color = const Color(0xFF12171C),
    );

    // Two fine lower rails leave a black separation, as in the reference.
    // Below the band the photograph carries two separate rules: a dim grey
    // one that hosts the red scale ticks, then a much brighter rail.
    // The dim rule is not continuous: it is a chain of long diamonds whose
    // ends taper to a point, and the four red ticks sit in the wider breaks.
    _beadedRail(
      canvas,
      const [Offset(0, 284.3), Offset(325, 284.3), Offset(562, 157.1)],
      const [23, 58, 100, 149, 190, 238, 278, 325, 364, 398, 432, 466, 500, 534, 568],
      const [58, 149, 238, 325],
      0.7,
      const Color(0xFF3D3D3D),
    );
    final lowerOutside = Path()
      ..moveTo(0, 288.5)
      ..lineTo(328, 288.5)
      ..lineTo(604, 143.6);
    canvas.drawPath(lowerOutside, _stroke(const Color(0xFF939393), 2.4));

    // The trough lip turns horizontal at the redline elbow.
    canvas.drawLine(
      const Offset(500, 86.6),
      const Offset(800, 85.3),
      _stroke(const Color(0xFF454545), 1.8),
    );
  }

  void _fuelRail(Canvas canvas) {
    // The plate is one long rhombus: a pointed left end behind the trip bar,
    // a flat shelf carrying the pump, then two grey strips that flank the
    // dark channel all the way to the redline elbow.
    canvas.drawPath(
      _polygon(const [
        Offset(186, 206),
        Offset(208, 206),
        Offset(230, 195),
        Offset(275.4, 195),
        Offset(466, 94.8),
        Offset(466, 112),
        Offset(254, 225),
        Offset(186, 225),
      ]),
      Paint()..color = const Color(0xFF363234),
    );

    double centre(double x) => 202.9 - 0.5265 * (x - 277);

    // The wells sit in a dark channel cut through the plate, so the gaps
    // between lit cells read as shadow rather than plate.
    canvas.drawPath(
      Path()
        ..moveTo(272, centre(272))
        ..lineTo(466, centre(466)),
      _stroke(const Color(0xFF262425), 9.2)
        ..strokeCap = StrokeCap.butt,
    );

    const count = 7;
    final lit = (fuel.clamp(0.0, 1.0) * count).round();
    for (var i = 0; i < count; i++) {
      final x0 = 277.0 + i * 27;
      final x1 = x0 + 24;
      final cell = _polygon([
        Offset(x0, centre(x0) - 4.6),
        Offset(x1, centre(x1) - 4.6),
        Offset(x1, centre(x1) + 4.6),
        Offset(x0, centre(x0) + 4.6),
      ]);
      if (i < lit) {
        canvas.drawPath(cell, Paint()..color = Colors.white);
      } else {
        canvas.drawPath(cell, Paint()..color = Colors.black);
        canvas.drawPath(cell, _stroke(const Color(0xFF3A3C3E), 1));
      }
    }
  }

  void _tachometer(Canvas canvas) {
    // Redline rule, then its minor ticks hanging below it.
    canvas.drawRect(
      const Rect.fromLTWH(491, 81.2, 309, 1.8),
      Paint()..color = clusterRed,
    );
    for (final x in const [515.0, 554.0, 607.0, 654.0, 708.0, 755.0]) {
      canvas.drawLine(Offset(x, 84), Offset(x + 3.6, 90), _stroke(clusterRed, 1.6));
    }
    for (final mark in const <(String, double, double, double)>[
      ('8', 546, 63, 0),
      ('9', 651, 63, 0),
      ('10', 742, 63, -1.6),
    ]) {
      _text(canvas, mark.$1, Offset(mark.$2, mark.$3), 18,
          color: clusterRed, italic: true, spacing: mark.$4);
    }

    // The wedge is a filled shape split by one black seam, so the leftmost
    // sliver stays red as it does in the photograph.
    canvas.drawPath(
      _polygon(const [
        Offset(754, 81),
        Offset(800, 81),
        Offset(800, 141),
        Offset(790, 141),
      ]),
      Paint()..color = clusterRed,
    );
    canvas.drawLine(
      const Offset(762, 82),
      const Offset(798, 142),
      _stroke(Colors.black, 2.6),
    );

    // Lower scale: a flat run along the bottom rail, then up the diagonal.
    // The photograph sets these tall and narrow, so the glyphs are squeezed
    // horizontally rather than shrunk.
    for (final mark in const <(String, double, double)>[
      ('0', 2.4, 293),
      ('1', 42.4, 293),
      ('2', 140.4, 293),
      ('3', 228.4, 293),
      ('4', 322.4, 293),
      ('5', 395.4, 256),
      ('6', 464.4, 224),
      ('7', 528.4, 192),
    ]) {
      paintReferenceDigit(canvas, int.parse(mark.$1), Offset(mark.$2, mark.$3),
          14,
          color: const Color(0xFF68686B),
          squeeze: 0.84);
    }
    // Flat marks sit on the level run; past the knee they ride the slope as
    // short slanted bars rather than dots.
    for (final mark in const [
      Rect.fromLTWH(55.2, 283.3, 5.4, 2.0),
      Rect.fromLTWH(146.2, 283.3, 5.4, 2.0),
      Rect.fromLTWH(235.2, 283.3, 5.4, 2.0),
      Rect.fromLTWH(322.2, 283.3, 5.4, 2.0),
    ]) {
      // The reference mark is a dull brick red with a soft one-pixel fade,
      // not the pure scale red used higher on the cluster.
      canvas.drawRect(
        mark,
        Paint()
          ..color = const Color(0xFFCF1A1B)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.55),
      );
    }
    for (final mark in const <(double, double)>[
      (390, 250.2),
      (457.4, 214.9),
      (523.4, 179.4),
    ]) {
      canvas.drawPath(
        _polygon([
          Offset(mark.$1, mark.$2),
          Offset(mark.$1 + 5.2, mark.$2 - 2.79),
          Offset(mark.$1 + 5.2, mark.$2 - 1.2),
          Offset(mark.$1, mark.$2 + 1.6),
        ]),
        Paint()..color = const Color(0xFFCF1A1B),
      );
    }
  }

  void _temperature(Canvas canvas) {
    // The thermometer sits on its own rhombus: a pointed left cheek, a flat
    // top and foot, and a short right cheek that mirrors the left one.
    canvas.drawPath(
      _polygon(const [
        Offset(548, 168),
        Offset(592, 144),
        Offset(637, 144),
        Offset(611, 168),
      ]),
      Paint()..color = const Color(0xFF373536),
    );

    // The cell strip is not one plate: a grey rule rides over the wells and
    // another runs beneath them, leaving the wells themselves black.
    canvas.drawRect(
      const Rect.fromLTRB(640, 143.5, 721, 146.6),
      Paint()..color = const Color(0xFF3C3A3B),
    );
    canvas.drawRect(
      const Rect.fromLTRB(596, 151.8, 796, 153.8),
      Paint()..color = const Color(0xFF353333),
    );

    // Eight wells on a 19.6 pitch, four dead and four lit, each leaning with
    // the road so its foot sits six pixels behind its head.
    const pitch = 19.6;
    const head = 145.8;
    const foot = 152.4;
    for (var i = 0; i < 8; i++) {
      final x = 642.6 + i * pitch;
      final cell = _polygon([
        Offset(x, head),
        Offset(x + 16, head),
        Offset(x + 10, foot),
        Offset(x - 6, foot),
      ]);
      final hot = i >= 4;
      canvas.drawPath(
        cell,
        Paint()..color = hot ? Colors.white : Colors.black,
      );
      if (!hot) {
        canvas.drawPath(cell, _stroke(const Color(0xFF3C3A3B), 1));
      }
    }

    // Bare stem with three right hand ticks, no bulb: the water rows below
    // stand in for the reservoir on this cluster.
    final thermometer = _stroke(const Color(0xFFE2DFE2), 1.6);
    canvas.drawLine(const Offset(593.5, 146), const Offset(593.5, 158), thermometer);
    for (var i = 0; i < 3; i++) {
      final y = 148.6 + i * 3.8;
      canvas.drawLine(Offset(594, y), const Offset(601.5, 0) + Offset(0, y), thermometer);
    }
    final water = _stroke(const Color(0xFFB6B4B8), 1.5);
    for (var row = 0; row < 2; row++) {
      final y = 160.2 + row * 4.3;
      final wave = Path()..moveTo(584, y);
      for (var i = 0; i < 3; i++) {
        final x = 584.0 + i * 6.6;
        wave.cubicTo(x + 1.7, y + 2.2, x + 4.9, y - 2.2, x + 6.6, y);
      }
      canvas.drawPath(wave, water);
    }

    _squeezed(
      canvas,
      'x 1000 rpm',
      const Offset(689, 129),
      12,
      0.843,
      color: const Color(0xFFE1E0E3),
      italic: true,
      spacing: 1.1,
    );
  }

  void _fuelPanel(Canvas canvas) {
    // Trip bar, then the grey diamond the fuel rail grows out of, then the
    // pump itself. Bar and plate share the same slanted end.
    canvas.drawPath(
      _polygon(const [
        Offset(0, 207),
        Offset(208, 207),
        Offset(181, 225),
        Offset(0, 225),
      ]),
      Paint()..color = clusterOrange,
    );
    // Fuel pump: a plinth, a body with its inspection window, and the nozzle
    // hose looping off the shoulder.
    const shell = Color(0xFFFFFFFF);
    final white = Paint()..color = shell;
    // The icon is measured straight off the photograph: a 12.8 x 22.4 body
    // with a 5.6 square inspection window, a foot a touch wider than the
    // body, and a hose that hugs the right shoulder instead of bulging out.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(232.6, 219.4, 14.2, 2.0),
        const Radius.circular(0.7),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(233.2, 199.0, 13.2, 22.4),
        const Radius.circular(1.2),
      ),
      white,
    );
    canvas.drawRect(
      const Rect.fromLTWH(236.3, 201.3, 6.4, 5.7),
      Paint()..color = const Color(0xFF363234),
    );
    final hose = Path()
      ..moveTo(245.6, 199.5)
      ..cubicTo(247.4, 200.2, 247.7, 202.4, 247.7, 204.6)
      ..cubicTo(247.7, 208.4, 247.6, 211.2, 247.0, 213.4)
      ..cubicTo(246.4, 215.4, 245.6, 216.8, 244.2, 217.0)
      ..lineTo(249.5, 217.0);
    canvas.drawPath(
      hose,
      _stroke(shell, 1.6)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _key(Canvas canvas) {
    // Only the immobiliser key is left in the footer of this design.
    final green = _stroke(clusterGreen, 3)..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(63, 368), 8, green);
    canvas.drawLine(const Offset(55, 368), const Offset(33, 368), green);
    canvas.drawLine(const Offset(34, 368), const Offset(34, 376), green);
    canvas.drawLine(const Offset(43, 368), const Offset(43, 375), green);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.butt
    ..strokeJoin = StrokeJoin.miter;

  /// Paints text through a horizontal squeeze, because the cluster face used
  /// by the instrument is narrower than any bundled family.
  void _squeezed(
    Canvas canvas,
    String value,
    Offset at,
    double size,
    double sx, {
    Color color = Colors.white,
    bool italic = false,
    double spacing = 0,
    double fakeBold = 0,
  }) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(sx, 1);
    _text(
      canvas,
      value,
      Offset.zero,
      size,
      color: color,
      italic: italic,
      spacing: spacing,
      fakeBold: fakeBold,
    );
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    String value,
    Offset at,
    double size, {
    Color color = Colors.white,
    bool italic = false,
    double spacing = 0,
    double fakeBold = 0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: 'Michroma',
          fontSize: size,
          color: color,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          letterSpacing: spacing,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
    if (fakeBold > 0) {
      painter.paint(canvas, at + Offset(fakeBold, 0));
    }
    painter.dispose();
  }

  /// Paints [points] as a chain of long diamonds split by [gaps] (positions
  /// measured along the polyline). Each run tapers to a point at both ends,
  /// which is what produces the thin black breaks in the reference rule.
  void _beadedRail(
    Canvas canvas,
    List<Offset> points,
    List<double> gaps,
    List<int> wide,
    double half,
    Color color,
  ) {
    final lengths = <double>[];
    for (var i = 1; i < points.length; i++) {
      lengths.add((points[i] - points[i - 1]).distance);
    }
    Offset at(double s) {
      var acc = 0.0;
      for (var i = 0; i < lengths.length; i++) {
        final end = acc + lengths[i];
        if (s <= end || i == lengths.length - 1) {
          final t = ((s - acc) / lengths[i]).clamp(0.0, 1.0);
          return Offset.lerp(points[i], points[i + 1], t)!;
        }
        acc = end;
      }
      return points.last;
    }

    final paint = Paint()..color = color;
    var start = 0.0;
    final marks = <double>[...gaps, 1e9];
    for (final centre in marks) {
      final pad = wide.contains(centre.round()) ? 5.5 : 1.7;
      final stop = centre - pad;
      if (stop - start > 3) {
        final a = at(start);
        final b = at(stop);
        final span = (b - a).distance;
        final dir = (b - a) / span;
        final nrm = Offset(-dir.dy, dir.dx);
        final taper = math.min(3.0, span / 2);
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo((a + dir * taper + nrm * half).dx,
                (a + dir * taper + nrm * half).dy)
            ..lineTo((b - dir * taper + nrm * half).dx,
                (b - dir * taper + nrm * half).dy)
            ..lineTo(b.dx, b.dy)
            ..lineTo((b - dir * taper - nrm * half).dx,
                (b - dir * taper - nrm * half).dy)
            ..lineTo((a + dir * taper - nrm * half).dx,
                (a + dir * taper - nrm * half).dy)
            ..close(),
          paint,
        );
      }
      start = centre + pad;
    }
  }

  @override
  bool shouldRepaint(SupersportClusterPainter oldDelegate) =>
      oldDelegate.rpm != rpm ||
      oldDelegate.coolantTempC != coolantTempC ||
      oldDelegate.fuel != fuel;
}
