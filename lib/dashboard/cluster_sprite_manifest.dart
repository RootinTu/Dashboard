// 由 tool/export_cluster_sprites_test.dart 自动生成，勿手动编辑。
import 'package:flutter/material.dart';

/// 导出拆分精灵图的统一缩放倍率。
const double clusterSpriteScale = 2.0;

/// 单个仪表盘拆分图片精灵的定位元数据。
class ClusterSpriteSpec {
  const ClusterSpriteSpec({
    required this.id,
    required this.assetPath,
    required this.logicalRect,
  });

  final String id;
  final String assetPath;
  final Rect logicalRect;
}

/// 956x540 逻辑画布内全部拆分 PNG 图层的坐标映射表。
const Map<String, ClusterSpriteSpec> clusterSpriteManifest = {
  'divider_top': ClusterSpriteSpec(
    id: 'divider_top',
    assetPath: 'assets/cluster/divider_top.png',
    logicalRect: Rect.fromLTWH(0.0, 44.0, 956.0, 16.0),
  ),
  'divider_bottom': ClusterSpriteSpec(
    id: 'divider_bottom',
    assetPath: 'assets/cluster/divider_bottom.png',
    logicalRect: Rect.fromLTWH(0.0, 470.0, 956.0, 16.0),
  ),
  'tach_track_bg': ClusterSpriteSpec(
    id: 'tach_track_bg',
    assetPath: 'assets/cluster/tach_track_bg.png',
    logicalRect: Rect.fromLTWH(0.0, 114.0, 956.0, 280.0),
  ),
  'tach_fill_full': ClusterSpriteSpec(
    id: 'tach_fill_full',
    assetPath: 'assets/cluster/tach_fill_full.png',
    logicalRect: Rect.fromLTWH(0.0, 120.0, 956.0, 274.0),
  ),
  'tach_scale_overlay': ClusterSpriteSpec(
    id: 'tach_scale_overlay',
    assetPath: 'assets/cluster/tach_scale_overlay.png',
    logicalRect: Rect.fromLTWH(0.0, 111.0, 956.0, 289.0),
  ),
  'trip_rail_shadow': ClusterSpriteSpec(
    id: 'trip_rail_shadow',
    assetPath: 'assets/cluster/trip_rail_shadow.png',
    logicalRect: Rect.fromLTWH(0.0, 108.0, 616.0, 218.0),
  ),
  'trip_panel': ClusterSpriteSpec(
    id: 'trip_panel',
    assetPath: 'assets/cluster/trip_panel.png',
    logicalRect: Rect.fromLTWH(0.0, 286.0, 241.0, 29.0),
  ),
  'fuel_rail_base': ClusterSpriteSpec(
    id: 'fuel_rail_base',
    assetPath: 'assets/cluster/fuel_rail_base.png',
    logicalRect: Rect.fromLTWH(199.0, 115.0, 410.0, 200.0),
  ),
  'fuel_cells_off': ClusterSpriteSpec(
    id: 'fuel_cells_off',
    assetPath: 'assets/cluster/fuel_cells_off.png',
    logicalRect: Rect.fromLTWH(329.0, 117.0, 271.0, 167.0),
  ),
  'fuel_cell_0': ClusterSpriteSpec(
    id: 'fuel_cell_0',
    assetPath: 'assets/cluster/fuel_cell_0.png',
    logicalRect: Rect.fromLTWH(329.0, 251.0, 32.0, 33.0),
  ),
  'fuel_cell_1': ClusterSpriteSpec(
    id: 'fuel_cell_1',
    assetPath: 'assets/cluster/fuel_cell_1.png',
    logicalRect: Rect.fromLTWH(362.0, 232.0, 31.0, 32.0),
  ),
  'fuel_cell_2': ClusterSpriteSpec(
    id: 'fuel_cell_2',
    assetPath: 'assets/cluster/fuel_cell_2.png',
    logicalRect: Rect.fromLTWH(393.0, 213.0, 31.0, 32.0),
  ),
  'fuel_cell_3': ClusterSpriteSpec(
    id: 'fuel_cell_3',
    assetPath: 'assets/cluster/fuel_cell_3.png',
    logicalRect: Rect.fromLTWH(424.0, 194.0, 31.0, 32.0),
  ),
  'fuel_cell_4': ClusterSpriteSpec(
    id: 'fuel_cell_4',
    assetPath: 'assets/cluster/fuel_cell_4.png',
    logicalRect: Rect.fromLTWH(455.0, 175.0, 31.0, 32.0),
  ),
  'fuel_cell_5': ClusterSpriteSpec(
    id: 'fuel_cell_5',
    assetPath: 'assets/cluster/fuel_cell_5.png',
    logicalRect: Rect.fromLTWH(487.0, 156.0, 30.0, 31.0),
  ),
  'fuel_cell_6': ClusterSpriteSpec(
    id: 'fuel_cell_6',
    assetPath: 'assets/cluster/fuel_cell_6.png',
    logicalRect: Rect.fromLTWH(518.0, 137.0, 31.0, 31.0),
  ),
  'fuel_cell_7': ClusterSpriteSpec(
    id: 'fuel_cell_7',
    assetPath: 'assets/cluster/fuel_cell_7.png',
    logicalRect: Rect.fromLTWH(549.0, 117.0, 51.0, 32.0),
  ),
  'icon_fuel_pump': ClusterSpriteSpec(
    id: 'icon_fuel_pump',
    assetPath: 'assets/cluster/icon_fuel_pump.png',
    logicalRect: Rect.fromLTWH(267.0, 272.0, 33.0, 34.0),
  ),
  'coolant_rail_base': ClusterSpriteSpec(
    id: 'coolant_rail_base',
    assetPath: 'assets/cluster/coolant_rail_base.png',
    logicalRect: Rect.fromLTWH(638.0, 189.0, 318.0, 55.0),
  ),
  'coolant_cells_off': ClusterSpriteSpec(
    id: 'coolant_cells_off',
    assetPath: 'assets/cluster/coolant_cells_off.png',
    logicalRect: Rect.fromLTWH(755.0, 199.0, 194.0, 11.0),
  ),
  'coolant_cell_0': ClusterSpriteSpec(
    id: 'coolant_cell_0',
    assetPath: 'assets/cluster/coolant_cell_0.png',
    logicalRect: Rect.fromLTWH(755.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_1': ClusterSpriteSpec(
    id: 'coolant_cell_1',
    assetPath: 'assets/cluster/coolant_cell_1.png',
    logicalRect: Rect.fromLTWH(779.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_2': ClusterSpriteSpec(
    id: 'coolant_cell_2',
    assetPath: 'assets/cluster/coolant_cell_2.png',
    logicalRect: Rect.fromLTWH(803.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_3': ClusterSpriteSpec(
    id: 'coolant_cell_3',
    assetPath: 'assets/cluster/coolant_cell_3.png',
    logicalRect: Rect.fromLTWH(827.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_4': ClusterSpriteSpec(
    id: 'coolant_cell_4',
    assetPath: 'assets/cluster/coolant_cell_4.png',
    logicalRect: Rect.fromLTWH(851.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_5': ClusterSpriteSpec(
    id: 'coolant_cell_5',
    assetPath: 'assets/cluster/coolant_cell_5.png',
    logicalRect: Rect.fromLTWH(875.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_6': ClusterSpriteSpec(
    id: 'coolant_cell_6',
    assetPath: 'assets/cluster/coolant_cell_6.png',
    logicalRect: Rect.fromLTWH(899.0, 199.0, 30.0, 11.0),
  ),
  'coolant_cell_7': ClusterSpriteSpec(
    id: 'coolant_cell_7',
    assetPath: 'assets/cluster/coolant_cell_7.png',
    logicalRect: Rect.fromLTWH(923.0, 199.0, 26.0, 11.0),
  ),
  'icon_coolant': ClusterSpriteSpec(
    id: 'icon_coolant',
    assetPath: 'assets/cluster/icon_coolant.png',
    logicalRect: Rect.fromLTWH(696.0, 199.0, 25.0, 36.0),
  ),
  'gear_box_bg': ClusterSpriteSpec(
    id: 'gear_box_bg',
    assetPath: 'assets/cluster/gear_box_bg.png',
    logicalRect: Rect.fromLTWH(838.0, 321.0, 93.0, 96.0),
  ),
  'icon_key_green': ClusterSpriteSpec(
    id: 'icon_key_green',
    assetPath: 'assets/cluster/icon_key_green.png',
    logicalRect: Rect.fromLTWH(31.0, 495.0, 57.0, 30.0),
  ),
};
