import 'dart:async';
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

  final host = Platform.environment['MQTT_HOST'];
  final username = Platform.environment['MQTT_USERNAME'];
  if (host == null || host.isEmpty || username == null || username.isEmpty) {
    stderr.writeln('MQTT_HOST and MQTT_USERNAME are required.');
    exitCode = 2;
    return;
  }
  final port = int.tryParse(Platform.environment['MQTT_PORT'] ?? '') ?? 8883;
  final secure = Platform.environment['MQTT_TLS'] != 'false';
  final inspectCertificate =
      Platform.environment['MQTT_INSPECT_CERTIFICATE'] == 'true';
  const topic = 'vehicles/motorcycle-001/telemetry';
  final clientId = 'dashboard-probe-${DateTime.now().millisecondsSinceEpoch}';

  final client = MqttServerClient.withPort(host, clientId, port)
    ..secure = secure
    ..keepAlivePeriod = 20
    ..logging(on: false)
    ..connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(username, password)
        .startClean();

  if (inspectCertificate) {
    client.onBadCertificate = (X509Certificate certificate) {
      stdout.writeln('Certificate subject: ${certificate.subject}');
      stdout.writeln('Certificate issuer: ${certificate.issuer}');
      stdout.writeln('Certificate valid from: ${certificate.startValidity}');
      stdout.writeln('Certificate valid until: ${certificate.endValidity}');
      return true;
    };
  }

  try {
    stdout.writeln('Connecting to $host:$port...');
    await client
        .connect(username, password)
        .timeout(const Duration(seconds: 15));

    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      throw StateError(
        'Connection rejected: ${client.connectionStatus?.returnCode}',
      );
    }

    stdout.writeln('Connected and authenticated.');
    final result = client.subscribe(topic, MqttQos.atMostOnce);
    if (result == null) {
      throw StateError('Subscription request could not be sent.');
    }

    stdout.writeln('Subscribed to $topic.');
    stdout.writeln('Waiting 10 seconds for telemetry...');

    final message = await client.updates!
        .expand((messages) => messages)
        .first
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            throw TimeoutException('No telemetry received within 10 seconds.');
          },
        );

    final publish = message.payload as MqttPublishMessage;
    final payload = MqttPublishPayload.bytesToStringAsString(
      publish.payload.message,
    );
    stdout.writeln('Received ${message.topic}: $payload');
  } on TimeoutException catch (error) {
    stdout.writeln(error.message);
    stdout.writeln('Authentication and subscription succeeded.');
  } catch (error) {
    stderr.writeln('MQTT probe failed: $error');
    exitCode = 1;
  } finally {
    client.disconnect();
  }
}
