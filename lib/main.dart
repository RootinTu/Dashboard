import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'boot/zontes_boot_screen.dart';
import 'dashboard/cluster_sprite_atlas.dart';
import 'dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ClusterSpriteAtlas.ensureLoaded();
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
      home:
          showBootAnimation && !const bool.fromEnvironment('REFERENCE_PREVIEW')
          ? const ZontesBootScreen(
              dashboard: DashboardScreen(playStartupSweep: true),
            )
          : const DashboardScreen(),
    );
  }
}
