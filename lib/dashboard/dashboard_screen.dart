import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../device/mobile_device_telemetry_source.dart';
import 'cluster_sprite_atlas.dart';
import 'dashboard_painters.dart';
import 'function_icons_painter.dart';
import 'mqtt_config.dart';
import 'mqtt_telemetry_source.dart';
import 'telemetry_controller.dart';
import 'telemetry_snapshot.dart';
import 'site_speed_painter.dart';
import 'warning_icons_painter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.referencePreview = const bool.fromEnvironment('REFERENCE_PREVIEW'),
    this.playStartupSweep = false,
  });

  /// Fixed photograph values without device readings or simulation timers.
  final bool referencePreview;

  /// Plays the 368G ignition self-check sweep before settling to live state.
  final bool playStartupSweep;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TelemetryController controller;
  late final Listenable _repaintListenable;
  AnimationController? _sweepController;
  bool _sweeping = false;

  @override
  void initState() {
    super.initState();
    unawaited(ClusterSpriteAtlas.ensureLoaded());
    if (widget.playStartupSweep && !widget.referencePreview) {
      _sweeping = true;
      _sweepController =
          AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1450),
          )..addStatusListener((status) {
            if (status == AnimationStatus.completed && _sweeping) {
              _sweeping = false;
              if (mounted) setState(() {});
            }
          });
      _sweepController!.forward();
    }
    if (widget.referencePreview) {
      controller = TelemetryController(simulate: false)
        ..applySnapshot(
          const TelemetrySnapshot(
            speed: 0,
            rpm: 0,
            gear: 'T',
            coolantTempC: 60,
            fuel: .5,
            odo: '999999 km',
            tripA: '9999.9 km',
            tcs: 3,
            abs: 1,
            frontTireBar: 2.4,
            rearTireBar: 2.4,
          ),
        );
      _repaintListenable = Listenable.merge([
        controller,
        ClusterSpriteAtlas.revision,
      ]);
      return;
    }
    final mqttConfig = MqttConfig.fromEnvironment();
    controller = mqttConfig.enabled
        ? TelemetryController(
            simulate: true,
            source: createMqttTelemetrySource(mqttConfig),
            deviceSource: MobileDeviceTelemetrySource(),
          )
        : TelemetryController(deviceSource: MobileDeviceTelemetrySource());
    controller.addListener(_stopSweepOnInput);
    _repaintListenable = Listenable.merge([
      controller,
      ClusterSpriteAtlas.revision,
      ?_sweepController,
    ]);
  }

  void _stopSweepOnInput() {
    if (_sweeping && controller.throttlePressed) {
      _sweeping = false;
      _sweepController?.stop();
    }
  }

  @override
  void dispose() {
    controller.removeListener(_stopSweepOnInput);
    _sweepController?.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        child: AnimatedBuilder(
          animation: _repaintListenable,
          // Text and vector paths share one fixed coordinate system. The
          // surrounding FittedBox scales both together, including on devices
          // whose system accessibility setting requests larger text.
          builder: (context, _) => MediaQuery.withNoTextScaling(
            child: _ReferenceTft(
              controller: controller,
              referencePreview: widget.referencePreview,
              sweepProgress: _sweeping ? _sweepController?.value : null,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A single coordinate system keeps the paths, text, and touch areas together.
class _ReferenceTft extends StatelessWidget {
  const _ReferenceTft({
    required this.controller,
    required this.referencePreview,
    this.sweepProgress,
  });

  final TelemetryController controller;
  final bool referencePreview;
  final double? sweepProgress;

  @override
  Widget build(BuildContext context) {
    final sweeping = sweepProgress != null;
    final u = sweepProgress ?? 0.0;
    final sweepWave = !sweeping
        ? 0.0
        : u < 0.48
        ? Curves.easeOutCubic.transform(u / 0.48)
        : Curves.easeInOutCubic.transform(1.0 - (u - 0.48) / 0.52);

    final speed = sweeping
        ? (188 * sweepWave).round()
        : controller.speed.value.clamp(0, TelemetryController.maxSpeedKph);
    final displayRpm = sweeping ? 10.0 * sweepWave : controller.rpm.value;
    final displayFuel = !sweeping
        ? controller.fuel
        : u < 0.48
        ? sweepWave
        : ui.lerpDouble(1.0, controller.fuel, (u - 0.48) / 0.52)!;
    final displayTemp = !sweeping
        ? controller.coolantTempC
        : u < 0.48
        ? ui.lerpDouble(controller.coolantTempC, 120, sweepWave)!
        : ui.lerpDouble(120, controller.coolantTempC, (u - 0.48) / 0.52)!;
    final selfCheckAllOn = sweeping && u < 0.72;

    return SizedBox(
      key: const Key('tft-cluster'),
      width: 956,
      height: 540,
      child: CustomPaint(
        painter: SupersportClusterPainter(
          rpm: displayRpm,
          coolantTempC: displayTemp,
          fuel: displayFuel,
          sprites: ClusterSpriteAtlas.current,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _label(controller.clock, 40, 42, 29, width: 103),
            if (!referencePreview) ...[
              ClusterWarningBar(
                controller: controller,
                selfCheckAllOn: selfCheckAllOn,
              ),
              ClusterFunctionBar(selfCheckAllOn: selfCheckAllOn),
            ],
            _label('ODO', 644, 42, 29, width: 70),
            _label(
              controller.odo.split(' ').first,
              743,
              42,
              29,
              width: 128,
              key: const Key('odo-value'),
            ),
            _label('km', 878, 42, 22, width: 29),
            Positioned(
              left: 30,
              top: 131,
              width: 360,
              height: 96,
              child: Semantics(
                label: "${speed.toString().padLeft(3, '0')} km/h",
                child: CustomPaint(
                  key: const Key('speed-value'),
                  painter: SiteSpeedPainter(
                    speed: speed,
                    warning:
                        !sweeping && speed >= TelemetryController.maxSpeedKph,
                  ),
                ),
              ),
            ),
            _label('km/h', 430, 154, 22, width: 64, italic: true),
            _label(
              '平均车速',
              5,
              280,
              17,
              width: 68,
              font: 'NotoSansSC',
              bold: true,
            ),
            _label(
              '${controller.averageSpeedKph.round()} km/h',
              154,
              280,
              17,
              width: 57,
            ),
            _label(
              'TRIP',
              6,
              307,
              17,
              width: 40,
              color: const Color(0xFF090909),
            ),
            _label(
              controller.tripA,
              94,
              307,
              17,
              width: 86,
              color: const Color(0xFF090909),
            ),
            for (final mark in const [
              (8, '8', 651.0),
              (9, '9', 777.0),
              (10, '10', 880.0),
            ])
              _label(
                mark.$2,
                mark.$3,
                104,
                24,
                width: mark.$2.length * 19.0,
                scaleY: 0.78,
                italic: true,
                color: displayRpm >= mark.$1
                    ? const Color(0xFFFF4550)
                    : const Color(0xFFF00B18),
              ),
            _label('x 1000 rpm', 826, 190, 17, width: 98, italic: true),
            _label('${displayTemp.round()}', 773, 240, 19, width: 24),
            _label('°C', 806, 240, 19, width: 20, font: 'NotoSansSC'),
            for (final mark in const [
              (0, '0', 3.0, 422.0),
              (1, '1', 64.0, 422.0),
              (2, '2', 169.0, 422.0),
              (3, '3', 275.0, 422.0),
              (4, '4', 383.0, 422.0),
              (5, '5', 473.0, 373.0),
              (6, '6', 552.0, 323.0),
              (7, '7', 632.0, 275.0),
            ])
              _label(
                mark.$2,
                mark.$3,
                mark.$4,
                23,
                width: 19,
                scaleY: 0.78,
                italic: true,
                color: mark.$1 <= displayRpm
                    ? Colors.white
                    : const Color(0xFF777779),
              ),
            Positioned(
              left: 841,
              top: 324,
              width: 87,
              height: 90,
              child: Center(
                child: Semantics(
                  key: const Key('gear-value'),
                  label: controller.gear.value,
                  child: Text(
                    controller.gear.value,
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 68,
                      height: 1,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            _tire(442, 'FW', controller.frontTireBar),
            _tire(685, 'RW', controller.rearTireBar),
            Positioned(
              left: 841,
              top: 324,
              width: 87,
              height: 90,
              child: Listener(
                key: const Key('throttle-hit-target'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => controller.setThrottlePressed(true),
                onPointerUp: (_) => controller.setThrottlePressed(false),
                onPointerCancel: (_) => controller.setThrottlePressed(false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: controller.toggleDriveMode,
                  onLongPress: () {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tire(double x, String axle, double bar) => Positioned.fill(
    child: Stack(
      children: [
        _label(axle, x, 519, 22, width: 34),
        _label(bar.toStringAsFixed(1), x + 40, 519, 22, width: 31),
        _label('Bar', x + 72, 519, 14, width: 24),
        _label('30', x + 100, 519, 22, width: 25),
        _label('°C', x + 125, 519, 14, width: 17, font: 'NotoSansSC'),
      ],
    ),
  );

  // Measure the bundled font's real baseline, then stretch only its width to
  // the SVG's ink width. Android and desktop use the same bundled font files.
  Widget _label(
    String value,
    double x,
    double baseline,
    double size, {
    required double width,
    double scaleY = 1.0,
    Color color = const Color(0xFFF1F1F1),
    String font = 'Michroma',
    bool italic = false,
    bool bold = false,
    Key? key,
  }) {
    final style = TextStyle(
      fontFamily: font,
      fontSize: size,
      height: 1,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    final metrics = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final top =
        baseline -
        metrics.computeDistanceToActualBaseline(TextBaseline.alphabetic) *
            scaleY;
    final sx = metrics.width > 0 ? width / metrics.width : 1.0;
    metrics.dispose();
    return Positioned(
      left: x,
      top: top,
      child: Transform(
        alignment: Alignment.topLeft,
        transform: Matrix4.diagonal3Values(sx, scaleY, 1),
        child: Text(
          value,
          key: key,
          style: style,
          maxLines: 1,
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
