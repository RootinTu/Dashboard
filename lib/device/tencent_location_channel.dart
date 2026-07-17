import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'device_telemetry_update.dart';

class TencentLocationChannel {
  TencentLocationChannel({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('com.apexride.apex_dash/location');

  final MethodChannel _channel;
  final StreamController<DeviceTelemetryUpdate> _updates =
      StreamController<DeviceTelemetryUpdate>.broadcast();

  bool _started = false;

  Stream<DeviceTelemetryUpdate> get updates => _updates.stream;

  Future<bool> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    if (_started) return true;

    _channel.setMethodCallHandler(_handleMethodCall);
    try {
      final started = await _channel.invokeMethod<bool>('start') ?? false;
      _started = started;
      return started;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> stop() async {
    if (!_started) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } on Object {
      // Native location is optional; the geolocator fallback may still be active.
    } finally {
      _started = false;
      _channel.setMethodCallHandler(null);
    }
  }

  Future<void> dispose() async {
    await stop();
    await _updates.close();
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method != 'onLocationChanged') return;
    final args = call.arguments;
    if (args is! Map) return;

    final latitude = _double(args['latitude'] ?? args['lat']);
    final longitude = _double(args['longitude'] ?? args['lng']);
    if (latitude == null || longitude == null) return;

    _updates.add(
      DeviceTelemetryUpdate(
        latitude: latitude,
        longitude: longitude,
        locationAccuracyMeters: _double(args['accuracy']),
        locationUpdatedAt: _int(args['timestamp']) ??
            DateTime.now().millisecondsSinceEpoch,
        locationSource: 'tencent_location_sdk',
        locationProvider: args['provider']?.toString(),
        locationBearingDegrees: _double(args['bearing']),
        locationCity: args['city']?.toString(),
        locationAddress: args['address']?.toString(),
      ),
    );
  }

  static double? _double(Object? value) => switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text),
    _ => null,
  };

  static int? _int(Object? value) => switch (value) {
    int number => number,
    num number => number.round(),
    String text => int.tryParse(text),
    _ => null,
  };
}
