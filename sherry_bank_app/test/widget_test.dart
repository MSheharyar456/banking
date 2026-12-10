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

  testWidgets(
      'OnboardingScreen flows across all 3 slides, Back navigation, and MpinScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen()),
    );
    await tester.pumpAndSettle();

    // Slide 1 verification
    expect(find.text('Your Bank,'), findsOneWidget);
    expect(find.text('In Your Hands'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Advance to Slide 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Manage Your Money'), findsOneWidget);
    expect(find.text('with Ease'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Verify Back returns to Slide 1
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Your Bank,'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Advance to Slide 2 and then Slide 3
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 3 verification
    expect(find.text('Safe, Simple &'), findsOneWidget);
    expect(find.text('Always With You'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started to navigate to MpinScreen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(MpinScreen), findsOneWidget);
  });

  testWidgets('All 3 onboarding slides fit compact screens without overflow',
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
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Manage Your Money'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Safe, Simple &'), findsOneWidget);
    expect(find.text('Always With You'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
