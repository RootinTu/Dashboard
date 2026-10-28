# apex_dash

摩托车 Flutter 仪表界面。参考照片仅用于显示区域的矢量重建，不包含外壳和车把。目前是近似复刻，尚未完成截图校准。

## 仪表预览

正常模式保留模拟速度、转速与挡位交互，按住绿色挡位区域加速。

固定参考画面：

```sh
flutter run --dart-define=REFERENCE_PREVIEW=true
```

该模式跳过启动视频，固定显示 000、N、60°C 和照片里程数，不启动模拟定时器、设备采集或 MQTT。外画布 800×480，内容居中 800×390，等比缩放保留黑边。仪表区域文字不单独跟随系统字体放大，而是与矢量图形一起按画布等比缩放，避免固定坐标错位；速度和挡位仍保留语义标签。

## 验证

```sh
flutter analyze
flutter test
```

新增测试覆盖数字空心轮廓、前导零明暗、固定预览、动态速度读数、转速白段/红段填充增长，以及无效遥测值的边界处理。已在用户批准的更宽执行权限下完成实际验证：Flutter 分析无问题，完整测试 22 项通过、1 项按默认设置跳过；单独启用截图测试也已通过并导出真实 Flutter 画面。此前受限环境中的 0xC0000142 启动错误已通过切换执行权限解决。以上是上一版的实际验证结果。本轮根据并排截图将转速斜坡改为四个宽分段，并调整亮条位置和速度单位字号；这些最新校准尚未重新运行测试或导出截图，因为新的提权执行请求超时且未启动后台任务。不能将上一版测试通过视为最新校准的验证结果，也不能视为像素级还原。

### 导出实际 Flutter 画面

```sh
flutter test test/reference_capture_test.dart --dart-define=CAPTURE_REFERENCE=true
```

截图测试显式加载项目字体，使用固定预览且不连接手机插件或 MQTT。执行成功后导出：

- `build/reference_capture/dashboard_800x480.png`：完整画布，含上下各 45px 黑边。
- `build/reference_capture/display_800x390.png`：仅显示区域，便于与参考图中的屏幕区域等比对照。

此测试默认跳过；导出图片不等于通过视觉验收，也不会把当前近似画面自动登记为正确的 golden 基线。需人工对照字形、转速带、文字和图标位置后继续校准。

## Flutter 资源

- [Lab](https://docs.flutter.dev/get-started/codelab)
- [Cookbook](https://docs.flutter.dev/cookbook)
- [Flutter documentation](https://docs.flutter.dev/)
