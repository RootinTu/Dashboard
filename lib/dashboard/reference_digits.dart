import 'package:flutter/material.dart';

/// Outline digits traced on a 92 x 64 grid, rather than a substitute font.
/// The zero is continuous: a seven-segment zero has visible seams absent
/// from the reference TFT. All other digits share the same slanted grid.
class ReferenceSpeedPainter extends CustomPainter {
  const ReferenceSpeedPainter({required this.speed, this.warning = false});

  final int speed;
  final bool warning;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 294, size.height / 64);
    final value = speed.clamp(0, 999);
    final digits = value.toString().padLeft(3, '0');
    for (var index = 0; index < 3; index++) {
      final dim = (index == 0 && value < 100) || (index == 1 && value < 10);
      final paint = Paint()
        ..color = dim
            ? const Color(0xFF505152)
            : warning
            ? const Color(0xFFFF2028)
            : Colors.white;
      canvas.save();
      canvas.translate(index * 101.0, 0);
      _digit(canvas, int.parse(digits[index]), paint);
      canvas.restore();
    }
    canvas.restore();
  }

  void _digit(Canvas canvas, int digit, Paint paint) {
    if (digit == 0) {
      final outline = Path()..fillType = PathFillType.evenOdd;
      outline.moveTo(24, 0);
      outline.lineTo(77, 0);
      outline.quadraticBezierTo(95, 0, 91, 18);
      outline.lineTo(85, 47);
      outline.quadraticBezierTo(82, 64, 64, 64);
      outline.lineTo(12, 64);
      outline.quadraticBezierTo(-3, 64, 1, 47);
      outline.lineTo(7, 18);
      outline.quadraticBezierTo(10, 0, 24, 0);
      outline.close();
      outline.moveTo(25, 7);
      outline.lineTo(75, 7);
      outline.quadraticBezierTo(86, 7, 84, 18);
      outline.lineTo(78, 46);
      outline.quadraticBezierTo(76, 57, 64, 57);
      outline.lineTo(15, 57);
      outline.quadraticBezierTo(6, 57, 8, 47);
      outline.lineTo(14, 19);
      outline.quadraticBezierTo(16, 7, 25, 7);
      outline.close();
      canvas.drawPath(outline, paint);
      return;
    }
    // a,b,c,d,e,f,g in the conventional seven-segment order.
    const enabled = <String>[
      'abcdef',
      'bc',
      'abdeg',
      'abcdg',
      'bcfg',
      'acdfg',
      'acdefg',
      'abc',
      'abcdefg',
      'abcdfg',
    ];
    const segments = <String, List<Offset>>{
      'a': [
        Offset(22, 0),
        Offset(83, 0),
        Offset(75, 7),
        Offset(25, 7),
        Offset(16, 4),
      ],
      'b': [
        Offset(85, 3),
        Offset(92, 9),
        Offset(87, 27),
        Offset(80, 31),
        Offset(78, 26),
        Offset(82, 11),
      ],
      'c': [
        Offset(80, 34),
        Offset(86, 35),
        Offset(82, 54),
        Offset(74, 61),
        Offset(72, 55),
        Offset(77, 39),
      ],
      'd': [
        Offset(15, 57),
        Offset(68, 57),
        Offset(76, 62),
        Offset(66, 64),
        Offset(9, 64),
        Offset(5, 60),
      ],
      'e': [
        Offset(8, 35),
        Offset(14, 38),
        Offset(10, 53),
        Offset(12, 57),
        Offset(4, 60),
        Offset(1, 54),
        Offset(5, 39),
      ],
      'f': [
        Offset(12, 5),
        Offset(19, 9),
        Offset(15, 26),
        Offset(10, 30),
        Offset(5, 26),
        Offset(9, 11),
      ],
      'g': [
        Offset(17, 29),
        Offset(76, 29),
        Offset(81, 33),
        Offset(73, 36),
        Offset(14, 36),
        Offset(9, 33),
      ],
    };
    for (final name in enabled[digit].split('')) {
      final points = segments[name]!;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(ReferenceSpeedPainter oldDelegate) =>
      oldDelegate.speed != speed || oldDelegate.warning != warning;
}

/// The reference neutral glyph has square terminals and a wide diagonal.
class ReferenceNeutralPainter extends CustomPainter {
  const ReferenceNeutralPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 94, size.height / 78);
    final path = Path()
      ..moveTo(0, 78)
      ..lineTo(0, 0)
      ..lineTo(14, 0)
      ..lineTo(80, 61)
      ..lineTo(80, 0)
      ..lineTo(94, 0)
      ..lineTo(94, 78)
      ..lineTo(80, 78)
      ..lineTo(14, 17)
      ..lineTo(14, 78)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.black);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ReferenceNeutralPainter oldDelegate) => false;
}
