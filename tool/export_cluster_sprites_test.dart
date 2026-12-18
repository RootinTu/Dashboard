import 'dart:io';
import 'dart:ui' as ui;

import 'package:apex_dash/dashboard/site_cluster_geometry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const double _exportScale = 2.0;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('导出按模块拆分的 2x 透明 PNG 仪表盘图层与清单', () async {
    final outputDir = Directory('assets/cluster');
    await outputDir.create(recursive: true);

    final buffer = StringBuffer()
      ..writeln('// 由 tool/export_cluster_sprites_test.dart 自动生成，勿手动编辑。')
      ..writeln("import 'package:flutter/material.dart';")
      ..writeln()
      ..writeln('/// 导出拆分精灵图的统一缩放倍率。')
      ..writeln('const double clusterSpriteScale = $_exportScale;')
      ..writeln()
      ..writeln('/// 单个仪表盘拆分图片精灵的定位元数据。')
      ..writeln('class ClusterSpriteSpec {')
      ..writeln('  const ClusterSpriteSpec({')
      ..writeln('    required this.id,')
      ..writeln('    required this.assetPath,')
      ..writeln('    required this.logicalRect,')
      ..writeln('  });')
      ..writeln()
      ..writeln('  final String id;')
      ..writeln('  final String assetPath;')
      ..writeln('  final Rect logicalRect;')
      ..writeln('}')
      ..writeln()
      ..writeln('/// 956x540 逻辑画布内全部拆分 PNG 图层的坐标映射表。')
      ..writeln(
        'const Map<String, ClusterSpriteSpec> clusterSpriteManifest = {',
      );

    for (final id in clusterExportLayerIds) {
      final bounds = boundsForClusterSpriteSource(id);
      final pixelW = (bounds.width * _exportScale).round();
      final pixelH = (bounds.height * _exportScale).round();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..scale(_exportScale, _exportScale)
        ..translate(-bounds.left, -bounds.top);
      paintClusterSpriteSource(canvas, id);
      final picture = recorder.endRecording();
      try {
        final image = await picture.toImage(pixelW, pixelH);
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          final assetPath = 'assets/cluster/$id.png';
          await File(assetPath).writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          buffer
            ..writeln("  '$id': ClusterSpriteSpec(")
            ..writeln("    id: '$id',")
            ..writeln("    assetPath: '$assetPath',")
            ..writeln(
              '    logicalRect: Rect.fromLTWH('
              '${bounds.left}, ${bounds.top}, ${bounds.width}, ${bounds.height}),',
            )
            ..writeln('  ),');
        } finally {
          image.dispose();
        }
      } finally {
        picture.dispose();
      }
    }

    buffer.writeln('};');
    await File(
      'lib/dashboard/cluster_sprite_manifest.dart',
    ).writeAsString(buffer.toString());

    expect(
      Directory('assets/cluster').listSync().length,
      clusterExportLayerIds.length,
    );
  });
}
