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
      unawaited(deviceSource!.connect());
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
  // 每个档位的升档转速阈值（x1000 rpm），6档不再升档
  static const List<double> _gearUpShiftRpm = <double>[
    0,
    10.0, // 1→2
    10.0, // 2→3
    10.0, // 3→4
    10.5, // 4→5
    10.5, // 5→6
    double.infinity, // 6 不再升档
  ];
  // 每个档位的降档转速阈值（x1000 rpm），低于此值自动降档
  static const List<double> _gearDownShiftRpm = <double>[
    0,
    0, // N→1 无降档
    5.0, // 2→1
    5.0, // 3→2
    5.0, // 4→3
    5.0, // 5→4
    5.0, // 6→5
  ];
  static const List<double> _gearTopSpeeds = <double>[
    0,
    32,
    55,
    80,
    105,
    128,
    145,
  ];

  final ValueNotifier<int> speed = ValueNotifier<int>(0);
  final ValueNotifier<String> gear = ValueNotifier<String>('N');
  final ValueNotifier<double> rpm = ValueNotifier<double>(0.8);
  String? connectionError;

  String clock = '20:00';
  String odo = '123456 km';
  String tripA = '456.7 km';
  String range = '256 km';

  /// Mean speed over the current trip. The simulator does not accumulate
  /// distance, so it stays at zero the way the reference cluster reads.
  double averageSpeedKph = 0;

  String mode = 'SPORT';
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
  int _gearNumber = 0;
  bool _throttlePressed = false;
  bool _upshiftPending = false;
  int? _fuelSegment;
  int? _temperatureSegment;
  int _sequence = 0;

  bool get throttlePressed => _throttlePressed;

  void _simulateFrame() {
    // 1. 更新速度
    if (_throttlePressed) {
      if (_gearNumber == 0) _gearNumber = 1;
      final acceleration = switch (_gearNumber) {
        1 => 1.25,
        2 => 1.05,
        3 => 0.85,
        4 => 0.65,
        5 => 0.48,
        _ => 0.34,
      };
      _simulatedSpeed = (_simulatedSpeed + acceleration).clamp(
        0.0,
        maxSpeedKph.toDouble(),
      );
    } else {
      _simulatedSpeed = math.max(0, _simulatedSpeed - 0.65);
    }

    // 2. 先计算当前 RPM（用于升/降档判断）
    _updateRpm();

    // 3. 升档：手动长按（单次）或转速到达升档点
    if (_gearNumber > 0 && _gearNumber < 6) {
      if (_upshiftPending) {
        _gearNumber++; // 手动升档（长按档位，单次）
        _upshiftPending = false;
      } else if (rpm.value >= _gearUpShiftRpm[_gearNumber]) {
        _gearNumber++; // 自动升档（转速到达升档点）
      }
    }

    // 4. 降档：RPM 过低（松开油门时）或速度过低
    if (!_throttlePressed) {
      while (_gearNumber > 1 && rpm.value <= _gearDownShiftRpm[_gearNumber]) {
        _gearNumber--;
      }
    }
    while (_gearNumber > 1 &&
        _simulatedSpeed <= _gearTopSpeeds[_gearNumber - 1] * 0.72) {
      _gearNumber--;
    }
    if (_simulatedSpeed <= 0.05) _gearNumber = 0;

    // 5. 档位变动后重新计算 RPM（用于显示）
    _updateRpm();

    speed.value = _simulatedSpeed.round();
    gear.value = _gearNumber == 0 ? 'N' : '$_gearNumber';
    notifyListeners();
  }

  void _updateRpm() {
    if (_gearNumber == 0) {
      rpm.value = 0.8;
      return;
    }
    final ratio = _simulatedSpeed / _gearTopSpeeds[_gearNumber];
    rpm.value = math.max(1.2, ratio * maxRpm).clamp(0, maxRpm);
  }

  void setThrottlePressed(bool pressed) {
    if (_throttlePressed == pressed) return;
    _throttlePressed = pressed;
    notifyListeners();
  }

  void requestUpshift() {
    _upshiftPending = true;
  }

  void cancelUpshift() {
    _upshiftPending = false;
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
    if (snapshot.gear case final value?) gear.value = value;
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
