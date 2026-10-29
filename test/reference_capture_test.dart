// Opt-in real Flutter capture; this is not a golden baseline or visual approval.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'export fixed preview with production fonts',
    (tester) async {
      tester.view.physicalSize = const Size(800, 480);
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
      });

      const captureKey = Key('reference-capture');
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Orbitron'),
          home: const RepaintBoundary(
            key: captureKey,
            child: DashboardScreen(referencePreview: true),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(captureKey)), const Size(800, 480));
      expect(find.text('60'), findsOneWidget);
      // One degree mark in the temperature block, one in each tire readout.
      expect(find.text('C'), findsNWidgets(3));

      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(captureKey),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          final recorder = ui.PictureRecorder();
          Canvas(recorder).drawImageRect(
            image,
            const Rect.fromLTWH(0, 45, 800, 390),
            const Rect.fromLTWH(0, 0, 800, 390),
            Paint(),
          );
          final picture = recorder.endRecording();
          try {
            final crop = await picture.toImage(800, 390);
            try {
              final fullPng = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final cropPng = await crop.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final output = Directory('build/reference_capture');
              await output.create(recursive: true);
              await File('${output.path}/dashboard_800x480.png').writeAsBytes(
                fullPng!.buffer.asUint8List(
                  fullPng.offsetInBytes,
                  fullPng.lengthInBytes,
                ),
              );
              await File('${output.path}/display_800x390.png').writeAsBytes(
                cropPng!.buffer.asUint8List(
                  cropPng.offsetInBytes,
                  cropPng.lengthInBytes,
                ),
              );
            } finally {
              crop.dispose();
            }
          } finally {
            picture.dispose();
          }
        } finally {
          image.dispose();
        }
      });
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !const bool.fromEnvironment('CAPTURE_REFERENCE'),
  );
}
