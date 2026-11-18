import 'dart:async';
import 'dart:convert';

import 'package:battery_info_v2/battery_info_plugin.dart';
import 'package:battery_info_v2/model/android_battery_info.dart';
import 'package:battery_info_v2/model/iso_battery_info.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'device_telemetry_source.dart';
import 'device_telemetry_update.dart';
import 'tencent_location_channel.dart';

class MobileDeviceTelemetrySource implements DeviceTelemetrySource {
  final StreamController<DeviceTelemetryUpdate> _updates =
      StreamController<DeviceTelemetryUpdate>.broadcast();

  StreamSubscription<AndroidBatteryInfo?>? _batterySubscription;
  StreamSubscription<IosBatteryInfo?>? _iosBatterySubscription;
  StreamSubscription<DeviceTelemetryUpdate>? _tencentLocationSubscription;
  Timer? _batteryTimer;
  Timer? _locationTimer;
  final TencentLocationChannel _tencentLocation = TencentLocationChannel();
  double? _lastLatitude;
  double? _lastLongitude;
  bool _closed = false;

  static const String _tencentMapKey = String.fromEnvironment(
    'TENCENT_MAP_KEY',
    defaultValue: 'BV5BZ-KEQLL-CDDPP-MSB52-QCRA7-R6BX4',
  );

  @override
  Stream<DeviceTelemetryUpdate> get updates => _updates.stream;

  @override
  Future<void> connect() async {
    await Future.wait<void>([_connectBattery(), _connectLocation()]);
  }

  Future<void> _connectBattery() async {
    if (kIsWeb) return;

    try {
      final plugin = BatteryInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _refreshAndroidBattery(plugin);
        _batterySubscription = plugin.androidBatteryInfoStream.listen(
          _emitAndroidBattery,
          onError: (_) {},
        );
        _batteryTimer = Timer.periodic(
          const Duration(seconds: 15),
          (_) => unawaited(_refreshAndroidBattery(plugin)),
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _refreshIosBattery(plugin);
        _iosBatterySubscription = plugin.iosBatteryInfoStream.listen(
          _emitIosBattery,
          onError: (_) {},
        );
        _batteryTimer = Timer.periodic(
          const Duration(seconds: 15),
          (_) => unawaited(_refreshIosBattery(plugin)),
        );
      }
    } on Object {
      // Battery telemetry is optional on unsupported platforms.
    }
  }

  Future<void> _refreshAndroidBattery(BatteryInfoPlugin plugin) async {
    try {
      _emitAndroidBattery(await plugin.androidBatteryInfo);
    } on Object {
      // Keep the last valid reading when a refresh fails.
    }
  }

  Future<void> _refreshIosBattery(BatteryInfoPlugin plugin) async {
    try {
      _emitIosBattery(await plugin.iosBatteryInfo);
    } on Object {
      // Keep the last valid reading when a refresh fails.
    }
  }

  void _emitAndroidBattery(AndroidBatteryInfo? info) {
    if (info == null || _closed) return;

    final rawLevel = info.batteryLevel;
    final rawVoltage = info.voltage;
    final rawTemperature = info.temperature;
    _updates.add(
      DeviceTelemetryUpdate(
        batteryLevelPercent: rawLevel == null || rawLevel < 0
            ? null
            : rawLevel.toDouble(),
        batteryTemperatureC: rawTemperature == null || rawTemperature <= 0
            ? null
            : rawTemperature > 100
            ? rawTemperature / 10
            : rawTemperature.toDouble(),
        batteryVoltageV: rawVoltage == null || rawVoltage <= 0
            ? null
            : rawVoltage > 100
            ? rawVoltage / 1000
            : rawVoltage.toDouble(),
      ),
    );
  }

  void _emitIosBattery(IosBatteryInfo? info) {
    if (info == null || _closed) return;
    final rawLevel = info.batteryLevel;
    if (rawLevel == null || rawLevel < 0) return;
    _updates.add(
      DeviceTelemetryUpdate(batteryLevelPercent: rawLevel.toDouble()),
    );
  }

  Future<void> _connectLocation() async {
    // Keep the optional native SDK opt-in; system location remains available
    // without loading Tencent's native library at the dashboard transition.
    if (const bool.fromEnvironment('TENCENT_NATIVE_LOCATION') &&
        await _connectTencentLocation()) {
      return;
    }

    await _locate();
    _locationTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => unawaited(_locate()),
    );
  }

  Future<bool> _connectTencentLocation() async {
    final started = await _tencentLocation.start();
    if (!started) return false;

    _tencentLocationSubscription = _tencentLocation.updates.listen((update) {
      if (_closed) return;
      _emitLocation(
        update.latitude!,
        update.longitude!,
        accuracyMeters: update.locationAccuracyMeters ?? 0,
        source: update.locationSource ?? 'tencent_location_sdk',
        provider: update.locationProvider,
        bearingDegrees: update.locationBearingDegrees,
        city: update.locationCity,
        address: update.locationAddress,
        updatedAt: update.locationUpdatedAt,
      );
    }, onError: (_) {});
    return true;
  }

  Future<void> _locate() async {
    try {
      if (kIsWeb || !await Geolocator.isLocationServiceEnabled()) {
        await _locateByIp();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        await _locateByIp();
        return;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        await _convertAndEmit(
          lastKnown.latitude,
          lastKnown.longitude,
          accuracyMeters: lastKnown.accuracy,
          source: 'gps_cache',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      await _convertAndEmit(
        position.latitude,
        position.longitude,
        accuracyMeters: position.accuracy,
        source: 'gps',
      );
    } on Object {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 5),
        );
        await _convertAndEmit(
          position.latitude,
          position.longitude,
          accuracyMeters: position.accuracy,
          source: 'network',
        );
      } on Object {
        await _locateByIp();
      }
    }
  }

  Future<void> _convertAndEmit(
    double latitude,
    double longitude, {
    required double accuracyMeters,
    required String source,
  }) async {
    var finalLatitude = latitude;
    var finalLongitude = longitude;

    try {
      final uri = Uri.parse(
        'https://apis.map.qq.com/ws/coord/v1/translate'
        '?locations=$latitude,$longitude&type=1&key=$_tencentMapKey',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['status'] == 0) {
          final locations = body['locations'];
          if (locations is List && locations.isNotEmpty) {
            final location = locations.first;
            if (location is Map<String, dynamic>) {
              finalLatitude = (location['lat'] as num).toDouble();
              finalLongitude = (location['lng'] as num).toDouble();
            }
          }
        }
      }
    } on Object {
      // Raw WGS84 is still better than dropping a valid hardware location.
    }

    _emitLocation(
      finalLatitude,
      finalLongitude,
      accuracyMeters: accuracyMeters,
      source: source,
    );
  }

  Future<void> _locateByIp() async {
    try {
      final uri = Uri.parse(
        'https://apis.map.qq.com/ws/location/v1/ip?key=$_tencentMapKey',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic> || body['status'] != 0) return;
      final result = body['result'];
      if (result is! Map<String, dynamic>) return;
      final location = result['location'];
      if (location is! Map<String, dynamic>) return;

      _emitLocation(
        (location['lat'] as num).toDouble(),
        (location['lng'] as num).toDouble(),
        accuracyMeters: 5000,
        source: 'ip',
      );
    } on Object {
      // Keep the last valid location when all strategies fail.
    }
  }

  void _emitLocation(
    double latitude,
    double longitude, {
    required double accuracyMeters,
    required String source,
    String? provider,
    double? bearingDegrees,
    String? city,
    String? address,
    int? updatedAt,
  }) {
    if (_closed) return;

    final lastLatitude = _lastLatitude;
    final lastLongitude = _lastLongitude;
    if (lastLatitude != null && lastLongitude != null) {
      final distance = Geolocator.distanceBetween(
        lastLatitude,
        lastLongitude,
        latitude,
        longitude,
      );
      if (distance < 5) return;
    }

    _lastLatitude = latitude;
    _lastLongitude = longitude;
    _updates.add(
      DeviceTelemetryUpdate(
        latitude: latitude,
        longitude: longitude,
        locationAccuracyMeters: accuracyMeters,
        locationUpdatedAt: updatedAt ?? DateTime.now().millisecondsSinceEpoch,
        locationSource: source,
        locationProvider: provider,
        locationBearingDegrees: bearingDegrees,
        locationCity: city,
        locationAddress: address,
      ),
    );
  }

  @override
  Future<void> disconnect() async {
    _closed = true;
    _batteryTimer?.cancel();
    _locationTimer?.cancel();
    await _batterySubscription?.cancel();
    await _iosBatterySubscription?.cancel();
    await _tencentLocationSubscription?.cancel();
    await _tencentLocation.dispose();
    await _updates.close();
  }
}
