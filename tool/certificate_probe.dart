import 'dart:io';

Future<void> main() async {
  const host = 'mqtt.likeasuka.icu';
  const port = 8883;

  X509Certificate? rejectedCertificate;
  final socket = await SecureSocket.connect(
    host,
    port,
    timeout: const Duration(seconds: 10),
    onBadCertificate: (certificate) {
      rejectedCertificate = certificate;
      return true;
    },
  );

  final certificate = rejectedCertificate ?? socket.peerCertificate;
  if (certificate == null) {
    stderr.writeln('The server did not provide a certificate.');
    exitCode = 1;
  } else {
    stdout.writeln('Subject: ${certificate.subject}');
    stdout.writeln('Issuer: ${certificate.issuer}');
    stdout.writeln('Valid from: ${certificate.startValidity}');
    stdout.writeln('Valid until: ${certificate.endValidity}');
    stdout.writeln('SHA-1: ${certificate.sha1}');
  }

  await socket.close();
}
