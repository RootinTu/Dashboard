import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'mqtt_config.dart';
import 'telemetry_snapshot.dart';
import 'telemetry_source.dart';

TelemetrySource createPlatformMqttTelemetrySource(MqttConfig config) {
  return IoMqttTelemetrySource(config);
}

class IoMqttTelemetrySource implements TelemetrySource {
  IoMqttTelemetrySource(this.config);

  final MqttConfig config;

  MqttServerClient? _client;

  @override
  Future<void> connect() async {
    config.validate();

    final client = MqttServerClient.withPort(
      config.host,
      config.clientId,
      config.port,
    )
      ..secure = config.secure
      ..keepAlivePeriod = 30
      ..autoReconnect = true
      ..logging(on: false)
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(config.clientId)
          .authenticateAs(config.username, config.password)
          .startClean()
          .withWillQos(MqttQos.atLeastOnce);

    _client = client;
    await client.connect(config.username, config.password);

    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      throw StateError(
        'MQTT connection failed: ${client.connectionStatus?.returnCode}',
      );
    }

  }

  @override
  void publish(TelemetrySnapshot snapshot) {
    final client = _client;
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      return;
    }

    final payload = MqttClientPayloadBuilder()
      ..addUTF8String(snapshot.toJsonString());
    client!.publishMessage(
      config.telemetryTopic,
      MqttQos.atLeastOnce,
      payload.payload!,
      retain: true,
    );
  }

  @override
  Future<void> disconnect() async {
    _client?.disconnect();
    _client = null;
  }
}
