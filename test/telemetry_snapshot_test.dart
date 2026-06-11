import 'package:apex_dash/dashboard/telemetry_controller.dart';
import 'package:apex_dash/dashboard/telemetry_snapshot.dart';
import 'package:apex_dash/dashboard/telemetry_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an MQTT telemetry JSON frame', () {
    final snapshot = TelemetrySnapshot.fromJsonString('''
      {
        "sequence": 1,
        "timestamp": 1780992000123,
        "speed": 96,
        "rpm": 10800,
        "gear": "4",
        "fuel": 70,
        "engineTemp": 42,
        "frontTireBar": 2.3,
        "rearTireBar": 2.5
      }
    ''');

    expect(snapshot.speed, 96);
    expect(snapshot.rpm, 10.8);
    expect(snapshot.gear, '4');
    expect(snapshot.fuel, 0.7);
    expect(snapshot.engineTemp, 0.42);
  });

  test('applies a telemetry snapshot to the dashboard state', () {
    final controller = TelemetryController(simulate: false);
    addTearDown(controller.dispose);

    controller.applySnapshot(
      const TelemetrySnapshot(
        speed: 88,
        rpm: 7.2,
        gear: '3',
        mode: 'RAIN',
        ambientTemp: 18,
      ),
    );

    expect(controller.speed.value, 88);
    expect(controller.rpm.value, 7.2);
    expect(controller.gear.value, '3');
    expect(controller.mode, 'RAIN');
    expect(controller.ambientTemp, 18);
  });

  test('serializes dashboard RPM as revolutions per minute', () {
    const snapshot = TelemetrySnapshot(
      sequence: 2,
      timestamp: 1780992000123,
      speed: 128,
      rpm: 10.8,
      gear: 'N',
    );

    expect(
      snapshot.toJson(),
      containsPair('rpm', 10800),
    );
    expect(snapshot.toJson(), containsPair('speed', 128));
  });

  test('publishes simulated dashboard telemetry', () async {
    final source = _FakeTelemetrySource();
    final controller = TelemetryController(source: source);
    addTearDown(controller.dispose);

    await Future<void>.delayed(const Duration(milliseconds: 220));

    expect(source.connected, isTrue);
    expect(source.published, isNotEmpty);
    expect(source.published.last.speed, isNotNull);
    expect(source.published.last.sequence, greaterThan(0));
  });
}

class _FakeTelemetrySource implements TelemetrySource {
  bool connected = false;
  final List<TelemetrySnapshot> published = <TelemetrySnapshot>[];

  @override
  Future<void> connect() async {
    connected = true;
  }

  @override
  void publish(TelemetrySnapshot snapshot) {
    published.add(snapshot);
  }

  @override
  Future<void> disconnect() async {}
}
