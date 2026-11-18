import 'dart:async';

import 'package:apex_dash/boot/boot_video_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Test the public video backend contract with a controlled native release.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class BootVideoBackend extends VideoPlayerPlatform {
  final events = StreamController<VideoEvent>();
  final release = Completer<void>();
  bool failInitialization = false;
  bool disposing = false;
  int disposeCount = 0;

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    if (failInitialization) {
      events.addError(
        PlatformException(code: 'decode_failed', message: 'Test decode error'),
      );
    } else {
      events.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 4),
          size: const Size(1280, 720),
        ),
      );
    }
    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => events.stream;
  @override
  Future<void> dispose(int playerId) async {
    disposing = true;
    disposeCount++;
    await release.future;
  }

  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildView(int playerId) => const SizedBox();
}

void main() {
  for (final failure in [false, true]) {
    testWidgets(
      'dashboard waits for player release (decode failure: $failure)',
      (tester) async {
        final previous = VideoPlayerPlatform.instance;
        final backend = BootVideoBackend()..failInitialization = failure;
        VideoPlayerPlatform.instance = backend;
        addTearDown(() async {
          VideoPlayerPlatform.instance = previous;
          await backend.events.close();
        });
        await tester.pumpWidget(
          const MaterialApp(
            home: BootVideoScreen(dashboard: Text('dashboard ready')),
          ),
        );
        await tester.pumpAndSettle();
        if (!failure) {
          backend.events.add(VideoEvent(eventType: VideoEventType.completed));
          await tester.pump();
        }
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        expect(backend.disposing, isTrue);
        expect(find.text('dashboard ready'), findsNothing);
        backend.release.complete();
        await tester.pumpAndSettle();
        expect(find.text('dashboard ready'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(backend.disposeCount, 1);
      },
    );
  }
}
