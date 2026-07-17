import 'package:flutter/material.dart';

import '../device/mobile_device_telemetry_source.dart';
import 'dashboard_painters.dart';
import 'mqtt_config.dart';
import 'mqtt_telemetry_source.dart';
import 'telemetry_controller.dart';

const _labelOdo = '\u603B\u91CC\u7A0B';
const _labelTrip = '\u91CC\u7A0B 1';
const _labelRange = '\u7EED\u822A\u91CC\u7A0B';
const _labelBattery = '\u84C4\u7535\u6C60\u7535\u538B';
const _labelFrontTire = '\u524D\u8F6E';
const _labelRearTire = '\u540E\u8F6E';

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
      backgroundColor: const Color(0xFF020303),
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => _ReferenceTft(controller: controller),
          ),
        ),
      ),
    );
  }
}

class _ReferenceTft extends StatelessWidget {
  const _ReferenceTft({required this.controller});

  final TelemetryController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('tft-cluster'),
      width: 800,
      height: 480,
      decoration: BoxDecoration(
        color: const Color(0xFF050707),
        boxShadow: const [
          BoxShadow(
            color: Color(0xD9000000),
            blurRadius: 24,
            spreadRadius: 7,
            offset: Offset(0, 13),
          ),
        ],
      ),
      child: CustomPaint(
        painter: ClusterSurfacePainter(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _topStatus(),
              _tachometer(),
            _gear(),
            _leftGauges(),
            _speed(),
            _connectionStatus(),
            _bottomPanel(),
            _gearTouchLayer(),
          ],
        ),
      ),
    );
  }

  Widget _topStatus() {
    return Positioned(
      left: 39,
      right: 8,
      top: 8,
      height: 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          telemetryText('27\u00B0C', size: 22, color: referenceWhite),
          const Spacer(),
          _pill('ABS', referenceYellow),
          const SizedBox(width: 13),
          _pill('TC', referenceYellow),
          const SizedBox(width: 13),
          const Icon(
            Icons.warning_amber_rounded,
            color: referenceRed,
            size: 25,
          ),
          const Spacer(),
          const Icon(
            Icons.engineering_outlined,
            color: referenceYellow,
            size: 25,
          ),
          const SizedBox(width: 14),
          const Icon(Icons.oil_barrel, color: referenceRed, size: 23),
          const SizedBox(width: 38),
          Text(controller.clock, style: numericText(22, color: referenceWhite)),
        ],
      ),
    );
  }

  Widget _pill(String value, Color color) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        value,
        style: englishText(
          8,
          color: color,
          spacing: -0.6,
          weight: FontWeight.w700,
        ),
      ),
    );
  }

  // 档位：实现了右下角线框包围和淡色背景
  Widget _gear() {
    return Positioned(
      left: 0,
      top: 45,
      width: 112,
      height: 104,
      child: Container(
        decoration: BoxDecoration(
          color: referenceCyanSoft.withValues(alpha: 0),
          border: Border(
            bottom: BorderSide(
              color: referenceCyanSoft.withValues(alpha: 0),
              width: 2,
            ), // 底部边线
            right: BorderSide(
              color: referenceCyanSoft.withValues(alpha: 0),
              width: 2,
            ), // 右侧边线
          ),
          borderRadius: const BorderRadius.only(
            bottomRight: Radius.circular(16), // 圆润拐角
          ),
        ),
        padding: const EdgeInsets.only(left: 18, top: 16),
        alignment: Alignment.topLeft,
        child: Text(
          controller.gear.value,
          key: const Key('gear-value'),
          style: gearText(68),
        ),
      ),
    );
  }

  Widget _gearTouchLayer() {
    return Positioned(
      left: 0,
      top: 45,
      width: 112,
      height: 104,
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
          onLongPressCancel: () => controller.cancelUpshift(),
        ),
      ),
    );
  }

  Widget _tachometer() {
    return Positioned(
      left: 0,
      top: 68,
      width: 800,
      height: 180,
      child: CustomPaint(
        painter: ReferenceTachometerPainter(
          rpm: controller.rpm.value,
          numberStyle: numericText(
            18,
            color: referenceWhite,
            italic: true,
            weight: FontWeight.w700,
          ),
          captionStyle: englishText(
            10,
            color: referenceCyan,
            italic: true,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _leftGauges() {
    return Positioned(
      left: 135,
      top: 218,
      width: 278,
      height: 90,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _linearGauge(
            iconAsset: 'lib/icon/water_temp.png',
            value: controller.engineTemp,
            valueText: '${controller.coolantTempC.round()}\u00B0C',
          ),
          const SizedBox(height: 16),
          Transform.translate(
            offset: const Offset(-39, 0),
            child: _linearGauge(
              iconAsset: 'lib/icon/oil.png',
              value: controller.fuel,
              valueText: '${controller.fuelPercent.round()}%',
              iconColor: referenceYellow,
            ),
          ),
        ],
      ),
    );
  }

  Widget _linearGauge({
    required String iconAsset,
    required double value,
    required String valueText,
    Color iconColor = referenceWhite,
  }) {
    return Row(
      children: [
        Image.asset(iconAsset, width: 24, height: 24, color: iconColor),
        const SizedBox(width: 18),
        SizedBox(
          width: 176,
          height: 8,
          child: CustomPaint(painter: ReferenceGaugePainter(value: value)),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 48,
          child: Text(
            valueText,
            textAlign: TextAlign.right,
            style: numericText(11, color: referenceWhite.withValues(alpha: .9)),
          ),
        ),
      ],
    );
  }

  Widget _speed() {
    final speed = controller.speed.value.clamp(
      0,
      TelemetryController.maxSpeedKph,
    );
    final atTopSpeed = speed >= TelemetryController.maxSpeedKph;

    return Positioned(
      right: 4,
      top: 218,
      width: 132,
      height: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: 84,
            child: FittedBox(
              alignment: Alignment.centerRight,
              fit: BoxFit.contain,
              child: Text(
                '$speed',
                key: const Key('speed-value'),
                maxLines: 1,
                style: speedText(
                  96,
                  color: atTopSpeed ? referenceRed : referenceWhite,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Text(
              'km/h',
              style: englishText(
                17,
                color: referenceWhite,
                italic: true,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectionStatus() {
    return Positioned(
      left: 350,
      top: 356,
      width: 100,
      height: 32,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sync, color: referenceWhite, size: 25),
          const SizedBox(width: 9),
          Text(
            'ON',
            style: englishText(
              18,
              color: referenceWhite,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomPanel() {
    final voltage = controller.batteryVoltageV?.toStringAsFixed(1) ?? '12.1';

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 87,
      child: CustomPaint(
        painter: BottomInfoPanelPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 14, 24, 10),
          child: Row(
            children: [
              Expanded(child: _bottomMetric(_labelOdo, '1km')),
              const _BottomDivider(),
              Expanded(child: _bottomMetric(_labelTrip, controller.tripA)),
              const _BottomDivider(),
              Expanded(child: _bottomMetric(_labelRange, controller.range)),
              const _BottomDivider(),
              Expanded(child: _bottomMetric(_labelBattery, '${voltage}v')),
              const _BottomDivider(),
              SizedBox(
                width: 164,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _tireValue(_labelFrontTire, controller.frontTireBar),
                    const SizedBox(height: 10),
                    _tireValue(_labelRearTire, controller.rearTireBar),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomMetric(String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: chineseText(14, color: referenceCyanSoft)),
        const SizedBox(height: 10),
        telemetryText(value, size: 17, color: referenceWhite, spacing: -0.2),
      ],
    );
  }

  Widget _tireValue(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(label, style: chineseText(13, color: referenceCyanSoft)),
        const SizedBox(width: 16),
        telemetryText(
          '${value.toStringAsFixed(1)} bar',
          size: 17,
          color: referenceWhite,
          spacing: -0.4,
        ),
      ],
    );
  }
}

class _BottomDivider extends StatelessWidget {
  const _BottomDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.4,
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: referenceCyan.withValues(alpha: .45),
    );
  }
}

TextStyle chineseText(
  double size, {
  Color color = referenceWhite,
  FontWeight weight = FontWeight.w600,
}) {
  return TextStyle(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1,
    shadows: [Shadow(color: color.withValues(alpha: .25), blurRadius: 5)],
  );
}

TextStyle englishText(
  double size, {
  Color color = referenceWhite,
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
    shadows: [Shadow(color: color.withValues(alpha: .28), blurRadius: 6)],
  );
}

TextStyle numericText(
  double size, {
  Color color = referenceWhite,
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
    shadows: [Shadow(color: color.withValues(alpha: .32), blurRadius: 6)],
  );
}

TextStyle speedText(double size, {Color color = referenceWhite}) {
  return TextStyle(
    fontFamily: 'Michroma',
    fontSize: size,
    color: color,
    height: .85,
    letterSpacing: -5,
    fontStyle: FontStyle.normal,
    fontWeight: FontWeight.w400,
    shadows: const [],
  );
}

TextStyle gearText(double size) {
  return TextStyle(
    fontFamily: 'Orbitron',
    fontSize: size,
    color: referenceGreen,
    fontWeight: FontWeight.w600,
    height: .82,
    shadows: const [],
  );
}

Widget telemetryText(
  String value, {
  required double size,
  Color color = referenceWhite,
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
          weight: FontWeight.w600,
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
