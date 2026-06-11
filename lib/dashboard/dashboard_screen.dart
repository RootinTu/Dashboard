import 'package:flutter/material.dart';

import '../device/mobile_device_telemetry_source.dart';
import 'dashboard_painters.dart';
import 'mqtt_config.dart';
import 'mqtt_telemetry_source.dart';
import 'telemetry_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TelemetryController controller;

  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050607),
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => _TftCluster(controller: controller),
          ),
        ),
      ),
    );
  }
}

class _TftCluster extends StatelessWidget {
  const _TftCluster({required this.controller});

  final TelemetryController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('tft-cluster'),
      width: 768,
      height: 370,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(29),
        border: Border.all(color: const Color(0xFF697276), width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF343B3E), Color(0xFF111617), Color(0xFF050707)],
          stops: [0, 0.07, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xE6000000),
            blurRadius: 26,
            spreadRadius: 7,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: ClusterSurfacePainter(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _topBar(),
              _tachometer(),
              _speed(),
              _gearThrottleHitTarget(),
              _gear(),
              _dataRail(),
              _statusRail(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Positioned(
      left: 50,
      right: 50,
      top: 25,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(controller.clock, style: numericText(15, color: Colors.white)),
          telemetryText(
            'ODO  ${controller.odo}',
            size: 14,
            color: Colors.white,
            spacing: 0.8,
          ),
        ],
      ),
    );
  }

  Widget _tachometer() {
    return Positioned(
      left: 42,
      top: 55,
      width: 676,
      height: 78,
      child: CustomPaint(
        painter: LinearTachometerPainter(
          rpm: controller.rpm.value,
          numberStyle: numericText(
            15,
            color: Colors.white,
            italic: true,
            weight: FontWeight.w500,
          ),
          captionStyle: englishText(
            7,
            color: Colors.white70,
            weight: FontWeight.w500,
          ),
          captionNumberStyle: numericText(
            7,
            color: Colors.white70,
            weight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _speed() {
    return Positioned(
      left: 75,
      top: 135,
      width: 280,
      height: 102,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 200,
            child: Transform.scale(
              scaleX: 1.08,
              alignment: Alignment.bottomLeft,
              child: Text(
                '${controller.speed.value}',
                key: const Key('speed-value'),
                style: speedText(98),
                maxLines: 1,
                overflow: TextOverflow.visible,
              ),
            ),
          ),
          const SizedBox(width: 30),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'km/h',
              style: englishText(
                12,
                color: Colors.white70,
                italic: true,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gear() {
    return Positioned(
      right: 48,
      top: 125,
      width: 120,
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GEAR',
            style: englishText(10, color: Colors.white70, spacing: 1.0),
          ),
          const SizedBox(height: 2),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPressStart: (_) => controller.requestUpshift(),
            onLongPressEnd: (_) => controller.cancelUpshift(),
            onLongPressCancel: () => controller.cancelUpshift(),
            child: Text(
              controller.gear.value,
              key: const Key('gear-value'),
              style: gearText(68),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gearThrottleHitTarget() {
    return Positioned(
      right: 58,
      top: 125,
      width: 120,
      height: 120,
      child: Listener(
        onPointerDown: (_) => controller.setThrottlePressed(true),
        onPointerUp: (_) => controller.setThrottlePressed(false),
        onPointerCancel: (_) => controller.setThrottlePressed(false),
        behavior: HitTestBehavior.opaque,
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _dataRail() {
    return Positioned(
      left: 42,
      top: 245,
      width: 676,
      height: 68,
      child: CustomPaint(
        painter: DataRailPainter(),
        child: Stack(
          children: [
            Positioned(
              left: 32,
              top: 14,
              child: _metric('TRIP A', controller.tripA),
            ),
            Positioned(
              left: 184,
              top: 14,
              child: _metric('RANGE', controller.range),
            ),
            Positioned(
              left: 376,
              top: 12,
              width: 260,
              child: Column(
                children: [
                  _gauge(
                    iconAsset: 'lib/icon/oil.png',
                    low: 'E',
                    high: 'F',
                    value: controller.fuel,
                  ),
                  const SizedBox(height: 9),
                  _gauge(
                    iconAsset: 'lib/icon/water_temp.png',
                    low: 'C',
                    high: 'H',
                    value: controller.engineTemp,
                    redAtEnd: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: englishText(8, color: Colors.white70)),
        const SizedBox(height: 6),
        telemetryText(value, size: 18, color: Colors.white),
      ],
    );
  }

  Widget _gauge({
    required String iconAsset,
    required String low,
    required String high,
    required double value,
    bool redAtEnd = false,
  }) {
    return Row(
      children: [
        Image.asset(iconAsset, width: 17, height: 17, color: Colors.white),
        const SizedBox(width: 10),
        Text(low, style: englishText(11, color: Colors.white70)),
        const SizedBox(width: 13),
        Expanded(
          child: SizedBox(
            height: 5,
            child: CustomPaint(
              painter: SegmentedGaugePainter(value: value, redAtEnd: redAtEnd),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(high, style: englishText(11, color: Colors.white70)),
      ],
    );
  }

  Widget _statusRail() {
    return Positioned(
      left: 42,
      top: 317,
      width: 676,
      height: 43,
      child: Row(
        children: [
          SizedBox(
            width: 113,
            child: _status('MODE', controller.mode, valueColor: apexCyan),
          ),
          const _Divider(),
          SizedBox(width: 65, child: _status('TCS', '${controller.tcs}')),
          const _Divider(),
          SizedBox(width: 65, child: _status('ABS', '${controller.abs}')),
          const _Divider(),
          SizedBox(
            width: 210,
            height: 43,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: _status('FRONT', '${controller.frontTireBar} bar'),
                  ),
                ),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: Image(
                    image: AssetImage('lib/icon/tire_pressure.png'),
                    color: Colors.white70,
                    fit: BoxFit.contain,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _status('REAR', '${controller.rearTireBar} bar'),
                  ),
                ),
              ],
            ),
          ),
          const _Divider(),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _status('AMBIENT', '${controller.ambientTemp} °C'),
                const SizedBox(width: 18),
                const Icon(Icons.cloud_outlined, color: Colors.white, size: 21),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(
    String label,
    String value, {
    Color valueColor = Colors.white,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: englishText(7, color: Colors.white54)),
        const SizedBox(height: 4),
        telemetryText(value, size: 11, color: valueColor),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 29, color: const Color(0xFF283033));
  }
}

TextStyle englishText(
  double size, {
  Color color = Colors.white,
  double spacing = 0.2,
  bool italic = false,
  FontWeight weight = FontWeight.w500,
}) {
  return TextStyle(
    fontFamily: 'Orbitron',
    fontSize: size,
    color: color,
    letterSpacing: spacing,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontWeight: weight,
    height: 1,
  );
}

TextStyle numericText(
  double size, {
  Color color = Colors.white,
  double spacing = 0.2,
  bool italic = false,
  FontWeight weight = FontWeight.w400,
}) {
  return TextStyle(
    fontFamily: 'Michroma',
    fontSize: size,
    color: color,
    letterSpacing: spacing,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontWeight: weight,
    height: 1,
  );
}

TextStyle speedText(double size) {
  return TextStyle(
    fontFamily: 'Michroma',
    fontSize: size,
    color: Colors.white,
    height: 0.9,
    letterSpacing: -5,
    fontStyle: FontStyle.italic,
    shadows: const [
      Shadow(color: Color(0x6600D9FF), blurRadius: 8),
      Shadow(color: Color(0xAA000000), blurRadius: 2, offset: Offset(0, 2)),
    ],
  );
}

TextStyle gearText(double size) {
  return TextStyle(
    fontFamily: 'Orbitron',
    fontSize: size,
    color: apexGreen,
    fontWeight: FontWeight.w400,
    height: 0.82,
  );
}

Widget telemetryText(
  String value, {
  required double size,
  Color color = Colors.white,
  double spacing = 0.2,
  bool italic = false,
}) {
  final spans = <InlineSpan>[];
  final numberPattern = RegExp(r'\d+(?:\.\d+)?');
  var cursor = 0;

  for (final match in numberPattern.allMatches(value)) {
    if (match.start > cursor) {
      spans.add(
        TextSpan(
          text: value.substring(cursor, match.start),
          style: englishText(
            size,
            color: color,
            spacing: spacing,
            italic: italic,
          ),
        ),
      );
    }
    spans.add(
      TextSpan(
        text: match.group(0),
        style: numericText(
          size,
          color: color,
          spacing: spacing,
          italic: italic,
        ),
      ),
    );
    cursor = match.end;
  }

  if (cursor < value.length) {
    spans.add(
      TextSpan(
        text: value.substring(cursor),
        style: englishText(
          size,
          color: color,
          spacing: spacing,
          italic: italic,
        ),
      ),
    );
  }

  return Text.rich(TextSpan(children: spans));
}
