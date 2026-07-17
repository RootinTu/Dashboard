class DeviceTelemetryUpdate {
  const DeviceTelemetryUpdate({
    this.batteryLevelPercent,
    this.batteryTemperatureC,
    this.batteryVoltageV,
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

  final double? batteryLevelPercent;
  final double? batteryTemperatureC;
  final double? batteryVoltageV;
  final double? latitude;
  final double? longitude;
  final double? locationAccuracyMeters;
  final int? locationUpdatedAt;
  final String? locationSource;
  final String? locationProvider;
  final double? locationBearingDegrees;
  final String? locationCity;
  final String? locationAddress;
}
