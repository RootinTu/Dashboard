import 'dart:io';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

Future<void> main() async {
  final password = Platform.environment['MQTT_PASSWORD'];
  if (password == null || password.isEmpty) {
    stderr.writeln('MQTT_PASSWORD is required.');
    exitCode = 2;
    return;
  }

  const host = 'mqtt.likeasuka.icu';
  const topic = 'vehicles/motorcycle-001/telemetry';
  const username = 'dashboard-user-001';
  final clientId = 'dashboard-publisher-${DateTime.now().millisecondsSinceEpoch}';
  final client = MqttServerClient.withPort(host, clientId, 8883)
    ..secure = true
    ..keepAlivePeriod = 20
    ..logging(on: false)
    ..connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(username, password)
        .startClean();

  try {
    await client.connect(username, password);
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      throw StateError(
        'Connection rejected: ${client.connectionStatus?.returnCode}',
      );
    }

    final payload = MqttClientPayloadBuilder()
      ..addUTF8String(
        '{"version":1,"sequence":1,'
        '"timestamp":${DateTime.now().millisecondsSinceEpoch},'
        '"speed":128,"rpm":10800,"gear":"N","fuel":0.7}',
      );
    client.publishMessage(
      topic,
      MqttQos.atLeastOnce,
      payload.payload!,
    );
    await Future<void>.delayed(const Duration(seconds: 2));
    stdout.writeln('Published telemetry to $topic over TLS.');
  } catch (error) {
    stderr.writeln('MQTT publish failed: $error');
    exitCode = 1;
  } finally {
    client.disconnect();
  }
}
