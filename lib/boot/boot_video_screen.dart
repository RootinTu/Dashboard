import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../dashboard/dashboard_screen.dart';

class BootVideoScreen extends StatefulWidget {
  const BootVideoScreen({super.key, this.dashboard = const DashboardScreen()});

  final Widget dashboard;

  @override
  State<BootVideoScreen> createState() => _BootVideoScreenState();
}

class _BootVideoScreenState extends State<BootVideoScreen> {
  late final VideoPlayerController _videoController;
  Timer? _fallbackTimer;
  bool _videoReady = false;
  bool _fadingToBlack = false;
  bool _showDashboard = false;
  bool _finishing = false;
  Future<void>? _videoRelease;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(
      'assets/video/apexmoto-boot.mp4',
    )..addListener(_handleVideoProgress);
    unawaited(_initializeVideo());
  }

  Future<void> _initializeVideo() async {
    try {
      await _videoController.initialize().timeout(const Duration(seconds: 5));
      if (!mounted || _finishing) return;
      await _videoController.setLooping(false);
      await _videoController.setVolume(kIsWeb ? 0 : 1);

      if (!mounted || _finishing) return;
      setState(() => _videoReady = true);

      final duration = _videoController.value.duration;
      _fallbackTimer = Timer(
        duration + const Duration(seconds: 2),
        _finishBoot,
      );
      await _videoController.play();
    } on Object {
      _finishBoot();
    }
  }

  void _handleVideoProgress() {
    if (!_videoReady || _finishing) return;

    final value = _videoController.value;
    if (value.hasError) {
      _finishBoot();
      return;
    }

    final duration = value.duration;
    if (value.isCompleted ||
        (duration > Duration.zero &&
            value.position >= duration - const Duration(milliseconds: 80))) {
      _finishBoot();
    }
  }

  Future<void> _finishBoot() async {
    if (_finishing || !mounted) return;
    _finishing = true;
    _fallbackTimer?.cancel();
    setState(() => _fadingToBlack = true);

    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;
    setState(() => _videoReady = false);
    // Detach the texture before releasing its native decoder. Only initialize
    // dashboard device services once the player has finished shutting down.
    await WidgetsBinding.instance.endOfFrame;
    await _releaseVideo();
    if (!mounted) return;
    setState(() => _showDashboard = true);
  }

  Future<void> _releaseVideo() => _videoRelease ??= _disposeVideo();

  Future<void> _disposeVideo() async {
    _videoController.removeListener(_handleVideoProgress);
    try {
      await _videoController.pause();
    } on Object {
      // An initialization error may leave no player to pause.
    }
    try {
      await _videoController.dispose();
    } on Object {
      // Playback failure must not prevent the dashboard from opening.
    }
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    unawaited(_releaseVideo());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF050607),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _showDashboard
            ? KeyedSubtree(
                key: const ValueKey('dashboard'),
                child: widget.dashboard,
              )
            : Stack(
                key: const ValueKey('boot-video'),
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFF050607)),
                  if (_videoReady)
                    Positioned.fill(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox(
                          width: _videoController.value.size.width,
                          height: _videoController.value.size.height,
                          child: VideoPlayer(_videoController),
                        ),
                      ),
                    ),
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _fadingToBlack ? 1 : 0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeIn,
                      child: const ColoredBox(color: Color(0xFF050607)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
