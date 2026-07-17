import 'package:apex_dash/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the CFMOTO-style TFT telemetry', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    expect(find.byKey(const Key('tft-cluster')), findsOneWidget);
    expect(find.byKey(const Key('speed-value')), findsOneWidget);
    expect(find.byKey(const Key('gear-value')), findsOneWidget);
    expect(find.text('ABS'), findsOneWidget);
    expect(find.text('TC'), findsOneWidget);
    expect(find.text('ON'), findsOneWidget);
    expect(find.text('\u603B\u91CC\u7A0B'), findsOneWidget);
    expect(find.text('\u91CC\u7A0B 1'), findsOneWidget);
    expect(find.text('\u7EED\u822A\u91CC\u7A0B'), findsOneWidget);
    expect(find.text('\u84C4\u7535\u6C60\u7535\u538B'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('42\u00B0C'), findsOneWidget);
  });

  testWidgets('fills the RK3566 five inch display', (tester) async {
    tester.view.physicalSize = const Size(800, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));
    expect(clusterRect, Offset.zero & const Size(800, 480));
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

    final speed = tester.widget<Text>(find.byKey(const Key('speed-value')));
    expect(speed.data, '145');
    expect(speed.style!.color, const Color(0xFFFF5E45));

    await gesture.up();
    await tester.pump();
  });

  testWidgets('speed value and unit stay in the right readout', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speedRect = tester.getRect(find.byKey(const Key('speed-value')));
    final unitRect = tester.getRect(find.text('km/h'));
    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));

    expect(speedRect.right, greaterThan(clusterRect.right - 270));
    expect(unitRect.right, greaterThan(clusterRect.right - 130));
    expect(unitRect.top, greaterThan(speedRect.top));
  });

  testWidgets('initial speed is a single reference-style zero', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speed = tester.widget<Text>(find.byKey(const Key('speed-value')));

    expect(speed.data, '0');
    expect(speed.style!.color, const Color(0xFFE9FFFF));
  });
}
