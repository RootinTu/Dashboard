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
            rpm: 5,
            gear: 'N',
            coolantTempC: 60,
            odo: '999999 km',
            tripA: '99999.9 km',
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
    left: 52,
    top: 11,
    child: Text(controller.clock, style: clusterText(20)),
  );

  Widget _odometer() => Positioned(
    right: 50,
    top: 11,
    child: SizedBox(
      width: 246,
      height: 19,
      child: FittedBox(
        fit: BoxFit.fill,
        child: Text('ODO ${controller.odo}', style: clusterText(18)),
      ),
    ),
  );

  Widget _speed(int speed) => Positioned(
    left: 28,
    top: 101,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '${speed.toString().padLeft(3, '0')} km/h',
          child: CustomPaint(
            key: const Key('speed-value'),
            size: const Size(294, 64),
            painter: ReferenceSpeedPainter(
              speed: speed,
              warning: speed >= TelemetryController.maxSpeedKph,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 38, top: 3),
          child: Text('km/h', style: clusterText(14, italic: true, spacing: 2)),
        ),
      ],
    ),
  );

  Widget _averageSpeed() => Positioned(
    left: 9,
    top: 197,
    width: 177,
    child: Row(
      children: [
        Text('平均时速', style: chineseClusterText(12)),
        const Spacer(),
        Text('125', style: clusterText(12)),
        const SizedBox(width: 11),
        Text('km/h', style: clusterText(8)),
      ],
    ),
  );

  Widget _trip() => Positioned(
    left: 9,
    top: 213,
    child: Row(
      children: [
        Text('TRIP', style: clusterText(11, color: Colors.black)),
        const SizedBox(width: 27),
        Text(controller.tripA, style: clusterText(11, color: Colors.black)),
      ],
    ),
  );

  Widget _temperature() => Positioned(
    right: 105,
    top: 167,
    width: 48,
    child: Align(
      alignment: Alignment.centerRight,
      child: Text(
        '${controller.coolantTempC.round()}°C',
        style: clusterText(10),
      ),
    ),
  );

  Widget _gear() => Positioned(
    right: 12,
    top: 193,
    width: 111,
    height: 92,
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: clusterGreen,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Semantics(
        key: const Key('gear-value'),
        label: controller.gear.value,
        child: controller.gear.value == 'N'
            ? const CustomPaint(
                size: Size(94, 78),
                painter: ReferenceNeutralPainter(),
              )
            : Text(
                controller.gear.value,
                style: clusterText(78, color: Colors.black, spacing: -4),
              ),
      ),
    ),
  );

  Widget _gearTouchLayer() => Positioned(
    right: 12,
    top: 193,
    width: 111,
    height: 92,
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
    top: 353,
    height: 34,
    child: Stack(
      children: [
        _statusColumn(120, 22, 'P', '3'),
        _statusColumn(171, 32, 'EB', '3'),
        _statusColumn(222, 55, 'TCS', '${controller.tcs}'),
        _statusColumn(287, 110, 'ABS', controller.abs > 0 ? 'ON ROAD' : 'OFF'),
        Positioned(
          left: 470,
          top: 0,
          width: 180,
          height: 34,
          child: _tireColumn(),
        ),
      ],
    ),
  );

  Widget _statusColumn(double left, double width, String title, String value) =>
      Positioned(
        left: left,
        top: 0,
        width: width,
        height: 34,
        child: Column(
          children: [
            Text(title, style: clusterText(14)),
            const SizedBox(height: 5),
            FittedBox(child: Text(value, style: clusterText(14))),
          ],
        ),
      );

  Widget _tireColumn() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 13,
        child: FittedBox(
          fit: BoxFit.fill,
          child: Text(
            'FW  ${controller.frontTireBar.toStringAsFixed(1)}Bar 30°C',
            style: clusterText(14),
          ),
        ),
      ),
      const SizedBox(height: 6),
      SizedBox(
        height: 13,
        child: FittedBox(
          fit: BoxFit.fill,
          child: Text(
            'RW  ${controller.rearTireBar.toStringAsFixed(1)}Bar 30°C',
            style: clusterText(14),
          ),
        ),
      ),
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
