import 'dart:async';

import 'package:flutter/material.dart';

import 'telemetry_controller.dart';

/// 368G-style top warning and turn-signal telltale strip (live mode only).
class ClusterWarningBar extends StatefulWidget {
  const ClusterWarningBar({
    super.key,
    required this.controller,
    this.selfCheckAllOn = false,
  });

  final TelemetryController controller;
  final bool selfCheckAllOn;

  @override
  State<ClusterWarningBar> createState() => _ClusterWarningBarState();
}

class _ClusterWarningBarState extends State<ClusterWarningBar> {
  bool _leftTurn = false;
  bool _rightTurn = false;
  bool _highBeam = false;
  bool _blinkOn = true;
  Timer? _blinkTimer;

  void _syncBlinkTimer() {
    if (_leftTurn || _rightTurn) {
      _blinkTimer ??= Timer.periodic(const Duration(milliseconds: 450), (_) {
        if (!mounted) return;
        setState(() => _blinkOn = !_blinkOn);
      });
    } else {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _blinkOn = true;
    }
  }

  void _toggleLeftTurn() {
    setState(() {
      _leftTurn = !_leftTurn;
      if (_leftTurn) _rightTurn = false;
      _blinkOn = true;
      _syncBlinkTimer();
    });
  }

  void _toggleRightTurn() {
    setState(() {
      _rightTurn = !_rightTurn;
      if (_rightTurn) _leftTurn = false;
      _blinkOn = true;
      _syncBlinkTimer();
    });
  }

  void _toggleHighBeam() {
    setState(() => _highBeam = !_highBeam);
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final speed = c.speed.value;
    final rpm = c.rpm.value;

    final selfCheck = widget.selfCheckAllOn;
    final absActive = selfCheck || c.abs == 0 || speed < 10;
    final tcsWarning = selfCheck || c.tcs == 0;
    final engineSelfCheck = selfCheck || (speed == 0 && rpm <= 0.05);
    final coolantHigh = selfCheck || c.coolantTempC >= 100;
    final tpmsWarning =
        selfCheck ||
        c.frontTireBar < 1.8 ||
        c.rearTireBar < 1.8 ||
        c.frontTireBar > 3.0 ||
        c.rearTireBar > 3.0;
    final lowFuel = selfCheck || c.fuel <= 0.2;
    final sideStandDown = selfCheck || (speed == 0 && rpm <= 0.05);

    return Positioned(
      left: 48,
      top: 66,
      width: 510,
      height: 34,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _WarningStripPainter(
                leftTurn: selfCheck || (_leftTurn && _blinkOn),
                highBeam: selfCheck || _highBeam,
                absWarning: absActive,
                tcsWarning: tcsWarning,
                engineWarning: engineSelfCheck,
                coolantWarning: coolantHigh,
                tpmsWarning: tpmsWarning,
                lowFuelWarning: lowFuel,
                sideStandWarning: sideStandDown,
                rightTurn: selfCheck || (_rightTurn && _blinkOn),
              ),
            ),
          ),
          // Tap left/right turn arrows or high-beam icon to preview signals.
          Row(
            children: [
              _hitSlot(_toggleLeftTurn, '左转向灯'),
              _hitSlot(_toggleHighBeam, '远光灯'),
              const Spacer(flex: 7),
              _hitSlot(_toggleRightTurn, '右转向灯'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hitSlot(VoidCallback onTap, String label) => Expanded(
    child: Semantics(
      button: true,
      label: label,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
    ),
  );
}

class _WarningStripPainter extends CustomPainter {
  const _WarningStripPainter({
    required this.leftTurn,
    required this.highBeam,
    required this.absWarning,
    required this.tcsWarning,
    required this.engineWarning,
    required this.coolantWarning,
    required this.tpmsWarning,
    required this.lowFuelWarning,
    required this.sideStandWarning,
    required this.rightTurn,
  });

  final bool leftTurn;
  final bool highBeam;
  final bool absWarning;
  final bool tcsWarning;
  final bool engineWarning;
  final bool coolantWarning;
  final bool tpmsWarning;
  final bool lowFuelWarning;
  final bool sideStandWarning;
  final bool rightTurn;

  static const Color _dim = Color(0xFF1D2226);
  static const Color _amber = Color(0xFFFF9800);
  static const Color _red = Color(0xFFFF242B);
  static const Color _green = Color(0xFF3CE81A);
  static const Color _blue = Color(0xFF2998FF);

  @override
  void paint(Canvas canvas, Size size) {
    const slots = 10;
    final slotW = size.width / slots;
    const iconSize = 24.0;
    final top = (size.height - iconSize) / 2;

    void drawAt(int slot, void Function(Canvas, Color) draw, Color color) {
      canvas.save();
      canvas.translate(slot * slotW + (slotW - iconSize) / 2, top);
      draw(canvas, color);
      canvas.restore();
    }

    drawAt(0, _drawLeftTurn, leftTurn ? _green : _dim);
    drawAt(1, _drawHighBeam, highBeam ? _blue : _dim);
    drawAt(2, _drawAbs, absWarning ? _amber : _dim);
    drawAt(3, _drawTcs, tcsWarning ? _amber : _dim);
    drawAt(4, _drawEngine, engineWarning ? _amber : _dim);
    drawAt(5, _drawCoolant, coolantWarning ? _red : _dim);
    drawAt(6, _drawTpms, tpmsWarning ? _amber : _dim);
    drawAt(7, _drawLowFuel, lowFuelWarning ? _amber : _dim);
    drawAt(8, _drawSideStand, sideStandWarning ? _amber : _dim);
    drawAt(9, _drawRightTurn, rightTurn ? _green : _dim);
  }

  static void _drawLeftTurn(Canvas canvas, Color color) {
    final p = Path()
      ..moveTo(2, 12)
      ..lineTo(11, 4)
      ..lineTo(11, 8.5)
      ..lineTo(22, 8.5)
      ..lineTo(22, 15.5)
      ..lineTo(11, 15.5)
      ..lineTo(11, 20)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  static void _drawRightTurn(Canvas canvas, Color color) {
    final p = Path()
      ..moveTo(22, 12)
      ..lineTo(13, 4)
      ..lineTo(13, 8.5)
      ..lineTo(2, 8.5)
      ..lineTo(2, 15.5)
      ..lineTo(13, 15.5)
      ..lineTo(13, 20)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  static void _drawHighBeam(Canvas canvas, Color color) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final lamp = Path()
      ..moveTo(12, 5)
      ..lineTo(15, 5)
      ..cubicTo(20, 5, 22, 8, 22, 12)
      ..cubicTo(22, 16, 20, 19, 15, 19)
      ..lineTo(12, 19)
      ..close();
    canvas.drawPath(lamp, stroke);
    for (final y in [6.5, 10.2, 13.8, 17.5]) {
      canvas.drawLine(Offset(2, y), Offset(8.5, y), stroke);
    }
  }

  static void _drawAbs(Canvas canvas, Color color) {
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(12, 12), 7.5, ring);
    canvas.drawArc(
      const Rect.fromLTWH(1.5, 1.5, 21, 21),
      2.4,
      1.48,
      false,
      ring,
    );
    canvas.drawArc(
      const Rect.fromLTWH(1.5, 1.5, 21, 21),
      -0.74,
      1.48,
      false,
      ring,
    );
    // Crisp vector 'ABS' glyphs inside the ring.
    final glyph = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final letters = Path()
      // A
      ..moveTo(6.8, 14.3)
      ..lineTo(8.3, 9.7)
      ..lineTo(9.8, 14.3)
      ..moveTo(7.3, 12.8)
      ..lineTo(9.3, 12.8)
      // B
      ..moveTo(11.1, 9.7)
      ..lineTo(11.1, 14.3)
      ..lineTo(12.7, 14.3)
      ..cubicTo(13.6, 14.3, 13.6, 12.1, 12.7, 12.0)
      ..lineTo(11.1, 12.0)
      ..moveTo(11.1, 9.7)
      ..lineTo(12.5, 9.7)
      ..cubicTo(13.4, 9.7, 13.4, 12.0, 12.5, 12.0)
      // S
      ..moveTo(17.1, 10.2)
      ..cubicTo(16.9, 9.5, 15.0, 9.5, 15.0, 10.7)
      ..cubicTo(15.0, 12.0, 17.2, 11.8, 17.2, 13.2)
      ..cubicTo(17.2, 14.5, 15.1, 14.5, 14.9, 13.7);
    canvas.drawPath(letters, glyph);
  }

  static void _drawTcs(Canvas canvas, Color color) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Rounded shield triangle + TC emblem.
    final tri = Path()
      ..moveTo(12, 3)
      ..lineTo(21, 19.5)
      ..lineTo(3, 19.5)
      ..close();
    canvas.drawPath(tri, stroke);
    final tc = Path()
      // T
      ..moveTo(7.8, 11.5)
      ..lineTo(11.4, 11.5)
      ..moveTo(9.6, 11.5)
      ..lineTo(9.6, 16.5)
      // C
      ..moveTo(16.2, 12.2)
      ..cubicTo(15.4, 11.1, 13.3, 11.3, 13.3, 14.0)
      ..cubicTo(13.3, 16.7, 15.4, 16.9, 16.2, 15.8);
    canvas.drawPath(
      tc,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.55
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _drawEngine(Canvas canvas, Color color) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final p = Path()
      ..moveTo(9, 5)
      ..lineTo(15, 5)
      ..moveTo(12, 5)
      ..lineTo(12, 8)
      ..moveTo(6, 8)
      ..lineTo(16, 8)
      ..lineTo(18, 10)
      ..lineTo(21, 10)
      ..lineTo(21, 17)
      ..lineTo(18, 17)
      ..lineTo(16, 19)
      ..lineTo(8, 19)
      ..lineTo(6, 16)
      ..lineTo(6, 8)
      ..moveTo(3, 10)
      ..lineTo(3, 16)
      ..moveTo(3, 13)
      ..lineTo(6, 13);
    canvas.drawPath(p, stroke);
  }

  static void _drawCoolant(Canvas canvas, Color color) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final p = Path()
      ..moveTo(11, 3)
      ..lineTo(11, 14)
      ..moveTo(11, 6)
      ..lineTo(15.5, 6)
      ..moveTo(11, 9.5)
      ..lineTo(15.5, 9.5)
      ..moveTo(11, 13)
      ..lineTo(15.5, 13)
      ..moveTo(4, 17.5)
      ..quadraticBezierTo(6.5, 19.5, 9, 17.5)
      ..quadraticBezierTo(11.5, 15.5, 14, 17.5)
      ..quadraticBezierTo(16.5, 19.5, 19, 17.5)
      ..moveTo(5.5, 21)
      ..quadraticBezierTo(8, 22.8, 10.5, 21)
      ..quadraticBezierTo(13, 19.2, 15.5, 21)
      ..quadraticBezierTo(17.5, 22.3, 19, 21);
    canvas.drawPath(p, stroke);
    canvas.drawCircle(const Offset(11, 15), 2.3, Paint()..color = color);
  }

  static void _drawTpms(Canvas canvas, Color color) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final tire = Path()
      ..moveTo(6.5, 5)
      ..cubicTo(3.5, 8.5, 3.5, 16, 7.5, 19)
      ..lineTo(16.5, 19)
      ..cubicTo(20.5, 16, 20.5, 8.5, 17.5, 5)
      ..moveTo(8, 19)
      ..lineTo(8, 21.5)
      ..moveTo(12, 19)
      ..lineTo(12, 21.5)
      ..moveTo(16, 19)
      ..lineTo(16, 21.5)
      ..moveTo(12, 6.5)
      ..lineTo(12, 12.5);
    canvas.drawPath(tire, stroke);
    canvas.drawCircle(const Offset(12, 15.6), 1.3, Paint()..color = color);
  }

  static void _drawLowFuel(Canvas canvas, Color color) {
    final body = Path()
      ..moveTo(5, 20)
      ..lineTo(5, 5)
      ..quadraticBezierTo(5, 3.5, 6.5, 3.5)
      ..lineTo(13.5, 3.5)
      ..quadraticBezierTo(15, 3.5, 15, 5)
      ..lineTo(15, 20)
      ..close();
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawRect(
      const Rect.fromLTWH(7, 5.5, 6, 4.5),
      Paint()..color = Colors.black,
    );
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(3, 20.5), const Offset(17, 20.5), line);
    final hose = Path()
      ..moveTo(15, 7.5)
      ..cubicTo(19, 7.5, 19.5, 10, 19.5, 13)
      ..lineTo(19.5, 17.5)
      ..cubicTo(19.5, 19.5, 17, 19.5, 17, 17.5)
      ..lineTo(17, 12)
      ..lineTo(15, 12);
    canvas.drawPath(hose, line);
  }

  static void _drawSideStand(Canvas canvas, Color color) {
    // 368G kickstand down warning icon: chassis rail + angled kickstand + ground.
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final p = Path()
      ..moveTo(4, 9)
      ..lineTo(18, 9)
      ..moveTo(13, 9)
      ..lineTo(7, 19)
      ..lineTo(4.5, 19)
      ..moveTo(3, 21.5)
      ..lineTo(21, 21.5);
    canvas.drawPath(p, stroke);
    canvas.drawCircle(const Offset(18.5, 9), 2.1, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WarningStripPainter oldDelegate) =>
      oldDelegate.leftTurn != leftTurn ||
      oldDelegate.highBeam != highBeam ||
      oldDelegate.absWarning != absWarning ||
      oldDelegate.tcsWarning != tcsWarning ||
      oldDelegate.engineWarning != engineWarning ||
      oldDelegate.coolantWarning != coolantWarning ||
      oldDelegate.tpmsWarning != tpmsWarning ||
      oldDelegate.lowFuelWarning != lowFuelWarning ||
      oldDelegate.sideStandWarning != sideStandWarning ||
      oldDelegate.rightTurn != rightTurn;
}
