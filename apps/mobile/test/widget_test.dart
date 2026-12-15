import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/config/app_pages.dart';
import 'package:needora_mobile/app/config/app_routes.dart';
import 'package:needora_mobile/app/config/material.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('first run asks for the mode, customer goes to onboarding', (tester) async {
    await openApp(tester, AppRoutes.splash);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);

    expect(find.text('How will you use Needora?'), findsOneWidget);
    await tapText(tester, 'Continue');

    expect(Get.currentRoute, AppRoutes.cOnboarding);
    await closeApp(tester);
  });

  testWidgets('customer shell shows the backend data on every tab', (tester) async {
    await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer);
    expect(find.text('Hi Ajmal'), findsOneWidget);
    // home strip comes from /public/stats, not fixed numbers
    expect(find.text('9'), findsOneWidget);
    expect(find.text('5.0/5'), findsOneWidget);
    expect(find.text('1,200+'), findsNothing);

    for (final tab in ['Browse', 'Jobs', 'Alerts', 'Profile', 'Home']) {
      await tester.tap(find.text(tab).last);
      await settle(tester, frames: 4);
      expect(tester.takeException(), isNull, reason: tab);
    }
    await closeApp(tester);
  });

  testWidgets('pro shell shows the backend data on every tab', (tester) async {
    await openApp(tester, AppRoutes.pShell, signedInAs: AppRole.professional);
    expect(find.textContaining('Bilal'), findsWidgets);

    for (final tab in ['Requests', 'Jobs', 'Earnings', 'Profile', 'Home']) {
      await tester.tap(find.text(tab).last);
      await settle(tester, frames: 4);
      expect(tester.takeException(), isNull, reason: tab);
    }
    await closeApp(tester);
  });

  // Every screen must open with real backend data (recorded fixtures) and
  // without layout errors, on a Pixel 8, a small phone, a tiny phone and with
  // large text. This is the overflow guard.
  final screens = AppPages.pages.map((p) => p.name).where((name) => name != AppRoutes.splash);
  final setups = {
    'pixel 8': (pixel8, 1.0),
    'small phone': (smallPhone, 1.0),
    'tiny phone': (tinyPhone, 1.0),
    'large text': (smallPhone, 1.3),
  };
  for (final setup in setups.entries) {
    group(setup.key, () {
      for (final route in screens) {
        testWidgets('opens $route', (tester) async {
          final (size, scale) = setup.value;
          await openApp(tester, route, signedInAs: roleFor(route), size: size, textScale: scale);

          expect(tester.takeException(), isNull);
          expect(find.byType(Scaffold), findsWidgets);
          await closeApp(tester);
        });
      }
    });
  }
}
