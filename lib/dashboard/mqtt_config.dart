class MqttConfig {
  const MqttConfig({
    required this.enabled,
    required this.host,
    required this.port,
    required this.secure,
    required this.username,
    required this.password,
    required this.vehicleId,
    required this.webSocketUrl,
    required this.webSocketPort,
  });

  factory MqttConfig.fromEnvironment() {
    return const MqttConfig(
      enabled: bool.fromEnvironment('MQTT_ENABLED', defaultValue: false),
      host: String.fromEnvironment(
        'MQTT_HOST',
        defaultValue: 'mqtt.likeasuka.icu',
      ),
      port: int.fromEnvironment('MQTT_PORT', defaultValue: 8883),
      secure: bool.fromEnvironment('MQTT_TLS', defaultValue: true),
      username: String.fromEnvironment(
        'MQTT_USERNAME',
        defaultValue: 'dashboard-user-001',
      ),
      password: String.fromEnvironment('MQTT_PASSWORD'),
      vehicleId: String.fromEnvironment(
        'MQTT_VEHICLE_ID',
        defaultValue: 'motorcycle-001',
      ),
      webSocketUrl: String.fromEnvironment(
        'MQTT_WS_URL',
        defaultValue: 'wss://mqtt.likeasuka.icu/mqtt',
      ),
      webSocketPort: int.fromEnvironment('MQTT_WS_PORT', defaultValue: 443),
    );
  }

  final bool enabled;
  final String host;
  final int port;
  final bool secure;
  final String username;
  final String password;
  final String vehicleId;
  final String webSocketUrl;
  final int webSocketPort;

  String get telemetryTopic => 'vehicles/$vehicleId/telemetry';

  String get clientId =>
      'dashboard-$vehicleId-${DateTime.now().millisecondsSinceEpoch}';

  void validate() {
    if (!enabled) return;
    if (username.isEmpty || password.isEmpty) {
      throw StateError(
        'MQTT_USERNAME and MQTT_PASSWORD are required when MQTT is enabled.',
      );
    }
  }
}
