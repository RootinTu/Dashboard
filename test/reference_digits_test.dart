import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/reference_digits.dart';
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
}
