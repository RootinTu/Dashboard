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
    canvas.scale(size.width / 293, size.height / 90);
    final value = speed.clamp(0, 999);
    final digits = value.toString().padLeft(3, '0');
    // The photograph pitches the three cells 101.5 apart and draws every
    // glyph 90 wide and 67 tall; the trailing zero only reads larger because
    // it is lit, not because it is scaled.
    const cellPitch = 101.5;
    for (var index = 0; index < 3; index++) {
      final dim = (index == 0 && value < 100) || (index == 1 && value < 10);
      final paint = Paint()
        ..color = dim
            ? const Color(0xFF505152)
            : warning
            ? const Color(0xFFFF2028)
            : Colors.white;
      canvas.save();
      canvas.translate(index * cellPitch, 0);
      // The traced zero starts one unit inside its cell, so pull it back onto
      // the cell origin before the vertical stretch.
      canvas.translate(-1, 0);
      canvas.scale(1, 1.0469);
      _sevenSegment(canvas, int.parse(digits[index]), paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ReferenceSpeedPainter oldDelegate) =>
      oldDelegate.speed != speed || oldDelegate.warning != warning;
}

/// Paints one traced digit onto a small scale mark. [height] is the 64-unit
/// grid height, so the mark keeps the traced stroke weight instead of a
/// substitute face.
void paintReferenceDigit(
  Canvas canvas,
  int digit,
  Offset at,
  double height, {
  Color color = Colors.white,
  double squeeze = 0.65,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(height / 64 * squeeze, height / 64);
  canvas.translate(3, 0);
  _sevenSegment(canvas, digit, Paint()..color = color);
  canvas.restore();
}

void _sevenSegment(Canvas canvas, int digit, Paint paint) {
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
      outline.moveTo(26, 9);
      outline.lineTo(74, 9);
      outline.quadraticBezierTo(84, 9, 80, 19);
      outline.lineTo(75, 45);
      outline.quadraticBezierTo(73, 55, 63, 55);
      outline.lineTo(17, 55);
      outline.quadraticBezierTo(9, 55, 12, 46);
      outline.lineTo(18, 19);
      outline.quadraticBezierTo(20, 9, 26, 9);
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

/// Odometer digits: the same traced seven-segment grid, set at the pitch and
/// ink size the photograph gives the total distance row.
class ReferenceOdoPainter extends CustomPainter {
  const ReferenceOdoPainter({required this.value});

  /// Numerals only; the unit is a separate run on the cluster.
  final String value;

  static const double pitch = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final digits = value.length > 6 ? value.substring(value.length - 6) : value;
    final start = 6 - digits.length;
    for (var i = 0; i < digits.length; i++) {
      canvas.save();
      canvas.translate((start + i) * pitch, 0);
      canvas.translate(-1, 0);
      canvas.scale(18 / 92, size.height / 64);
      _sevenSegment(canvas, int.parse(digits[i]), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ReferenceOdoPainter oldDelegate) =>
      oldDelegate.value != value;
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
