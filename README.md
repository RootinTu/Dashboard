# apex_dash

摩托车 Flutter 仪表界面。当前布局使用原生 CustomPainter 和 Flutter 文字组件，按 `web_dashboard/index.html` 的 956×540 坐标重建当前网页；不依赖 WebView 或网络加载页面。

固定参考画面：

```sh
flutter run --dart-define=REFERENCE_PREVIEW=true
```

固定模式跳过启动视频，显示 000、T、60°C、999999 km、9999.9 km 与一半油量（八格中的四格），不启动模拟定时器、设备采集或 MQTT。默认模式保留原有遥测和挡位区域按住加速的交互。

所有内容按 956×540 等比缩放并居中，800×480 屏幕上下各保留约 14px 黑边。文字与图形共同缩放，不跟随系统字体放大单独错位。字体沿用项目内置的 Michroma、Orbitron 和 NotoSansSC，与网页系统字体存在区别；几何同步不代表已经通过安卓实机的像素验收。

## 安卓预览包

```sh
flutter build apk --release --dart-define=REFERENCE_PREVIEW=true --build-number=2
```

输出 `build/app/outputs/flutter-apk/app-release.apk`。这是固定画面预览包，使用项目现有的调试签名配置。需要原有实时模式时省略 `--dart-define=REFERENCE_PREVIEW=true`。

安卓固定预览同时跳过原生插件注册（定位、设备电量、音视频及 JNI），并使用 Skia 兼容渲染；该开关会从 Dart define 同步到 Android BuildConfig。正常构建保留 Flutter 默认渲染选择及插件注册，腾讯定位 SDK 改为实际请求定位时才初始化。预览构建成功仍不等于已经在目标手机上验证不会闪退。

## 验证与截图

```sh
flutter analyze --no-pub
flutter test --no-pub --dart-define=CAPTURE_REFERENCE=true
```

截图测试加载项目字体，并输出实际 Flutter 渲染：

- `build/reference_capture/dashboard_956x540.png`：完整显示区域。
- `build/reference_capture/dashboard_800x480.png`：五寸屏比例预览，含等比缩放黑边。

这些截图用于检查布局，不是自动认定为正确的 golden 基线；最终效果还需目标安卓屏幕核对。

## 同步网页矢量结构

```sh
python tool/sync_cluster_geometry.py
dart format lib/dashboard/site_cluster_geometry.dart
```

脚本将已检入的网页 SVG 路径编译为原生 Dart Path。油量八格绑定控制器数值，最后一格保留加长造型；文字、速度和触摸区域在 Flutter 中独立实现。水温分段保持网页的固定四暗四亮设计，数值继续更新。
