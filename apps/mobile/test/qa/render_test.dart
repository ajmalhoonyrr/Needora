// QA helper: renders screens to PNG files for visual review.
// Run: flutter test test/qa/render_test.dart --update-goldens
// Optional env: QA_ROUTES=/c/home,/p/home  QA_HEIGHT=1400
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:needora_mobile/app/app_widget.dart';
import 'package:needora_mobile/app/config/app_pages.dart';
import 'package:needora_mobile/app/config/material.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);

  final only = Platform.environment['QA_ROUTES'];
  final height = double.tryParse(Platform.environment['QA_HEIGHT'] ?? '') ?? 1400;
  final routes = only != null && only.isNotEmpty ? only.split(',') : AppPages.pages.map((p) => p.name).toList();

  for (final route in routes) {
    testWidgets('render $route', (tester) async {
      await openApp(tester, route, signedInAs: route == '/' ? null : roleFor(route), size: Size(412, height));
      // Let asset images decode for real, then settle the frame.
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 150)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      final name = route == '/' ? 'splash' : route.substring(1).replaceAll('/', '_');
      await expectLater(find.byType(NeedoraApp), matchesGoldenFile('out/$name.png'));
      await closeApp(tester);
    });
  }
}
