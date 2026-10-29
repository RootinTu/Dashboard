import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'boot/boot_video_screen.dart';
import 'dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const ApexDashApp());
}

class ApexDashApp extends StatelessWidget {
  const ApexDashApp({super.key, this.showBootAnimation = true});

  final bool showBootAnimation;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apex Ride',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050707),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF37DDF2),
          surface: Color(0xFF0C1010),
        ),
        fontFamily: 'Orbitron',
      ),
      // The splash relies on video_player, whose web implementation cannot
      // autoplay reliably and leaves the cluster hidden behind a black frame.
      home:
          showBootAnimation &&
              !kIsWeb &&
              !const bool.fromEnvironment('REFERENCE_PREVIEW')
          ? const BootVideoScreen()
          : const DashboardScreen(),
    );
  }
}
