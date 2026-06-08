import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

class TelemetryController extends ChangeNotifier {
  TelemetryController({this.simulate = true}) {
    if (simulate) {
      _timer = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => _simulateFrame(),
      );
    }
  }

  final bool simulate;

  final ValueNotifier<int> speed = ValueNotifier<int>(128);
  final ValueNotifier<String> gear = ValueNotifier<String>('N');
  final ValueNotifier<double> rpm = ValueNotifier<double>(10.8);

  final String clock = '20:00';
  final String odo = '123456 km';
  final String tripA = '456.7 km';
  final String range = '256 km';

  final String mode = 'SPORT';
  final int tcs = 2;
  final int abs = 1;
  final double frontTireBar = 2.4;
  final double rearTireBar = 2.4;
  final int ambientTemp = 24;
  final double fuel = 0.7;
  final double engineTemp = 0.42;

  Timer? _timer;
  double _phase = 0;

  void _simulateFrame() {
    _phase += 0.05;
    rpm.value =
        (10.8 + math.sin(_phase * 0.8) * 0.35 + math.cos(_phase * 2.1) * 0.2)
            .clamp(0, 16);
    speed.value = 128 + (math.sin(_phase * 0.18) * 1.4).round();
    gear.value = 'N';
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    speed.dispose();
    gear.dispose();
    rpm.dispose();
    super.dispose();
  }
}
