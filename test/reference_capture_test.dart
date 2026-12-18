// Opt-in real Flutter capture; this is not a golden baseline or visual approval.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/cluster_sprite_atlas.dart';
import 'package:apex_dash/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final viewport in [const Size(956, 540), const Size(800, 480)]) {
    testWidgets(
      'export fixed Flutter preview at $viewport',
      (tester) async {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() async {
          for (final family in <String, List<String>>{
            'Orbitron': [
              'assets/fonts/Orbitron-Regular.ttf',
              'assets/fonts/Orbitron-Medium.ttf',
            ],
            'Michroma': ['assets/fonts/Michroma-Regular.ttf'],
            'NotoSansSC': ['assets/fonts/NotoSansSC-Regular.otf'],
          }.entries) {
            final loader = FontLoader(family.key);
            for (final asset in family.value) {
              loader.addFont(rootBundle.load(asset));
            }
            await loader.load();
          }
          await ClusterSpriteAtlas.ensureLoaded();
        });
        expect(ClusterSpriteAtlas.current, isNotNull);
        const captureKey = Key('reference-capture');
        await tester.pumpWidget(
          const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: captureKey,
              child: DashboardScreen(referencePreview: true),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('60'), findsOneWidget);
        expect(find.text('T'), findsOneWidget);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(captureKey),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            final png = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            final output = Directory('build/reference_capture');
            await output.create(recursive: true);
            await File(
              '${output.path}/dashboard_${viewport.width.toInt()}x${viewport.height.toInt()}.png',
            ).writeAsBytes(
              png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
            );
          } finally {
            image.dispose();
          }
        });
        await tester.pumpWidget(const SizedBox.shrink());
      },
      skip: !const bool.fromEnvironment('CAPTURE_REFERENCE'),
    );
  }
}
