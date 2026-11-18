import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/reference_digits.dart';
import 'package:apex_dash/dashboard/site_speed_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('traced zero has dim leading outlines and a hollow center', () async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(Colors.black, BlendMode.src);
    const ReferenceSpeedPainter(speed: 0).paint(canvas, const Size(294, 64));
    final picture = recorder.endRecording();
    final image = await picture.toImage(294, 64);
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    List<int> rgb(int x, int y) => List.generate(
      3,
      (channel) => data.getUint8((y * 294 + x) * 4 + channel),
    );
    expect(rgb(40, 3), [80, 81, 82]);
    expect(rgb(242, 3), [255, 255, 255]);
    expect(rgb(40, 30), [0, 0, 0]);
    image.dispose();
    picture.dispose();
  });

  test('speed painter invalidates only when drive display changes', () {
    const zero = ReferenceSpeedPainter(speed: 0);
    expect(zero.shouldRepaint(const ReferenceSpeedPainter(speed: 0)), isFalse);
    expect(zero.shouldRepaint(const ReferenceSpeedPainter(speed: 1)), isTrue);
    expect(
      zero.shouldRepaint(const ReferenceSpeedPainter(speed: 0, warning: true)),
      isTrue,
    );
  });

  test('site speed painter renders geometric 0..9 digits cleanly', () async {
    for (final sample in [0, 123, 456, 789]) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(Colors.black, BlendMode.src);
      SiteSpeedPainter(
        speed: sample,
        warning: sample == 789,
      ).paint(canvas, const Size(360, 96));
      final picture = recorder.endRecording();
      final image = await picture.toImage(360, 96);
      final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      List<int> rgb(int x, int y) => List.generate(
        3,
        (channel) => data.getUint8((y * 360 + x) * 4 + channel),
      );
      if (sample == 0) {
        // Leading zero has a dim outline and hollow center; ones digit is white.
        expect(rgb(57, 6), [81, 81, 83]);
        expect(rgb(57, 47), [0, 0, 0]);
        expect(rgb(300, 6), [255, 255, 255]);
      } else if (sample == 789) {
        var redPixels = 0;
        for (var i = 0; i < data.lengthInBytes; i += 4) {
          if (data.getUint8(i) > 220 && data.getUint8(i + 1) < 60) redPixels++;
        }
        expect(redPixels, greaterThan(1000));
      } else {
        var whitePixels = 0;
        for (var i = 0; i < data.lengthInBytes; i += 4) {
          if (data.getUint8(i) > 220 && data.getUint8(i + 1) > 220) {
            whitePixels++;
          }
        }
        expect(whitePixels, greaterThan(1500));
      }
      image.dispose();
      picture.dispose();
    }
  });
}
