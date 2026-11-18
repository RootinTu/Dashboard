import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../device/device_telemetry_source.dart';
import '../device/device_telemetry_update.dart';
import 'telemetry_snapshot.dart';
import 'telemetry_source.dart';

class TelemetryController extends ChangeNotifier {
  TelemetryController({this.simulate = true, this.source, this.deviceSource}) {
    if (source != null) {
      unawaited(
        source!
            .connect()
            .then((_) {
              connectionError = null;
              _publishState();
            })
            .catchError((Object error, StackTrace stackTrace) {
              connectionError = error.toString();
              notifyListeners();
            }),
      );
    }
    if (deviceSource != null) {
      _deviceSubscription = deviceSource!.updates.listen(_applyDeviceUpdate);
      unawaited(
        deviceSource!.connect().catchError((Object error, StackTrace stack) {
          debugPrint('Optional device telemetry could not start: $error');
        }),
      );
    }
    if (simulate) {
      _timer = Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _simulateFrame(),
      );
    }
  }

  final bool simulate;
  final TelemetrySource? source;
  final DeviceTelemetrySource? deviceSource;

  static const int maxSpeedKph = 145;
  static const double maxRpm = 12;

  final ValueNotifier<int> speed = ValueNotifier<int>(0);
  final ValueNotifier<String> gear = ValueNotifier<String>('T');
  final ValueNotifier<double> rpm = ValueNotifier<double>(0);
  String? connectionError;

  String clock = '20:00';
  String odo = '123456 km';
  String tripA = '456.7 km';
  String range = '256 km';

  /// Mean speed over the current trip. The simulator does not accumulate
  /// distance, so it stays at zero the way the reference cluster reads.
  double averageSpeedKph = 0;

  String mode = 'TOUR';
  int tcs = 2;
  int abs = 1;
  double frontTireBar = 2.4;
  double rearTireBar = 2.4;
  int ambientTemp = 24;
  double fuel = 0.7;
  double engineTemp = 0.42;
  double fuelPercent = 70;
  double coolantTempC = 42;
  double? batteryVoltageV;
  double? latitude;
  double? longitude;
  double? locationAccuracyMeters;
  int? locationUpdatedAt;
  String? locationSource;
  String? locationProvider;
  double? locationBearingDegrees;
  String? locationCity;
  String? locationAddress;

  Timer? _timer;
  StreamSubscription<DeviceTelemetryUpdate>? _deviceSubscription;
  double _simulatedSpeed = 0;
  String _cvtMode = 'T';
  bool _throttlePressed = false;
  int? _fuelSegment;
  int? _temperatureSegment;
  int _sequence = 0;

  bool get throttlePressed => _throttlePressed;
  bool get isSportMode => _cvtMode == 'S';

  void _simulateFrame() {
    final sport = isSportMode;
    // 1. 按升仕 368G CVT 动力特性更新车速：T 模式输出平顺，S 模式加速更迅猛。
    if (_throttlePressed) {
      final speedRatio = _simulatedSpeed / maxSpeedKph;
      final acceleration = sport
          ? math.max(0.35, 1.65 * (1 - 0.65 * speedRatio))
          : math.max(0.28, 1.35 * (1 - 0.68 * speedRatio));
      _simulatedSpeed = (_simulatedSpeed + acceleration).clamp(
        0.0,
        maxSpeedKph.toDouble(),
      );
    } else {
      _simulatedSpeed = math.max(0, _simulatedSpeed - 0.78);
    }

    // 2. CVT 无级变速平顺跟随目标转速（无传统手动档掉转台阶）。
    final targetRpm = _targetCvtRpm(
      _simulatedSpeed,
      throttle: _throttlePressed,
      sport: sport,
    );
    if (_simulatedSpeed <= 0.05 && !_throttlePressed) {
      rpm.value = 0;
    } else {
      final blend = _throttlePressed ? 0.38 : 0.25;
      rpm.value = (rpm.value + (targetRpm - rpm.value) * blend).clamp(
        0.0,
        10.0,
      );
    }

    speed.value = _simulatedSpeed.round();
    gear.value = _cvtMode;
    notifyListeners();
  }

  double _targetCvtRpm(
    double speedKph, {
    required bool throttle,
    required bool sport,
  }) {
    if (speedKph <= 0.05 && !throttle) return 0;
    if (throttle) {
      // 起步迅速进入离合器接合区，随后由普利珠稳态维持在扭矩/功率区间随车速渐升。
      final clutchBase = sport ? 2.6 : 2.2;
      final variatorPlateau = sport ? 6.0 : 5.0;
      final overdriveSlope = sport ? 0.0165 : 0.0175;
      final engagementRate = sport ? 7.5 : 9.0;
      final engage = 1.0 - math.exp(-speedKph / engagementRate);
      final targetCruise =
          variatorPlateau + math.max(0.0, speedKph - 20.0) * overdriveSlope;
      return (clutchBase + (targetCruise - clutchBase) * engage).clamp(
        0.0,
        10.0,
      );
    }
    if (speedKph < 15.0) {
      return (sport ? 1.8 : 1.6) * (speedKph / 15.0);
    }
    return ((sport ? 1.8 : 1.6) + (speedKph - 15.0) * (sport ? 0.032 : 0.028))
        .clamp(0.0, 10.0);
  }

  void setThrottlePressed(bool pressed) {
    if (_throttlePressed == pressed) return;
    _throttlePressed = pressed;
    notifyListeners();
  }

  void toggleDriveMode() {
    setDriveMode(_cvtMode == 'T' ? 'S' : 'T');
  }

  void setDriveMode(String nextMode) {
    final normalized = nextMode.toUpperCase() == 'S' ? 'S' : 'T';
    if (_cvtMode == normalized && gear.value == normalized) return;
    _cvtMode = normalized;
    mode = normalized == 'S' ? 'SPORT' : 'TOUR';
    gear.value = normalized;
    notifyListeners();
  }

  @visibleForTesting
  void advanceSimulationForTest([int ticks = 1]) {
    for (var i = 0; i < ticks; i++) {
      _simulateFrame();
    }
  }

  void _applyDeviceUpdate(DeviceTelemetryUpdate update) {
    var changed = false;

    if (update.batteryLevelPercent case final percent?) {
      final clamped = percent.clamp(0.0, 100.0);
      final segment = _segmentFor(clamped, 100.0);
      if (fuelPercent != clamped) {
        fuelPercent = clamped;
        changed = true;
      }
      if (segment != _fuelSegment) {
        _fuelSegment = segment;
        fuel = segment / 10;
        changed = true;
      }
    }

    if (update.batteryTemperatureC case final temperature?) {
      final clamped = temperature.clamp(0.0, 120.0);
      final segment = _segmentFor(clamped, 100.0);
      if (coolantTempC != clamped) {
        coolantTempC = clamped;
        changed = true;
      }
      if (segment != _temperatureSegment) {
        _temperatureSegment = segment;
        engineTemp = segment / 10;
        changed = true;
      }
    }

    if (update.batteryVoltageV case final voltage?) {
      final roundedVoltage = (voltage * 10).round() / 10;
      if (batteryVoltageV != roundedVoltage) {
        batteryVoltageV = roundedVoltage;
        changed = true;
      }
    }

    if (update.latitude case final newLatitude?) {
      // 只有定位变了才更新
      if (newLatitude != latitude ||
          update.longitude != longitude ||
          update.locationUpdatedAt != locationUpdatedAt ||
          update.locationAddress != locationAddress) {
        latitude = newLatitude;
        longitude = update.longitude;
        locationAccuracyMeters = update.locationAccuracyMeters;
        locationUpdatedAt = update.locationUpdatedAt;
        locationSource = update.locationSource;
        locationProvider = update.locationProvider;
        locationBearingDegrees = update.locationBearingDegrees;
        locationCity = update.locationCity;
        locationAddress = update.locationAddress;
        changed = true;
      }
    }

    if (!changed) return;
    _publishState();
    notifyListeners();
  }

  int _segmentFor(double value, double maximum) {
    if (value <= 0) return 0;
    return ((value / maximum) * 10).ceil().clamp(0, 10);
  }

  void _publishState() {
    source?.publish(currentSnapshot(includeDriveState: false));
  }

  TelemetrySnapshot currentSnapshot({bool includeDriveState = true}) {
    return TelemetrySnapshot(
      sequence: ++_sequence,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      speed: includeDriveState ? speed.value : null,
      rpm: includeDriveState ? rpm.value : null,
      gear: includeDriveState ? gear.value : null,
      fuel: fuel,
      fuelPercent: fuelPercent,
      engineTemp: engineTemp,
      coolantTempC: coolantTempC,
      batteryVoltageV: batteryVoltageV,
      frontTireBar: frontTireBar,
      rearTireBar: rearTireBar,
      mode: mode,
      tcs: tcs,
      abs: abs,
      ambientTemp: ambientTemp,
      odo: odo,
      tripA: tripA,
      range: range,
      latitude: latitude,
      longitude: longitude,
      locationAccuracyMeters: locationAccuracyMeters,
      locationUpdatedAt: locationUpdatedAt,
      locationSource: locationSource,
      locationProvider: locationProvider,
      locationBearingDegrees: locationBearingDegrees,
      locationCity: locationCity,
      locationAddress: locationAddress,
    );
  }

  void applySnapshot(TelemetrySnapshot snapshot) {
    if (snapshot.speed case final value?) speed.value = value;
    if (snapshot.rpm case final value?) rpm.value = value.clamp(0, maxRpm);
    if (snapshot.gear case final value?) {
      gear.value = value;
      final normalized = value.toUpperCase();
      if (normalized == 'T' || normalized == 'S') _cvtMode = normalized;
    }
    if (snapshot.fuel case final value?) fuel = value.clamp(0, 1);
    if (snapshot.fuelPercent case final value?) fuelPercent = value;
    if (snapshot.engineTemp case final value?) {
      engineTemp = value.clamp(0, 1);
    }
    if (snapshot.coolantTempC case final value?) coolantTempC = value;
    if (snapshot.batteryVoltageV case final value?) batteryVoltageV = value;
    if (snapshot.frontTireBar case final value?) frontTireBar = value;
    if (snapshot.rearTireBar case final value?) rearTireBar = value;
    if (snapshot.mode case final value?) mode = value;
    if (snapshot.tcs case final value?) tcs = value;
    if (snapshot.abs case final value?) abs = value;
    if (snapshot.ambientTemp case final value?) ambientTemp = value;
    if (snapshot.odo case final value?) odo = value;
    if (snapshot.tripA case final value?) tripA = value;
    if (snapshot.range case final value?) range = value;
    if (snapshot.latitude case final value?) latitude = value;
    if (snapshot.longitude case final value?) longitude = value;
    if (snapshot.locationAccuracyMeters case final value?) {
      locationAccuracyMeters = value;
    }
    if (snapshot.locationUpdatedAt case final value?) locationUpdatedAt = value;
    if (snapshot.locationSource case final value?) locationSource = value;
    if (snapshot.locationProvider case final value?) locationProvider = value;
    if (snapshot.locationBearingDegrees case final value?) {
      locationBearingDegrees = value;
    }
    if (snapshot.locationCity case final value?) locationCity = value;
    if (snapshot.locationAddress case final value?) locationAddress = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_deviceSubscription?.cancel());
    if (deviceSource != null) unawaited(deviceSource!.disconnect());
    if (source != null) unawaited(source!.disconnect());
    speed.dispose();
    gear.dispose();
    rpm.dispose();
    super.dispose();
  }
}
