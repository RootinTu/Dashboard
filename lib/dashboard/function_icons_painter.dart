import 'package:flutter/material.dart';

/// 第二条橙色分隔线上方的 368G 功能指示灯条（手把加热、坐垫加热、射灯、记录仪、蓝牙）。
class ClusterFunctionBar extends StatefulWidget {
  const ClusterFunctionBar({super.key, this.selfCheckAllOn = false});

  final bool selfCheckAllOn;

  @override
  State<ClusterFunctionBar> createState() => _ClusterFunctionBarState();
}

class _ClusterFunctionBarState extends State<ClusterFunctionBar> {
  bool _gripHeat = true;
  bool _seatHeat = true;
  bool _fogLight = false;
  bool _dashcam = true;
  bool _bluetooth = true;

  @override
  Widget build(BuildContext context) {
    final allOn = widget.selfCheckAllOn;
    return Positioned(
      left: 465,
      top: 432,
      width: 325,
      height: 34,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _FunctionStripPainter(
                gripHeat: allOn || _gripHeat,
                seatHeat: allOn || _seatHeat,
                fogLight: allOn || _fogLight,
                dashcam: allOn || _dashcam,
                bluetooth: allOn || _bluetooth,
              ),
            ),
          ),
          Row(
            children: [
              _slot('手把加热', _gripHeat, () {
                setState(() => _gripHeat = !_gripHeat);
              }),
              _slot('坐垫加热', _seatHeat, () {
                setState(() => _seatHeat = !_seatHeat);
              }),
              _slot('辅助射灯', _fogLight, () {
                setState(() => _fogLight = !_fogLight);
              }),
              _slot('行车记录仪', _dashcam, () {
                setState(() => _dashcam = !_dashcam);
              }),
              _slot('蓝牙互联', _bluetooth, () {
                setState(() => _bluetooth = !_bluetooth);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slot(String label, bool active, VoidCallback onTap) => Expanded(
    child: Semantics(
      button: true,
      toggled: active,
      label: label,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
    ),
  );
}

class _FunctionStripPainter extends CustomPainter {
  const _FunctionStripPainter({
    required this.gripHeat,
    required this.seatHeat,
    required this.fogLight,
    required this.dashcam,
    required this.bluetooth,
  });

  final bool gripHeat;
  final bool seatHeat;
  final bool fogLight;
  final bool dashcam;
  final bool bluetooth;

  static const Color _dim = Color(0xFF23292E);
  static const Color _amber = Color(0xFFFF9200);
  static const Color _green = Color(0xFF3CE81A);
  static const Color _red = Color(0xFFFF242B);
  static const Color _blue = Color(0xFF2998FF);
  static const Color _activeWhite = Color(0xFFEAECEF);

  @override
  void paint(Canvas canvas, Size size) {
    const slots = 5;
    final slotW = size.width / slots;
    const iconSize = 24.0;
    final top = (size.height - iconSize) / 2;

    void drawAt(
      int slot,
      void Function(Canvas, Color, bool active) painter,
      Color activeColor,
      bool active,
    ) {
      final left = slot * slotW + (slotW - iconSize) / 2;
      canvas.save();
      canvas.translate(left, top);
      painter(canvas, active ? activeColor : _dim, active);
      canvas.restore();
    }

    drawAt(0, _drawGripHeat, _amber, gripHeat);
    drawAt(1, _drawSeatHeat, _amber, seatHeat);
    drawAt(2, _drawFogLight, _green, fogLight);
    drawAt(3, _drawDashcam, _activeWhite, dashcam);
    drawAt(4, _drawBluetooth, _blue, bluetooth);
  }

  static Paint _stroke(Color color, [double width = 1.8]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _drawHeatWaves(Canvas canvas, Paint wavePaint, List<double> xs) {
    for (final x in xs) {
      final wave = Path()
        ..moveTo(x, 11.0)
        ..quadraticBezierTo(x - 2.0, 8.8, x, 6.8)
        ..quadraticBezierTo(x + 2.0, 4.8, x, 2.8);
      canvas.drawPath(wave, wavePaint);
    }
  }

  /// 手把加热图标：横向防滑手把胶套 + 上方三缕热浪。
  static void _drawGripHeat(Canvas canvas, Color color, bool _) {
    final p = _stroke(color, 1.8);
    // 手把左端凸缘环
    canvas.drawLine(
      const Offset(4, 14),
      const Offset(4, 21),
      _stroke(color, 2.2),
    );
    // 横向手把主体
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 15, 14, 5),
        const Radius.circular(2.2),
      ),
      p,
    );
    // 防滑纹
    canvas.drawLine(
      const Offset(10, 15.5),
      const Offset(10, 19.5),
      _stroke(color, 1.2),
    );
    canvas.drawLine(
      const Offset(14, 15.5),
      const Offset(14, 19.5),
      _stroke(color, 1.2),
    );
    _drawHeatWaves(canvas, _stroke(color, 1.5), const [8.0, 12.5, 17.0]);
  }

  /// 坐垫加热图标：阶梯式踏板坐垫轮廓 + 上方三缕热浪。
  static void _drawSeatHeat(Canvas canvas, Color color, bool _) {
    final p = _stroke(color, 1.8);
    final seat = Path()
      ..moveTo(3, 18)
      ..quadraticBezierTo(3, 15, 6, 15.5)
      ..lineTo(12, 16)
      ..lineTo(14.5, 13.2)
      ..lineTo(20, 13.2)
      ..quadraticBezierTo(21.5, 13.2, 21, 16)
      ..lineTo(20, 19.5)
      ..lineTo(4.5, 19.5)
      ..quadraticBezierTo(3, 19.5, 3, 18)
      ..close();
    canvas.drawPath(seat, p);
    _drawHeatWaves(canvas, _stroke(color, 1.5), const [6.5, 10.5, 14.5]);
  }

  /// 辅助射灯图标：D 形灯杯 + 三道射灯光线与雾线。
  static void _drawFogLight(Canvas canvas, Color color, bool _) {
    final p = _stroke(color, 1.8);
    final housing = Path()
      ..moveTo(12, 6.5)
      ..lineTo(16, 6.5)
      ..arcToPoint(
        const Offset(16, 17.5),
        radius: const Radius.circular(5.5),
        clockwise: true,
      )
      ..lineTo(12, 17.5)
      ..close();
    canvas.drawPath(housing, p);
    for (final y in const [8.5, 12.0, 15.5]) {
      canvas.drawLine(
        Offset(9.5, y),
        Offset(3.5, y + 2.2),
        _stroke(color, 1.5),
      );
    }
    final fogSlash = Path()
      ..moveTo(6.6, 7.2)
      ..quadraticBezierTo(5.2, 9.8, 6.6, 12.4)
      ..quadraticBezierTo(8.0, 15.0, 6.6, 17.6);
    canvas.drawPath(fogSlash, _stroke(color, 1.4));
  }

  /// 行车记录仪图标：机身 + 镜头圈 + 录制状态红点。
  static void _drawDashcam(Canvas canvas, Color color, bool active) {
    final p = _stroke(color, 1.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2.5, 7, 13.5, 10),
        const Radius.circular(2.2),
      ),
      p,
    );
    final lens = Path()
      ..moveTo(16, 10)
      ..lineTo(21, 7.5)
      ..lineTo(21, 16.5)
      ..lineTo(16, 14)
      ..close();
    canvas.drawPath(lens, p);
    canvas.drawCircle(const Offset(9.2, 12), 2.3, _stroke(color, 1.5));
    if (active) {
      canvas.drawCircle(const Offset(13.2, 9.2), 1.5, Paint()..color = _red);
    }
  }

  /// 蓝牙互联图标。
  static void _drawBluetooth(Canvas canvas, Color color, bool _) {
    final rune = Path()
      ..moveTo(8, 8)
      ..lineTo(16.5, 16)
      ..lineTo(12, 20.5)
      ..lineTo(12, 3.5)
      ..lineTo(16.5, 8)
      ..lineTo(8, 16);
    canvas.drawPath(rune, _stroke(color, 1.8));
  }

  @override
  bool shouldRepaint(_FunctionStripPainter oldDelegate) =>
      oldDelegate.gripHeat != gripHeat ||
      oldDelegate.seatHeat != seatHeat ||
      oldDelegate.fogLight != fogLight ||
      oldDelegate.dashcam != dashcam ||
      oldDelegate.bluetooth != bluetooth;
}
