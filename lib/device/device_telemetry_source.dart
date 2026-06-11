import 'device_telemetry_update.dart';

abstract interface class DeviceTelemetrySource {
  Stream<DeviceTelemetryUpdate> get updates;

  Future<void> connect();

  Future<void> disconnect();
}
