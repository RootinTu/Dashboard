import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/dashboard_painters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<int>> raster(double rpm, {double temperature = 60}) async {
  final recorder = ui.PictureRecorder();
  SupersportClusterPainter(
    rpm: rpm,
    coolantTempC: temperature,
  ).paint(Canvas(recorder), const Size(800, 390));
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(800, 390);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer
          .asUint8List(data.offsetInBytes, data.lengthInBytes)
          .toList(growable: false);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

int countPixels(List<int> bytes, bool Function(int, int, int) matches) {
  var count = 0;
  for (var i = 0; i < bytes.length; i += 4) {
    if (matches(bytes[i], bytes[i + 1], bytes[i + 2])) count++;
  }
  return count;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('four broad rail cells retain gaps and the preview lights two', () async {
    final full = await raster(10);
    final preview = await raster(5);
    const start = Offset(276, 208);
    const end = Offset(490, 98);
    int redAt(List<int> pixels, Offset point) =>
        pixels[(point.dy.floor() * 800 + point.dx.floor()) * 4];
    for (var cell = 0; cell < 4; cell++) {
      final center = Offset.lerp(start, end, (cell + .5) / 4)!;
      expect(redAt(full, center), greaterThan(220));
      expect(redAt(preview, center), cell < 2
          ? greaterThan(220) : lessThan(100));
    }
    for (var boundary = 1; boundary < 4; boundary++) {
      final gap = Offset.lerp(start, end, boundary / 4)!;
      expect(redAt(full, gap), lessThan(100));
    }
  });

  test('RPM fill grows along the white and then red segments', () async {
    final empty = await raster(0);
    final middle = await raster(6);
    final whiteFull = await raster(10);
    final redFull = await raster(13);
    int white(List<int> pixels) =>
        countPixels(pixels, (r, g, b) => r > 235 && g > 235 && b > 235);
    int red(List<int> pixels) =>
        countPixels(pixels, (r, g, b) => r > 190 && g < 70 && b < 90);
    expect(white(middle), greaterThan(white(empty)));
    expect(white(whiteFull), greaterThan(white(middle)));
    expect(white(redFull), white(whiteFull));
    expect(red(redFull), greaterThan(red(whiteFull)));
  });

  test('invalid and out of range telemetry has bounded rendering', () async {
    final empty = await raster(0, temperature: 0);
    expect(await raster(double.nan, temperature: double.nan), empty);
    expect(await raster(double.infinity, temperature: double.infinity), empty);
    expect(await raster(-10, temperature: -10), empty);
    expect(await raster(100), await raster(13));
  });

  test('coolant updates repaint the temperature segments', () async {
    expect(
      await raster(6, temperature: 120),
      isNot(equals(await raster(6, temperature: 60))),
    );
    const original = SupersportClusterPainter(rpm: 6, coolantTempC: 60);
    expect(
      const SupersportClusterPainter(
        rpm: 6,
        coolantTempC: 60,
      ).shouldRepaint(original),
      isFalse,
    );
    expect(
      const SupersportClusterPainter(
        rpm: 7,
        coolantTempC: 60,
      ).shouldRepaint(original),
      isTrue,
    );
    expect(
      const SupersportClusterPainter(
        rpm: 6,
        coolantTempC: 90,
      ).shouldRepaint(original),
      isTrue,
    );
  });
}
