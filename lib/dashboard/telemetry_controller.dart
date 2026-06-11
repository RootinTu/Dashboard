import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'telemetry_snapshot.dart';
import 'telemetry_source.dart';

class TelemetryController extends ChangeNotifier {
  TelemetryController({this.simulate = true, this.source}) {
    if (source != null) {
      unawaited(
        source!.connect().catchError((Object error, StackTrace stackTrace) {
          connectionError = error.toString();
          notifyListeners();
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

  final ValueNotifier<int> speed = ValueNotifier<int>(128);
  final ValueNotifier<String> gear = ValueNotifier<String>('N');
  final ValueNotifier<double> rpm = ValueNotifier<double>(10.8);
  String? connectionError;

  String clock = '20:00';
  String odo = '123456 km';
  String tripA = '456.7 km';
  String range = '256 km';

  String mode = 'SPORT';
  int tcs = 2;
  int abs = 1;
  double frontTireBar = 2.4;
  double rearTireBar = 2.4;
  int ambientTemp = 24;
  double fuel = 0.7;
  double engineTemp = 0.42;

  Timer? _timer;
  double _phase = 0;
  int _sequence = 0;

  void _simulateFrame() {
    _phase += 0.05;
    rpm.value =
        (10.8 + math.sin(_phase * 0.8) * 0.35 + math.cos(_phase * 2.1) * 0.2)
            .clamp(0, 16);
    speed.value = 128 + (math.sin(_phase * 0.18) * 1.4).round();
    gear.value = 'N';
    source?.publish(currentSnapshot());
    notifyListeners();
  }

  TelemetrySnapshot currentSnapshot() {
    return TelemetrySnapshot(
      sequence: ++_sequence,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      speed: speed.value,
      rpm: rpm.value,
      gear: gear.value,
      fuel: fuel,
      engineTemp: engineTemp,
      frontTireBar: frontTireBar,
      rearTireBar: rearTireBar,
      mode: mode,
      tcs: tcs,
      abs: abs,
      ambientTemp: ambientTemp,
      odo: odo,
      tripA: tripA,
      range: range,
    );
  }

  void applySnapshot(TelemetrySnapshot snapshot) {
    if (snapshot.speed case final value?) speed.value = value;
    if (snapshot.rpm case final value?) rpm.value = value.clamp(0, 16);
    if (snapshot.gear case final value?) gear.value = value;
    if (snapshot.fuel case final value?) fuel = value.clamp(0, 1);
    if (snapshot.engineTemp case final value?) {
      engineTemp = value.clamp(0, 1);
    }
    if (snapshot.frontTireBar case final value?) frontTireBar = value;
    if (snapshot.rearTireBar case final value?) rearTireBar = value;
    if (snapshot.mode case final value?) mode = value;
    if (snapshot.tcs case final value?) tcs = value;
    if (snapshot.abs case final value?) abs = value;
    if (snapshot.ambientTemp case final value?) ambientTemp = value;
    if (snapshot.odo case final value?) odo = value;
    if (snapshot.tripA case final value?) tripA = value;
    if (snapshot.range case final value?) range = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (source != null) unawaited(source!.disconnect());
    speed.dispose();
    gear.dispose();
    rpm.dispose();
    super.dispose();
  }
}
