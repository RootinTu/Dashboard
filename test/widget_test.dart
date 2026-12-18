import 'package:apex_dash/main.dart';
import 'package:apex_dash/dashboard/cluster_sprite_atlas.dart';
import 'package:apex_dash/dashboard/dashboard_painters.dart';
import 'package:apex_dash/dashboard/dashboard_screen.dart';
import 'package:apex_dash/dashboard/function_icons_painter.dart';
import 'package:apex_dash/dashboard/site_speed_painter.dart';
import 'package:apex_dash/dashboard/warning_icons_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final viewport in <Size>[
    const Size(800, 480),
    const Size(1280, 720),
    const Size(480, 320),
  ]) {
    testWidgets('fixed canvas scales together at $viewport with large text', (
      tester,
    ) async {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const DashboardScreen(referencePreview: true),
        ),
      );
      final cluster = tester.getRect(find.byKey(const Key('tft-cluster')));
      final expectedScale = viewport.width / 956 < viewport.height / 540
          ? viewport.width / 956
          : viewport.height / 540;
      expect(cluster.width, closeTo(956 * expectedScale, .001));
      expect(cluster.height, closeTo(540 * expectedScale, .001));
      expect(cluster.center.dx, closeTo(viewport.width / 2, .001));
      expect(cluster.center.dy, closeTo(viewport.height / 2, .001));
      final speed = tester.getRect(find.byKey(const Key('speed-value')));
      expect(speed.width, closeTo(360 * expectedScale, .001));
      expect(speed.height, closeTo(96 * expectedScale, .001));
      final tripContext = tester.element(find.text('TRIP'));
      expect(MediaQuery.textScalerOf(tripContext).scale(14), 14);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('reference preview uses photograph values without live updates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen(referencePreview: true)),
    );
    // The odometer is composed from separate runs so each can be placed and
    // stretched to the photograph's ink width.
    expect(find.text('ODO'), findsOneWidget);
    expect(find.byKey(const Key('odo-value')), findsOneWidget);
    expect(find.text('km'), findsOneWidget);
    expect(find.text('9999.9 km'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('°C'), findsNWidgets(3));
    final paint = tester.widget<CustomPaint>(
      find.byKey(const Key('speed-value')),
    );
    expect((paint.painter! as SiteSpeedPainter).speed, 0);
    await tester.pump(const Duration(seconds: 30));
    expect(
      tester.widget<CustomPaint>(find.byKey(const Key('speed-value'))).painter,
      same(paint.painter),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('renders the supersport reference cluster', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    expect(find.byKey(const Key('tft-cluster')), findsOneWidget);
    expect(find.byKey(const Key('speed-value')), findsOneWidget);
    expect(find.byKey(const Key('gear-value')), findsOneWidget);
    expect(find.text('FW'), findsOneWidget);
    expect(find.text('RW'), findsOneWidget);
    expect(find.textContaining('ODO'), findsOneWidget);
    expect(find.text('TRIP'), findsOneWidget);
    final averageSpeedLabel = tester.widget<Text>(find.text('平均车速'));
    expect(averageSpeedLabel.style?.fontFamily, 'NotoSansSC');
    expect(find.text('T'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('°C'), findsNWidgets(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('preserves web aspect ratio on the RK3566 five inch display', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));
    expect(clusterRect.width, 800);
    expect(clusterRect.height, closeTo(800 * 540 / 956, .001));
    expect(clusterRect.center.dx, closeTo(400, .001));
    expect(clusterRect.center.dy, closeTo(240, .001));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('holding the gear value accelerates', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('throttle-hit-target'))),
    );
    await tester.pump(const Duration(seconds: 30));

    final speed = tester.widget<CustomPaint>(
      find.byKey(const Key('speed-value')),
    );
    final painter = speed.painter! as SiteSpeedPainter;
    expect(painter.speed, 145);
    expect(painter.warning, isTrue);

    await gesture.up();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('speed value and unit stay in the upper left readout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speedRect = tester.getRect(find.byKey(const Key('speed-value')));
    final unitRect = tester.getRect(find.text('km/h').first);
    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));

    expect(speedRect.left, lessThan(clusterRect.left + 100));
    expect(unitRect.left, greaterThan(speedRect.left));
    expect(unitRect.top, lessThan(speedRect.bottom));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('initial speed uses racing digits and an accessible label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speed = tester.widget<CustomPaint>(
      find.byKey(const Key('speed-value')),
    );
    expect((speed.painter! as SiteSpeedPainter).speed, 0);
    expect((speed.painter! as SiteSpeedPainter).warning, isFalse);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == '000 km/h',
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('live mode idles at zero rpm and renders 368G warning bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final clusterPaint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SupersportClusterPainter,
      ),
    );
    expect((clusterPaint.painter! as SupersportClusterPainter).rpm, 0);
    expect(find.byType(ClusterWarningBar), findsOneWidget);
    expect(find.byType(ClusterFunctionBar), findsOneWidget);

    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));
    final warningRect = tester.getRect(find.byType(ClusterWarningBar));
    final functionRect = tester.getRect(find.byType(ClusterFunctionBar));
    final scaleY = clusterRect.height / 540;
    // 故障与转向灯位于第一条橙色分隔线 (y=52) 下方，功能灯位于第二条橙色分隔线 (y=478) 上方。
    expect(warningRect.top, greaterThan(clusterRect.top + 52 * scaleY));
    expect(functionRect.bottom, lessThan(clusterRect.top + 478 * scaleY));

    // 手把加热与坐垫加热支持点击切换
    Semantics gripSemantics() => tester.widget<Semantics>(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == '手把加热',
      ),
    );
    expect(gripSemantics().properties.toggled, isTrue);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == '手把加热',
      ),
    );
    await tester.pump();
    expect(gripSemantics().properties.toggled, isFalse);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen(referencePreview: true)),
    );
    await tester.pump();
    expect(find.byType(ClusterWarningBar), findsNothing);
    expect(find.byType(ClusterFunctionBar), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scale labels 0 to 7 light up white progressively with rpm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    Color labelColor(String digit) {
      final text = tester.widget<Text>(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.data == digit &&
              w.style?.fontSize == 23 &&
              w.style?.fontStyle == FontStyle.italic,
        ),
      );
      return text.style!.color!;
    }

    expect(labelColor('0'), Colors.white);
    for (var i = 1; i <= 7; i++) {
      expect(labelColor('$i'), const Color(0xFF777779));
    }

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('throttle-hit-target'))),
    );
    double currentRpm = 0;
    for (var step = 0; step < 80; step++) {
      await tester.pump(const Duration(milliseconds: 50));
      final clusterPaint = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is SupersportClusterPainter,
        ),
      );
      currentRpm = (clusterPaint.painter! as SupersportClusterPainter).rpm;
      if (currentRpm >= 2.0 && currentRpm < 6.0) {
        break;
      }
    }

    expect(currentRpm, greaterThanOrEqualTo(2.0));
    expect(currentRpm, lessThan(6.0));
    for (var i = 0; i <= 7; i++) {
      expect(
        labelColor('$i'),
        i <= currentRpm ? Colors.white : const Color(0xFF777779),
      );
    }

    await gesture.up();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'CVT gear box defaults to T, toggles S on tap, and holds throttle',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
      await tester.pump();

      String gearLabel() => tester
          .widget<Semantics>(find.byKey(const Key('gear-value')))
          .properties
          .label!;

      expect(gearLabel(), 'T');

      final target = find.byKey(const Key('throttle-hit-target'));
      await tester.tap(target);
      await tester.pump();
      expect(gearLabel(), 'S');

      final hold = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(seconds: 2));
      await hold.up();
      await tester.pump();

      final speedPainter =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('speed-value')))
                  .painter!
              as SiteSpeedPainter;
      expect(speedPainter.speed, greaterThan(0));
      expect(gearLabel(), 'S');

      await tester.tap(target);
      await tester.pump();
      expect(gearLabel(), 'T');

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('loads all split PNG cluster sprites and renders with atlas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final atlas = await tester.runAsync(
      () => ClusterSpriteAtlas.ensureLoaded(),
    );
    expect(atlas, isNotNull);
    expect(atlas!.spriteCount, 31);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final clusterPaint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SupersportClusterPainter,
      ),
    );
    expect((clusterPaint.painter! as SupersportClusterPainter).sprites, atlas);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    '368G boot animation shows ZONTES splash then runs self-check sweep',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ApexDashApp(showBootAnimation: true));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('ZONTES'), findsOneWidget);
      expect(find.text('368G'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1450));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byKey(const Key('tft-cluster')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 550));

      final midCluster = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is SupersportClusterPainter,
        ),
      );
      expect(
        (midCluster.painter! as SupersportClusterPainter).rpm,
        greaterThan(5.0),
      );

      await tester.pump(const Duration(milliseconds: 1300));

      final settledCluster = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is SupersportClusterPainter,
        ),
      );
      expect((settledCluster.painter! as SupersportClusterPainter).rpm, 0);
      expect(find.text('T'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
