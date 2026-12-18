import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../dashboard/dashboard_screen.dart';

/// 升仕 368G 原厂 TFT 开机迎宾动画：居中品牌标识流光展开后平滑进入仪表自检扫表。
class ZontesBootScreen extends StatefulWidget {
  const ZontesBootScreen({
    super.key,
    this.dashboard = const DashboardScreen(playStartupSweep: true),
  });

  final Widget dashboard;

  @override
  State<ZontesBootScreen> createState() => _ZontesBootScreenState();
}

class _ZontesBootScreenState extends State<ZontesBootScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _showDashboard = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1850),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _enterDashboard();
          }
        });
    _controller.forward();
  }

  void _enterDashboard() {
    if (_showDashboard || !mounted) return;
    setState(() => _showDashboard = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _showDashboard
            ? KeyedSubtree(
                key: const ValueKey('dashboard'),
                child: widget.dashboard,
              )
            : GestureDetector(
                key: const ValueKey('zontes-boot'),
                behavior: HitTestBehavior.opaque,
                onTap: _enterDashboard,
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 956,
                      height: 540,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) =>
                            _BootEmblemStage(progress: _controller.value),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BootEmblemStage extends StatelessWidget {
  const _BootEmblemStage({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final fadeIn = Curves.easeOutCubic.transform(
      (progress / 0.24).clamp(0.0, 1.0),
    );
    final fadeOut = progress < 0.80
        ? 1.0
        : 1.0 -
              Curves.easeIn.transform(
                ((progress - 0.80) / 0.20).clamp(0.0, 1.0),
              );
    final opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);
    final scale =
        0.94 +
        0.06 * Curves.easeOutQuart.transform((progress / 0.45).clamp(0.0, 1.0));
    final badgeOpacity =
        Curves.easeOut.transform(((progress - 0.26) / 0.24).clamp(0.0, 1.0)) *
        fadeOut;

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _BootBackdropPainter(progress: progress)),
        ),
        Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) {
                    final sweepCenter = -0.3 + progress * 1.6;
                    return LinearGradient(
                      colors: const [
                        Color(0xFFB4B6BA),
                        Color(0xFFFFFFFF),
                        Color(0xFFFFD8A6),
                        Color(0xFFFFFFFF),
                        Color(0xFFB4B6BA),
                      ],
                      stops: [
                        (sweepCenter - 0.24).clamp(0.0, 1.0),
                        (sweepCenter - 0.08).clamp(0.0, 1.0),
                        sweepCenter.clamp(0.0, 1.0),
                        (sweepCenter + 0.08).clamp(0.0, 1.0),
                        (sweepCenter + 0.24).clamp(0.0, 1.0),
                      ],
                    ).createShader(bounds);
                  },
                  child: const Text(
                    'ZONTES',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 64,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 14,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: badgeOpacity,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform(
                        transform: Matrix4.skewX(-0.18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF9200), Color(0xFFFF5900)],
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            '368G',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 4,
                              color: Color(0xFF090909),
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'ADVENTURE · CVT',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 16,
                          letterSpacing: 4,
                          color: Color(0xFF989A9E),
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BootBackdropPainter extends CustomPainter {
  const _BootBackdropPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.black, BlendMode.src);

    final fadeOut = progress < 0.80
        ? 1.0
        : 1.0 -
              Curves.easeIn.transform(
                ((progress - 0.80) / 0.20).clamp(0.0, 1.0),
              );
    final expand = Curves.easeOutCubic.transform(
      (progress / 0.36).clamp(0.0, 1.0),
    );
    final cx = size.width / 2;
    final halfSpan = 340.0 * expand;

    // 上下呼应仪表盘分隔金线的启动流光束。
    for (final dy in const [-112.0, 112.0]) {
      final y = size.height / 2 + dy;
      final rect = Rect.fromLTWH(
        cx - halfSpan,
        y - 2,
        math.max(1, halfSpan * 2),
        4,
      );
      final shader = LinearGradient(
        colors: [
          const Color(0x00A15D00),
          Color(0xBBFA9200).withValues(alpha: 0.65 * fadeOut),
          Color(0xFFFFD18A).withValues(alpha: 0.95 * fadeOut),
          Color(0xBBFA9200).withValues(alpha: 0.65 * fadeOut),
          const Color(0x00A15D00),
        ],
        stops: const [0.0, 0.28, 0.5, 0.72, 1.0],
      ).createShader(rect);

      canvas.drawLine(
        Offset(cx - halfSpan, y),
        Offset(cx + halfSpan, y),
        Paint()
          ..shader = shader
          ..strokeWidth = 3.2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawLine(
        Offset(cx - halfSpan, y),
        Offset(cx + halfSpan, y),
        Paint()
          ..shader = shader
          ..strokeWidth = 1.4,
      );
    }

    // 品牌标识上方的极简折线徽标轮廓（对应 368G 硬派棱角风格）。
    final crestOpacity =
        Curves.easeOut.transform((progress / 0.28).clamp(0.0, 1.0)) * fadeOut;
    if (crestOpacity > 0.01) {
      final wing = Path()
        ..moveTo(cx - 88, 194)
        ..lineTo(cx - 24, 174)
        ..lineTo(cx, 184)
        ..lineTo(cx + 24, 174)
        ..lineTo(cx + 88, 194)
        ..lineTo(cx + 66, 198)
        ..lineTo(cx + 22, 184)
        ..lineTo(cx, 193)
        ..lineTo(cx - 22, 184)
        ..lineTo(cx - 66, 198)
        ..close();
      canvas.drawPath(
        wing,
        Paint()
          ..color = const Color(0xFFFF9200).withValues(alpha: crestOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(_BootBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
