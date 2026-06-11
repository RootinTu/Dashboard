import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../dashboard/dashboard_screen.dart';

class BootVideoScreen extends StatefulWidget {
  const BootVideoScreen({super.key});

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

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(
      'assets/video/loading.mp4',
    )..addListener(_handleVideoProgress);
    unawaited(_initializeVideo());
  }

  Future<void> _initializeVideo() async {
    try {
      await _videoController.initialize().timeout(const Duration(seconds: 5));
      await _videoController.setLooping(false);
      await _videoController.setVolume(kIsWeb ? 0 : 1);

      if (!mounted) return;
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
    if (duration > Duration.zero &&
        value.position >= duration - const Duration(milliseconds: 80)) {
      _finishBoot();
    }
  }

  void _finishBoot() {
    if (_finishing || !mounted) return;
    _finishing = true;
    _fallbackTimer?.cancel();
    setState(() => _fadingToBlack = true);

    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (!mounted) return;
      setState(() => _showDashboard = true);
    });
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _videoController
      ..removeListener(_handleVideoProgress)
      ..dispose();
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
            ? const DashboardScreen(key: ValueKey('dashboard'))
            : Stack(
                key: const ValueKey('boot-video'),
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFF050607)),
                  if (_videoReady)
                    Positioned.fill(
                      child: FittedBox(
                        fit: BoxFit.cover,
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
