import 'package:flutter/material.dart';

import '../device/mobile_device_telemetry_source.dart';
import 'dashboard_painters.dart';
import 'mqtt_config.dart';
import 'mqtt_telemetry_source.dart';
import 'telemetry_controller.dart';
import 'telemetry_snapshot.dart';
import 'reference_digits.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.referencePreview = const bool.fromEnvironment('REFERENCE_PREVIEW'),
  });

  /// Fixed photograph values without device readings or simulation timers.
  final bool referencePreview;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TelemetryController controller;

  @override
  void initState() {
    super.initState();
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
  }

  @override
  void dispose() {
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
          animation: controller,
          // Text and vector paths share one fixed coordinate system. The
          // surrounding FittedBox scales both together, including on devices
          // whose system accessibility setting requests larger text.
          builder: (context, _) => MediaQuery.withNoTextScaling(
            child: _ReferenceTft(controller: controller),
          ),
        ),
      ),
    ),
  );
}

class _ReferenceTft extends StatelessWidget {
  const _ReferenceTft({required this.controller});

  final TelemetryController controller;

  @override
  Widget build(BuildContext context) {
    final speed = controller.speed.value.clamp(
      0,
      TelemetryController.maxSpeedKph,
    );
    return SizedBox(
      key: const Key('tft-cluster'),
      width: 800,
      height: 480,
      child: Center(
        child: SizedBox(
          width: 800,
          height: 390,
          child: CustomPaint(
            painter: SupersportClusterPainter(
              rpm: controller.rpm.value,
              coolantTempC: controller.coolantTempC,
              fuel: controller.fuel,
            ),
            child: Stack(
              children: [
                _clock(),
                _odometer(),
                _speed(speed),
                _averageSpeed(),
                _trip(),
                _temperature(),
                _gear(),
                _bottomReadouts(),
                _gearTouchLayer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _clock() => Positioned(
    left: 31,
    top: 12,
    child: Text(controller.clock, style: clusterText(17.9, spacing: 3.5)),
  );

  // The cluster sets its numerals wider than any installed face, so each run
  // is placed at its measured x and stretched horizontally to the ink width
  // the photograph shows.
  Widget _odometer() => Positioned(
    left: 0,
    top: 12,
    width: 800,
    height: 26,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 539,
          top: 0,
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: Matrix4.diagonal3Values(1.2, 1, 1),
            child: Text('ODO', style: clusterText(16.4, spacing: -0.15)),
          ),
        ),
        Positioned(
          left: 623,
          top: 3,
          child: Semantics(
            label: controller.odo,
            child: CustomPaint(
              key: const Key('odo-value'),
              size: const Size(108, 14),
              painter: ReferenceOdoPainter(
                value: controller.odo.split(' ').first,
              ),
            ),
          ),
        ),
        Positioned(
          left: 737,
          top: 1,
          child: Transform(
            alignment: Alignment.topLeft,
            transform: Matrix4.diagonal3Values(0.79, 1, 1),
            child: Text('km', style: clusterText(19, spacing: 1.2)),
          ),
        ),
      ],
    ),
  );

  Widget _speed(int speed) => Positioned(
    left: 30,
    top: 96,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '${speed.toString().padLeft(3, '0')} km/h',
          child: CustomPaint(
            key: const Key('speed-value'),
            size: const Size(293, 90),
            painter: ReferenceSpeedPainter(
              speed: speed,
              warning: speed >= TelemetryController.maxSpeedKph,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 38),
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: Matrix4.identity()
              ..translate(0.0, -1.0)
              ..scale(0.9, 1.0, 1.0),
            child: Text(
              'km/h',
              style: clusterText(17.5, italic: true, spacing: 2),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _averageSpeed() => Positioned(
    left: 4,
    top: 187,
    child: SizedBox(
      width: 200,
      height: 20,
      child: Stack(
        children: [
          Positioned(
            left: -1,
            top: 3,
            child: Transform(
              alignment: Alignment.topLeft,
              transform: Matrix4.diagonal3Values(1, 0.79, 1),
              child: const Text('平均时速', style: TextStyle(
                fontFamily: 'NotoSansSC',
                color: Colors.white,
                fontWeight: FontWeight.w400,
                height: 1,
                fontSize: 14.5,
              )),
            ),
          ),
          Positioned(
            left: 126,
            top: 2,
            child: Text(
              '${controller.averageSpeedKph.round()}',
              style: clusterText(12.5),
            ),
          ),
          Positioned(
            left: 143,
            top: 4,
            child: Text('km/h', style: clusterText(10.5, italic: true)),
          ),
        ],
      ),
    ),
  );

  Widget _trip() => Positioned(
    left: 0,
    top: 209,
    child: SizedBox(
      width: 210,
      height: 15,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The photograph sets the word tall and narrow, so the run is laid
          // out at full size and squeezed horizontally.
          Positioned(
            left: 8,
            top: 2.5,
            child: Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.diagonal3Values(.62, .8, 1),
              child: Text('TRIP', style: clusterText(13, color: Colors.black)),
            ),
          ),
          Positioned(
            left: 76,
            top: 2,
            child: Text(
              controller.tripA,
              style: clusterText(10, color: Colors.black, spacing: 2.2),
            ),
          ),
        ],
      ),
    ),
  );

  // Michroma has no degree sign, so the marker is a drawn ring: a text
  // fallback would sit on the baseline and read as a lowercase o.
  Widget _temperature() => Positioned(
    left: 647,
    top: 163,
    child: Row(
      children: [
        Text(
          '${controller.coolantTempC.round()}',
          style: clusterText(9.8, spacing: 3.4),
        ),
        const SizedBox(width: 4.4),
        Transform.translate(
          offset: const Offset(0, -3.2),
          child: Container(
            width: 5.2,
            height: 5.2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE6E4E7), width: 1.2),
            ),
          ),
        ),
        const SizedBox(width: 2.6),
        Text('C', style: clusterText(9.8)),
      ],
    ),
  );

  Widget _gear() => Positioned(
    left: 705,
    top: 233,
    width: 74,
    height: 66,
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF16191D),
        border: Border.all(color: const Color(0xFF9C9A9D), width: 1.6),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Semantics(
        key: const Key('gear-value'),
        label: controller.gear.value,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(1, 0.878, 1),
          child: Text(
            controller.gear.value,
            style: clusterText(62, spacing: -1).copyWith(
              fontFamily: 'Orbitron',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _gearTouchLayer() => Positioned(
    left: 705,
    top: 233,
    width: 74,
    height: 66,
    child: Listener(
      key: const Key('throttle-hit-target'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => controller.setThrottlePressed(true),
      onPointerUp: (_) => controller.setThrottlePressed(false),
      onPointerCancel: (_) => controller.setThrottlePressed(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPressStart: (_) => controller.requestUpshift(),
        onLongPressEnd: (_) => controller.cancelUpshift(),
        onLongPressCancel: controller.cancelUpshift,
      ),
    ),
  );

  // Fixed photograph anchors avoid flex/font metrics moving adjacent readouts.
  Widget _bottomReadouts() => Positioned(
    left: 0,
    right: 0,
    top: 360,
    height: 18,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _tireBlock(0, 'FW', controller.frontTireBar),
        _tireBlock(205, 'RW', controller.rearTireBar),
      ],
    ),
  );

  Widget _tireRun(
    String text,
    double left,
    double top,
    double size, {
    double sx = 1,
    double spacing = 0,
    double bold = 0,
  }) => Positioned(
    left: left,
    top: top,
    child: Transform(
      alignment: Alignment.centerLeft,
      transform: Matrix4.diagonal3Values(sx, 1, 1),
      child: Text(
        text,
        style: bold <= 0
            ? clusterText(size, spacing: spacing)
            : clusterText(size, spacing: spacing).copyWith(
                shadows: [
                  Shadow(
                    color: const Color(0xFFE8E6E9),
                    offset: Offset(bold, 0),
                    blurRadius: 0.4,
                  ),
                ],
              ),
      ),
    ),
  );

  Widget _tireBlock(double dx, String axle, double bar) => Stack(
    clipBehavior: Clip.none,
    children: [
      _tireRun(axle, 370 + dx, 0.5, 12.9, sx: 1.17, spacing: 1.7),
      _tireRun(bar.toStringAsFixed(1), 422 + dx, 0.5, 12.9, sx: 1.39),
      _tireRun('Bar', 445 + dx, 3.2, 9.7, sx: 1.57, spacing: 1.6),
      _tireRun('30', 496 + dx, 0.5, 12.9, sx: 1.39),
      Positioned(
        left: 529.5 + dx,
        top: 4,
        child: Container(
          width: 4.4,
          height: 4.4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE8E6E9), width: 1),
          ),
        ),
      ),
      _tireRun('C', 534 + dx, 4.8, 10.1, spacing: 0),
    ],
  );

}

TextStyle clusterText(
  double size, {
  Color color = Colors.white,
  bool italic = false,
  double spacing = 0,
}) => TextStyle(
  fontFamily: 'Michroma',
  fontSize: size,
  color: color,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  letterSpacing: spacing,
  height: 1,
);

TextStyle chineseClusterText(double size) => const TextStyle(
  fontFamily: 'NotoSansSC',
  color: Colors.white,
  fontWeight: FontWeight.w400,
  height: 1,
).copyWith(fontSize: size);
