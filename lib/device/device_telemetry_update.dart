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
  });

  final double? batteryLevelPercent;
  final double? batteryTemperatureC;
  final double? batteryVoltageV;
  final double? latitude;
  final double? longitude;
  final double? locationAccuracyMeters;
  final int? locationUpdatedAt;
  final String? locationSource;
}
