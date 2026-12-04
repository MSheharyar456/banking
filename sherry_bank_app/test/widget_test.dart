import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sherry_bank_app/main.dart';
import 'package:sherry_bank_app/screens/auth/mpin_screen.dart';
import 'package:sherry_bank_app/screens/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('Sherry Bank splash transitions cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const SherryBankApp());

    await tester.pump();
    expect(find.text('SBP Licensed EMI Framework'), findsOneWidget);

    // Pump past splash network handshake & 1800ms delay so no pending timers remain
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders Figma copy and navigates to MpinScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Bank,'), findsOneWidget);
    expect(find.text('In Your Hands'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.byType(MpinScreen), findsOneWidget);
  });

  testWidgets('OnboardingScreen fits compact screens without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Bank,'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
