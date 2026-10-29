import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/dashboard_painters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<int>> raster(
  double rpm, {
  double temperature = 60,
  double fuel = 1,
}) async {
  final recorder = ui.PictureRecorder();
  SupersportClusterPainter(
    rpm: rpm,
    coolantTempC: temperature,
    fuel: fuel,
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

  test('fuel rail lights four white cells from the reserve cell', () async {
    final empty = await raster(6, fuel: 0);
    final half = await raster(6, fuel: .5);
    final full = await raster(6, fuel: 1);
    // Seven wells sit on a 27 pixel pitch along the channel; the readout takes
    // its light from the same rail the photograph lights four cells of.
    double centre(double x) => 202.9 - 0.5265 * (x - 277);
    int samples(List<int> pixels, int cell) {
      final x = 289.0 + cell * 27;
      final i = ((centre(x) + .4).floor() * 800 + x.floor()) * 4;
      return (pixels[i] + pixels[i + 1] + pixels[i + 2]) ~/ 3;
    }

    for (var cell = 0; cell < 7; cell++) {
      expect(samples(full, cell), greaterThan(200));
      expect(samples(half, cell), cell < 4 ? greaterThan(200) : lessThan(80));
      expect(samples(empty, cell), lessThan(80));
    }
  });

  test('redline wedge is drawn and does not depend on engine speed', () async {
    final idle = await raster(0);
    final redFull = await raster(13);
    int red(List<int> pixels) =>
        countPixels(pixels, (r, g, b) => r > 190 && g < 70 && b < 90);
    expect(red(redFull), greaterThan(2000));
    expect(redFull, idle);
  });

  test('invalid and out of range telemetry has bounded rendering', () async {
    final empty = await raster(0, temperature: 0);
    expect(await raster(double.nan, temperature: double.nan), empty);
    expect(await raster(double.infinity, temperature: double.infinity), empty);
    expect(await raster(-10, temperature: -10), empty);
    expect(await raster(100), await raster(13));
  });

  test('coolant updates repaint the temperature segments', () async {
    // The photographed strip is a fixed gauge: four dead and four lit wells,
    // so the raster only changes when the numeric readout is redrawn.
    expect(await raster(6, temperature: 120), await raster(6, temperature: 60));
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
