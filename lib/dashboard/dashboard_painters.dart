import 'package:flutter/material.dart';

import 'site_cluster_geometry.dart';

/// Native Canvas reconstruction of the current web cluster (956 × 540).
class SupersportClusterPainter extends CustomPainter {
  const SupersportClusterPainter({
    required this.rpm,
    required this.coolantTempC,
    this.fuel = 1,
  });

  final double rpm;
  final double coolantTempC;
  final double fuel;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 956, size.height / 540);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 956, 540));
    canvas.drawColor(Colors.black, BlendMode.src);
    paintSiteClusterGeometry(canvas, fuel, rpm);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SupersportClusterPainter oldDelegate) =>
      oldDelegate.rpm != rpm ||
      oldDelegate.coolantTempC != coolantTempC ||
      oldDelegate.fuel != fuel;
}
