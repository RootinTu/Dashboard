import 'package:apex_dash/main.dart';
import 'package:apex_dash/dashboard/dashboard_screen.dart';
import 'package:apex_dash/dashboard/site_speed_painter.dart';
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
    expect(find.text('N'), findsOneWidget);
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

  testWidgets('initial speed uses traced digits and an accessible label', (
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
}
