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
  });
}
