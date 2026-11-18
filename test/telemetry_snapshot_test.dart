import 'dart:async';

import 'package:apex_dash/dashboard/telemetry_controller.dart';
import 'package:apex_dash/dashboard/telemetry_snapshot.dart';
import 'package:apex_dash/dashboard/telemetry_source.dart';
import 'package:apex_dash/device/device_telemetry_source.dart';
import 'package:apex_dash/device/device_telemetry_update.dart';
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

    expect(snapshot.toJson(), containsPair('rpm', 10800));
    expect(snapshot.toJson(), containsPair('speed', 128));
  });

  test('serializes Tencent location metadata for MQTT receivers', () {
    const snapshot = TelemetrySnapshot(
      latitude: 22.749939,
      longitude: 113.276142,
      locationAccuracyMeters: 8.5,
      locationUpdatedAt: 1780992000123,
      locationSource: 'tencent_location_sdk',
      locationProvider: 'gps',
      locationBearingDegrees: 92,
      locationCity: 'Foshan',
      locationAddress: 'Poly Lily Garden, Shunde',
    );

    final json = snapshot.toJson();
    expect(json, containsPair('latitude', 22.749939));
    expect(json, containsPair('longitude', 113.276142));
    expect(json, containsPair('locationSource', 'tencent_location_sdk'));
    expect(json, containsPair('locationProvider', 'gps'));
    expect(json, containsPair('locationBearingDegrees', 92));
    expect(json, containsPair('locationCity', 'Foshan'));
    expect(json, containsPair('locationAddress', 'Poly Lily Garden, Shunde'));
  });

  test('publishes the latest vehicle state after MQTT connects', () async {
    final source = _FakeTelemetrySource();
    final controller = TelemetryController(source: source);
    addTearDown(controller.dispose);

    await Future<void>.delayed(const Duration(milliseconds: 220));

    expect(source.connected, isTrue);
    expect(source.published, isNotEmpty);
    expect(source.published.last.fuelPercent, 70);
    expect(source.published.last.coolantTempC, 42);
    expect(source.published.last.speed, isNull);
    expect(source.published.last.rpm, isNull);
    expect(source.published.last.gear, isNull);
    expect(source.published.last.sequence, greaterThan(0));
  });

  test(
    'CVT accelerates smoothly in T mode without shift drops and slows on coast',
    () {
      final controller = TelemetryController(simulate: false);
      addTearDown(controller.dispose);

      expect(controller.gear.value, 'T');
      controller.setThrottlePressed(true);
      var prevRpm = 0.0;
      for (var i = 0; i < 40; i++) {
        controller.advanceSimulationForTest(1);
        expect(controller.gear.value, 'T');
        expect(controller.rpm.value, greaterThanOrEqualTo(prevRpm));
        expect(controller.rpm.value, lessThan(8.0));
        prevRpm = controller.rpm.value;
      }
      expect(controller.speed.value, greaterThan(40));

      controller.setThrottlePressed(false);
      controller.advanceSimulationForTest(25);

      expect(controller.gear.value, 'T');
      expect(controller.speed.value, lessThan(35));
      expect(controller.rpm.value, lessThan(prevRpm));
    },
  );

  test('simulation is capped at 145 km/h in CVT modes', () {
    final controller = TelemetryController(simulate: false);
    addTearDown(controller.dispose);

    controller.setThrottlePressed(true);
    controller.advanceSimulationForTest(1000);

    expect(controller.speed.value, 145);
    expect(controller.gear.value, 'T');
    expect(controller.rpm.value, lessThan(8.0));

    controller.toggleDriveMode();
    expect(controller.gear.value, 'S');
    controller.advanceSimulationForTest(100);
    expect(controller.speed.value, 145);
    expect(controller.gear.value, 'S');
    expect(controller.rpm.value, lessThanOrEqualTo(10.0));
  });

  test(
    'CVT Sport (S) mode revs higher and accelerates faster than Tour (T)',
    () {
      final tour = TelemetryController(simulate: false);
      final sport = TelemetryController(simulate: false);
      addTearDown(tour.dispose);
      addTearDown(sport.dispose);

      sport.toggleDriveMode();
      expect(tour.gear.value, 'T');
      expect(sport.gear.value, 'S');

      tour.setThrottlePressed(true);
      sport.setThrottlePressed(true);
      tour.advanceSimulationForTest(25);
      sport.advanceSimulationForTest(25);

      expect(sport.speed.value, greaterThan(tour.speed.value));
      expect(sport.rpm.value, greaterThan(tour.rpm.value));
      expect(tour.rpm.value, lessThan(8.0));
      expect(sport.rpm.value, lessThan(8.0));
    },
  );

  test(
    'keeps exact phone battery readings while updating gauge segments',
    () async {
      final mqtt = _FakeTelemetrySource();
      final device = _FakeDeviceTelemetrySource();
      final controller = TelemetryController(
        simulate: false,
        source: mqtt,
        deviceSource: device,
      );
      addTearDown(controller.dispose);
      await Future<void>.delayed(Duration.zero);
      final initialCount = mqtt.published.length;

      device.add(
        const DeviceTelemetryUpdate(
          batteryLevelPercent: 95,
          batteryTemperatureC: 36,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final firstCount = mqtt.published.length;

      device.add(
        const DeviceTelemetryUpdate(
          batteryLevelPercent: 91,
          batteryTemperatureC: 35,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(firstCount, greaterThan(initialCount));
      expect(mqtt.published.length, firstCount + 1);
      expect(controller.fuelPercent, 91);
      expect(controller.coolantTempC, 35);
      expect(controller.fuel, 1);
      expect(controller.engineTemp, 0.4);

      device.add(
        const DeviceTelemetryUpdate(
          batteryLevelPercent: 89,
          batteryTemperatureC: 41,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(mqtt.published.length, firstCount + 2);
      expect(mqtt.published.last.fuelPercent, 89);
      expect(mqtt.published.last.fuel, 0.9);
      expect(mqtt.published.last.coolantTempC, 41);
      expect(mqtt.published.last.engineTemp, 0.5);
      expect(mqtt.published.last.gear, isNull);
    },
  );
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

class _FakeDeviceTelemetrySource implements DeviceTelemetrySource {
  final StreamController<DeviceTelemetryUpdate> _updates =
      StreamController<DeviceTelemetryUpdate>.broadcast();

  @override
  Stream<DeviceTelemetryUpdate> get updates => _updates.stream;

  void add(DeviceTelemetryUpdate update) => _updates.add(update);

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() => _updates.close();
}
