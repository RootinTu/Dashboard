import 'mqtt_config.dart';
import 'telemetry_source.dart';

TelemetrySource createPlatformMqttTelemetrySource(MqttConfig config) {
  throw UnsupportedError('MQTT is not supported on this platform.');
}
