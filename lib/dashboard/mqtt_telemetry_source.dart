import 'mqtt_config.dart';
import 'mqtt_telemetry_source_stub.dart'
    if (dart.library.io) 'mqtt_telemetry_source_io.dart'
    if (dart.library.html) 'mqtt_telemetry_source_web.dart';
import 'telemetry_source.dart';

TelemetrySource createMqttTelemetrySource(MqttConfig config) {
  return createPlatformMqttTelemetrySource(config);
}
