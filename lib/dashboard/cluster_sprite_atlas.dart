import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cluster_sprite_manifest.dart';
import 'site_cluster_geometry.dart';
import 'site_tachometer_fill.dart';

/// 仪表盘拆分 PNG 图层图集：加载并按模块合成 `assets/cluster/*.png`。
class ClusterSpriteAtlas {
  ClusterSpriteAtlas._(this._images);

  final Map<String, ui.Image> _images;

  /// 当拆分图片图集加载完成时递增，通知界面自动重绘。
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static ClusterSpriteAtlas? _current;
  static Future<ClusterSpriteAtlas>? _loading;
  static Zone? _loadingZone;

  /// 已就绪的拆分图片图集；未完成异步解码前为 `null`。
  static ClusterSpriteAtlas? get current => _current;

  /// 预加载并解码全部拆分 PNG 精灵图层（同 Zone 内并发调用共享同一次解码）。
  static Future<ClusterSpriteAtlas> ensureLoaded({AssetBundle? bundle}) {
    if (bundle == null && _current != null) {
      return Future<ClusterSpriteAtlas>.value(_current!);
    }
    final activeZone = Zone.current;
    if (bundle == null &&
        _loading != null &&
        identical(_loadingZone, activeZone)) {
      return _loading!;
    }
    final future = _loadAll(bundle ?? rootBundle).then((atlas) {
      _current = atlas;
      revision.value++;
      return atlas;
    });
    if (bundle == null) {
      _loadingZone = activeZone;
      final wrapped = future.whenComplete(() {
        if (identical(_loadingZone, activeZone)) {
          _loading = null;
          _loadingZone = null;
        }
      });
      _loading = wrapped;
      return wrapped;
    }
    return future;
  }

  static Future<ClusterSpriteAtlas> _loadAll(AssetBundle bundle) async {
    final images = <String, ui.Image>{};
    try {
      for (final spec in clusterSpriteManifest.values) {
        final data = await bundle.load(spec.assetPath);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        try {
          final frame = await codec.getNextFrame();
          images[spec.id] = frame.image;
        } finally {
          codec.dispose();
        }
      }
      return ClusterSpriteAtlas._(Map<String, ui.Image>.unmodifiable(images));
    } catch (_) {
      for (final image in images.values) {
        image.dispose();
      }
      rethrow;
    }
  }

  /// 使用拆分后的透明 PNG 图层在 `956x540` 坐标系内合成整块仪表盘。
  void paintCluster(Canvas canvas, double fuel, double rpm) {
    final litFuelCells = ((fuel.isFinite ? fuel : 0).clamp(0.0, 1.0) * 8)
        .round();
    final paint = Paint()..filterQuality = FilterQuality.medium;

    _drawSprite(canvas, 'divider_top', paint);
    _drawSprite(canvas, 'divider_bottom', paint);
    _drawSprite(canvas, 'tach_track_bg', paint);

    // 转速填充图按实时 RPM 沿斜线进度动态裁剪，复用完整的渐变与黑色分隔槽贴图。
    canvas.save();
    if (clipTachometerProgress(canvas, clusterTachometerTrackPath, rpm)) {
      _drawSprite(canvas, 'tach_fill_full', paint);
    }
    canvas.restore();

    _drawSprite(canvas, 'tach_scale_overlay', paint);
    _drawSprite(canvas, 'trip_rail_shadow', paint);
    _drawSprite(canvas, 'trip_panel', paint);
    _drawSprite(canvas, 'fuel_rail_base', paint);
    _drawSprite(canvas, 'fuel_cells_off', paint);
    for (var i = 0; i < litFuelCells; i++) {
      _drawSprite(canvas, 'fuel_cell_$i', paint);
    }
    _drawSprite(canvas, 'icon_fuel_pump', paint);
    _drawSprite(canvas, 'coolant_rail_base', paint);
    _drawSprite(canvas, 'coolant_cells_off', paint);
    // 复刻参考图固定亮起右侧 4 格水温格。
    for (var i = 4; i < 8; i++) {
      _drawSprite(canvas, 'coolant_cell_$i', paint);
    }
    _drawSprite(canvas, 'icon_coolant', paint);
    _drawSprite(canvas, 'gear_box_bg', paint);
    _drawSprite(canvas, 'icon_key_green', paint);
  }

  void _drawSprite(Canvas canvas, String id, Paint paint) {
    final image = _images[id];
    final spec = clusterSpriteManifest[id];
    if (image == null || spec == null) return;
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    canvas.drawImageRect(image, src, spec.logicalRect, paint);
  }

  int get spriteCount => _images.length;
}
