import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

class EngineSoundController {
  final AudioPlayer _player = AudioPlayer();

  bool _disposed = false;
  bool _playing = false;
  bool _syncing = false;
  bool _unavailable = false;
  bool _throttlePressed = false;
  int _revision = 0;

  void update({required bool throttlePressed}) {
    if (_disposed || _unavailable) return;
    if (_throttlePressed == throttlePressed) return;
    _throttlePressed = throttlePressed;
    _revision++;
    if (!_syncing) unawaited(_sync());
  }

  Future<void> _sync() async {
    _syncing = true;
    try {
      while (!_disposed) {
        final revision = _revision;
        final throttlePressed = _throttlePressed;

        if (!throttlePressed) {
          if (_playing) {
            await _player.stop();
            _playing = false;
          }
        } else {
          if (!_playing) {
            await _player.setReleaseMode(ReleaseMode.loop);
            await _player.play(AssetSource('audio/675SR.MP3'), volume: 0.75);
            _playing = true;
          }
        }

        if (revision == _revision) break;
      }
    } on Object {
      _unavailable = true;
      _playing = false;
    } finally {
      _syncing = false;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _player.dispose();
    } on Object {
      // Audio is optional and may be unavailable on unsupported test platforms.
    }
  }
}
