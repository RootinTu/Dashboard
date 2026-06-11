import 'telemetry_snapshot.dart';

abstract interface class TelemetrySource {
  Future<void> connect();

  void publish(TelemetrySnapshot snapshot);

  Future<void> disconnect();
}
