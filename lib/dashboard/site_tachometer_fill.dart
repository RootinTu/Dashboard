import 'package:flutter/material.dart';

// Positions follow the existing 0–7 lower scale and the 8–10 upper scale.
// Each position is projected to y=393 along the same slightly slanted edge.
const _marks = <double>[
  0,
  68,
  174,
  280,
  386,
  504.5,
  619.2,
  734.0,
  855.3,
  973.3,
  // At 10 the fill reaches the right edge; the fixed red wedge is drawn over it.
  1200,
];
const _slope = -.7;

double _tachXAt(double anchor, double y) => anchor + (393 - y) * _slope;

/// 按当前 [rpm] 为画布裁剪出对应的转速渐变填充斜切区域；若为 0 则返回 false。
bool clipTachometerProgress(Canvas canvas, Path track, double rpm) {
  final value = (rpm.isFinite ? rpm : 0.0).clamp(0.0, 10.0);
  if (value <= 0) return false;

  final whole = value.floor();
  final edge = whole == 10
      ? _marks.last
      : _marks[whole] + (_marks[whole + 1] - _marks[whole]) * (value - whole);

  canvas.clipPath(track);
  // The 8–10 red scale occupies y=117–121 above the fill channel.
  canvas.clipRect(const Rect.fromLTRB(0, 121, 956, 540));
  final progress = Path()
    ..moveTo(_tachXAt(_marks.first, 100), 100)
    ..lineTo(_tachXAt(edge, 100), 100)
    ..lineTo(_tachXAt(edge, 410), 410)
    ..lineTo(_tachXAt(_marks.first, 410), 410)
    ..close();
  canvas.clipPath(progress);
  return true;
}

void paintTachometerFill(Canvas canvas, Path track, double rpm) {
  canvas.save();
  if (!clipTachometerProgress(canvas, track, rpm)) {
    canvas.restore();
    return;
  }
  const gradient = LinearGradient(
    colors: [Color(0xFFFFA000), Color(0xFFFF6100), Color(0xFFF00B18)],
    stops: [0, .55, 1],
  );
  canvas.drawPath(
    track,
    Paint()..shader = gradient.createShader(const Rect.fromLTWH(0, 0, 920, 1)),
  );
  final divider = Paint()
    ..color = const Color(0xFF11171B)
    ..strokeWidth = 3;
  for (var i = 1; i < _marks.length - 1; i++) {
    // The first cut starts below the TRIP strip, avoiding a stray tip above it.
    final top = i == 1 ? 316.0 : 100.0;
    canvas.drawLine(
      Offset(_tachXAt(_marks[i], top), top),
      Offset(_tachXAt(_marks[i], 410), 410),
      divider,
    );
  }
  canvas.restore();
}
