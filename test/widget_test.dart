import 'package:apex_dash/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the reference TFT telemetry', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    expect(find.byKey(const Key('tft-cluster')), findsOneWidget);
    expect(find.byKey(const Key('speed-value')), findsOneWidget);
    expect(find.byKey(const Key('gear-value')), findsOneWidget);
    expect(find.text('TRIP A'), findsOneWidget);
    expect(find.text('RANGE'), findsOneWidget);
    expect(find.text('SPORT'), findsOneWidget);
    expect(find.byKey(const Key('engine-sound-profile')), findsOneWidget);
    expect(find.textContaining('675SR'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('42°C'), findsOneWidget);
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
      tester.getCenter(find.byKey(const Key('gear-value'))),
    );
    await tester.pump(const Duration(seconds: 30));

    final speed = tester.widget<Text>(find.byKey(const Key('speed-value')));
    final speedSpan = speed.textSpan! as TextSpan;
    expect(speedSpan.toPlainText(), '145');
    for (final digit in speedSpan.children!) {
      expect((digit as TextSpan).style!.color, const Color(0xFFFF2336));
    }

    await gesture.up();
    await tester.pump();
  });

  testWidgets('speed value stays next to its unit', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speedRect = tester.getRect(find.byKey(const Key('speed-value')));
    final unitRect = tester.getRect(find.text('km/h'));
    final clusterRect = tester.getRect(find.byKey(const Key('tft-cluster')));
    final gap = unitRect.left - speedRect.right;

    expect(gap, inInclusiveRange(0, 12));
    expect(speedRect.left - clusterRect.left, lessThan(100));
  });

  testWidgets('speed uses dim leading zero placeholders', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ApexDashApp(showBootAnimation: false));
    await tester.pump();

    final speed = tester.widget<Text>(find.byKey(const Key('speed-value')));
    final speedSpan = speed.textSpan! as TextSpan;
    final digits = speedSpan.children!.cast<TextSpan>().toList();

    expect(speedSpan.toPlainText(), '000');
    expect(digits[0].style!.color, const Color(0xFF3B4447));
    expect(digits[1].style!.color, const Color(0xFF3B4447));
    expect(digits[2].style!.color, Colors.white);
  });
}
