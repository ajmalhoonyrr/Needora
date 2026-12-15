// QA helper: taps every tappable thing on every screen and reports taps that
// crash or change nothing visible. Writes test/qa/out/tap_report.txt.
// Run: flutter test test/qa/tap_all_test.dart   (QA_ROUTES=... to limit)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/config/app_pages.dart';
import 'package:needora_mobile/app/config/app_routes.dart';
import 'package:needora_mobile/app/config/material.dart';

import '../helpers.dart';

const screen = Size(412, 2000);

bool _isTarget(Widget w) {
  if (w is InkWell) return w.onTap != null || w.onLongPress != null;
  if (w is ButtonStyleButton) return w.onPressed != null;
  if (w is IconButton) return w.onPressed != null;
  if (w is Switch) return w.onChanged != null;
  if (w is Checkbox) return w.onChanged != null;
  if (w is Slider) return false;
  if (w is GestureDetector) return w.onTap != null || w.onLongPressStart != null || w.onLongPress != null;
  return false;
}

Finder _targets() {
  final all = find.byWidgetPredicate(_isTarget).hitTestable();
  // Skip gesture detectors that belong to text fields.
  return find.byElementPredicate((e) {
    if (!all.evaluate().contains(e)) return false;
    var inField = false;
    e.visitAncestorElements((a) {
      if (a.widget is EditableText || a.widget is TextField) {
        inField = true;
        return false;
      }
      return true;
    });
    return !inField;
  });
}

/// Cheap picture of what is on screen: texts, icons and box colours.
String _fingerprint(WidgetTester tester) {
  final b = StringBuffer(Get.currentRoute);
  for (final w in tester.allWidgets) {
    if (w is Text) b.write('|t${w.data ?? w.textSpan?.toPlainText()}${w.style?.color}');
    if (w is RichText) b.write('|r${w.text.toPlainText()}');
    if (w is Icon) b.write('|i${w.icon?.codePoint}${w.color}');
    if (w is Container) b.write('|c${w.decoration}${w.color}');
    if (w is AnimatedContainer) b.write('|a${w.decoration}');
    if (w is DecoratedBox) b.write('|d${w.decoration}');
    if (w is Switch) b.write('|s${w.value}');
    if (w is EditableText) b.write('|e${w.controller.text}');
    if (w is Opacity) b.write('|o${w.opacity}');
  }
  b.write('|snack${find.byType(SnackBar).evaluate().length}');
  b.write('|dlg${find.byType(Dialog).evaluate().length}${find.byType(BottomSheet).evaluate().length}');
  return b.toString();
}

String _label(Element e) {
  final texts = <String>[];
  void visit(Element el) {
    final w = el.widget;
    if (w is Text && (w.data ?? '').trim().isNotEmpty) texts.add(w.data!.trim());
    if (w is Icon && texts.isEmpty && w.icon != null) texts.add('icon:${w.icon!.codePoint.toRadixString(16)}');
    if (texts.length < 2) el.visitChildren(visit);
  }

  visit(e);
  return texts.isEmpty ? e.widget.runtimeType.toString() : texts.join(' / ').replaceAll('\n', ' ');
}

void main() {
  setUpAll(loadFonts);

  final only = Platform.environment['QA_ROUTES'];
  final routes = only != null && only.isNotEmpty
      ? only.split(',')
      : AppPages.pages.map((p) => p.name).where((r) => r != AppRoutes.splash).toList();
  final report = StringBuffer();

  tearDownAll(() {
    final out = File('test/qa/out/tap_report.txt')..createSync(recursive: true);
    out.writeAsStringSync(report.toString());
  });

  for (final route in routes) {
    testWidgets('tap all on $route', (tester) async {
      await openApp(tester, route, signedInAs: roleFor(route), size: screen);
      await tester.pump(const Duration(seconds: 1));
      final count = _targets().evaluate().length;
      final lines = <String>[];
      await closeApp(tester);

      for (var i = 0; i < count; i++) {
        await openApp(tester, route, signedInAs: roleFor(route), size: screen);
        await tester.pump(const Duration(seconds: 1));
        final targets = _targets().evaluate().toList();
        if (i >= targets.length) break;
        final target = targets[i];
        final label = _label(target);
        final before = _fingerprint(tester);

        try {
          final w = target.widget;
          final center = tester.getCenter(find.byElementPredicate((e) => e == target));
          final longOnly = (w is InkWell && w.onTap == null) ||
              (w is GestureDetector && w.onTap == null);
          if (longOnly) {
            final g = await tester.startGesture(center);
            await tester.pump(const Duration(milliseconds: 900));
            await g.up();
          } else {
            await tester.tapAt(center);
          }
          for (var k = 0; k < 6; k++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
          final error = tester.takeException();
          if (error != null) {
            lines.add('  CRASH  [$label] ${error.toString().split('\n').first}');
          } else if (_fingerprint(tester) == before) {
            lines.add('  NOTHING [$label]');
          }
        } catch (e) {
          lines.add('  CRASH  [$label] ${e.toString().split('\n').first}');
        }
        await closeApp(tester);
      }
      report.writeln('$route  ($count targets)');
      for (final l in lines) {
        report.writeln(l);
      }
    });
  }
}
