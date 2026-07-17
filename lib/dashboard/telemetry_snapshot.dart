import 'dart:convert';

class TelemetrySnapshot {
  const TelemetrySnapshot({
    this.sequence,
    this.timestamp,
    this.speed,
    this.rpm,
    this.gear,
    this.fuel,
    this.fuelPercent,
    this.engineTemp,
    this.coolantTempC,
    this.batteryVoltageV,
    this.frontTireBar,
    this.rearTireBar,
    this.mode,
    this.tcs,
    this.abs,
    this.ambientTemp,
    this.odo,
    this.tripA,
    this.range,
    this.latitude,
    this.longitude,
    this.locationAccuracyMeters,
    this.locationUpdatedAt,
    this.locationSource,
    this.locationProvider,
    this.locationBearingDegrees,
    this.locationCity,
    this.locationAddress,
  });

  final int? sequence;
  final int? timestamp;
  final int? speed;
  final double? rpm;
  final String? gear;
  final double? fuel;
  final double? fuelPercent;
  final double? engineTemp;
  final double? coolantTempC;
  final double? batteryVoltageV;
  final double? frontTireBar;
  final double? rearTireBar;
  final String? mode;
  final int? tcs;
  final int? abs;
  final int? ambientTemp;
  final String? odo;
  final String? tripA;
  final String? range;
  final double? latitude;
  final double? longitude;
  final double? locationAccuracyMeters;
  final int? locationUpdatedAt;
  final String? locationSource;
  final String? locationProvider;
  final double? locationBearingDegrees;
  final String? locationCity;
  final String? locationAddress;

  factory TelemetrySnapshot.fromJsonString(String payload) {
    final value = jsonDecode(payload);
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Telemetry payload must be a JSON object.');
    }
    return TelemetrySnapshot.fromJson(value);
  }

  factory TelemetrySnapshot.fromJson(Map<String, dynamic> json) {
    return TelemetrySnapshot(
      sequence: _int(json['sequence']),
      timestamp: _int(json['timestamp']),
      speed: _int(json['speed']),
      rpm: _rpm(json['rpm']),
      gear: _string(json['gear']),
      fuel: _ratio(json['fuel']),
      fuelPercent: _double(json['fuelPercent']),
      engineTemp: _ratio(json['engineTemp']),
      coolantTempC: _double(json['coolantTempC']),
      batteryVoltageV: _double(json['batteryVoltageV']),
      frontTireBar: _double(json['frontTireBar']),
      rearTireBar: _double(json['rearTireBar']),
      mode: _string(json['mode']),
      tcs: _int(json['tcs']),
      abs: _int(json['abs']),
      ambientTemp: _int(json['ambientTemp']),
      odo: _string(json['odo']),
      tripA: _string(json['tripA']),
      range: _string(json['range']),
      latitude: _double(json['latitude']),
      longitude: _double(json['longitude']),
      locationAccuracyMeters: _double(json['locationAccuracyMeters']),
      locationUpdatedAt: _int(json['locationUpdatedAt']),
      locationSource: _string(json['locationSource']),
      locationProvider: _string(json['locationProvider']),
      locationBearingDegrees: _double(json['locationBearingDegrees']),
      locationCity: _string(json['locationCity']),
      locationAddress: _string(json['locationAddress']),
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'version': 1,
      'sequence': sequence,
      'timestamp': timestamp,
      'speed': speed,
      'rpm': rpm == null ? null : (rpm! * 1000).round(),
      'gear': gear,
      'fuel': fuel,
      'fuelPercent': fuelPercent,
      'engineTemp': engineTemp,
      'coolantTempC': coolantTempC,
      'batteryVoltageV': batteryVoltageV,
      'frontTireBar': frontTireBar,
      'rearTireBar': rearTireBar,
      'mode': mode,
      'tcs': tcs,
      'abs': abs,
      'ambientTemp': ambientTemp,
      'odo': odo,
      'tripA': tripA,
      'range': range,
      'latitude': latitude,
      'longitude': longitude,
      'locationAccuracyMeters': locationAccuracyMeters,
      'locationUpdatedAt': locationUpdatedAt,
      'locationSource': locationSource,
      'locationProvider': locationProvider,
      'locationBearingDegrees': locationBearingDegrees,
      'locationCity': locationCity,
      'locationAddress': locationAddress,
    }..removeWhere((key, value) => value == null);
  }

  String toJsonString() => jsonEncode(toJson());

  static int? _int(Object? value) => switch (value) {
        int number => number,
        num number => number.round(),
        String text => int.tryParse(text),
        _ => null,
      };

  static double? _double(Object? value) => switch (value) {
        num number => number.toDouble(),
        String text => double.tryParse(text),
        _ => null,
      };

  static String? _string(Object? value) => value?.toString();

  static double? _rpm(Object? value) {
    final rpm = _double(value);
    if (rpm == null) return null;
    return rpm > 100 ? rpm / 1000 : rpm;
  }

  static double? _ratio(Object? value) {
    final ratio = _double(value);
    if (ratio == null) return null;
    return ratio > 1 ? ratio / 100 : ratio;
  }
}
