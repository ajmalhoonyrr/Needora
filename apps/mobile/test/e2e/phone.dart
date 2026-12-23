import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:needora_mobile/app/app_widget.dart';
import 'package:needora_mobile/app/config/material.dart';
import 'package:needora_mobile/app/repository/customer_repository.dart';
import 'package:needora_mobile/app/repository/pro_repository.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';
import 'package:needora_mobile/app/services/api_client.dart';
import 'package:needora_mobile/app/services/live_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const apiUrl = String.fromEnvironment('API_BASE_URL');

/// These tests talk to a running backend. Without --dart-define=API_BASE_URL they are skipped.
bool needsBackend() {
  if (const bool.hasEnvironment('API_BASE_URL')) return false;
  test('needs a running backend', () {}, skip: 'start one and pass API_BASE_URL');
  return true;
}

/// One phone with its own saved login. The app keeps its services in GetX, so
/// only one phone is "in the hand" at a time: [pickUp] puts the other one away.
class Phone {
  Phone(this.name, this.tester);

  final String name;
  final WidgetTester tester;
  Map<String, Object> _saved = {};
  int _shot = 0;
  static Phone? _inHand;

  /// Links the app wanted to open outside (payment page, dialer...).
  static final opened = <String>[];

  Future<void> pickUp() async {
    if (_inHand != null && _inHand != this) await _inHand!.putAway();
    if (_inHand == this) return;
    _inHand = this;
    await tester.binding.setSurfaceSize(const Size(412, 915));
    _mockPlugins();
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(_saved);
    final prefs = await SharedPreferences.getInstance();
    final api = Get.put(ApiClient(prefs), permanent: true);
    Get.put(LiveService(api), permanent: true);
    Get.put(SessionRepository(prefs), permanent: true);
    Get.put(CustomerRepository(), permanent: true);
    Get.put(ProRepository(), permanent: true);
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('phone'), child: NeedoraApp(key: UniqueKey())));
    await wait(4);
  }

  Future<void> putAway() async {
    final prefs = await SharedPreferences.getInstance();
    _saved = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
    Get.find<ProRepository>().stopAll();
    Get.find<LiveService>().disconnect();
    await tester.pumpWidget(const SizedBox());
    await wait(1);
    Get.reset();
    _inHand = null;
  }

  Future<void> wait([double seconds = 1.2]) async {
    final end = DateTime.now().add(Duration(milliseconds: (seconds * 550).round()));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Everything readable on the screen, to find out what the user sees.
  String get screen {
    final seen = <String>[];
    for (final e in find.byType(RichText).hitTestable().evaluate()) {
      final t = (e.widget as RichText).text.toPlainText().trim();
      if (t.isNotEmpty && t.codeUnitAt(0) < 0xE000) seen.add(t);
    }
    return seen.join(' | ');
  }

  Future<void> see(Object what, {double within = 8}) async {
    final finder = what is Finder ? what : find.textContaining(what as String, findRichText: true);
    final end = DateTime.now().add(Duration(milliseconds: (within * 1000).round()));
    while (finder.evaluate().isEmpty && DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (finder.evaluate().isEmpty) {
      await shot('MISSING');
      fail('$name: "$what" not found on ${Get.currentRoute}\n$screen');
    }
  }

  Future<void> tap(Object what, {double then = 1.2, bool last = true}) async {
    final finder = what is Finder ? what : find.text(what as String, findRichText: true);
    await see(finder);
    final target = last ? finder.last : finder.first;
    await tester.ensureVisible(target);
    await wait(0.4);
    await tester.tap(target, warnIfMissed: true);
    await wait(then);
    _check();
  }

  /// Types into the n-th text field on the screen.
  Future<void> type(int field, String text) async {
    final f = find.byType(EditableText).at(field);
    await tester.ensureVisible(f);
    await tester.enterText(f, text);
    await wait(0.4);
  }

  void _check() {
    final error = tester.takeException();
    if (error != null) fail('$name: crash on ${Get.currentRoute}: $error');
  }

  Future<void> shot(String label) async {
    _check();
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('phone')));
    final image = await box.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final n = (++_shot).toString().padLeft(2, '0');
    File('build/e2e/$name-$n-$label.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    // ignore: avoid_print
    print('[$name $n $label] ${Get.currentRoute} :: $screen');
  }

  void _mockPlugins() {
    final m = tester.binding.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/geolocator'),
        (c) async => c.method == 'isLocationServiceEnabled' ? false : null);
    m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'),
        (c) async => c.method == 'openAppSettings' ? true : null);
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (c) async => Directory.systemTemp.path);
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/image_picker'),
        (c) async {
      final photo = File('assets/images/photo_pipes.jpg').absolute.path;
      return c.method == 'pickMultiImage' ? [photo] : photo;
    });
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), (c) async {
      opened.add('${(c.arguments as Map)['url']}');
      return true;
    });
  }
}

/// Talks to the backend directly to get a job quickly to the point a test needs.
class Server {
  final Map<String, Map<String, dynamic>> _me = {};

  Future<dynamic> call(String method, String path, String who, [Object? body]) async {
    final req = http.Request(method, Uri.parse('$apiUrl/api/v1$path'))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Authorization'] = 'Bearer ${_me[who]?['access_token']}'
      ..body = jsonEncode(body ?? {});
    final res = await http.Response.fromStream(await req.send());
    if (res.statusCode >= 400) throw '$method $path as $who: ${res.statusCode} ${res.body}';
    return jsonDecode(res.body);
  }

  Future<void> login(String who, String phone, String role) async {
    await call('POST', '/auth/otp/request', who, {'phone': phone});
    _me[who] = role == 'staff'
        ? await call('POST', '/auth/staff/login', who, {'phone': phone, 'code': '1234'})
        : await call('POST', '/auth/otp/verify', who, {'phone': phone, 'code': '1234', 'role': role});
  }

  /// A phone where [who] is already signed in.
  Phone phone(String who, WidgetTester tester, {required bool pro}) => Phone(who, tester)
    .._saved = {
      'role': pro ? 'pro' : 'customer',
      'signed_in': true,
      'onboarded': true,
      'access_token': _me[who]!['access_token'] as String,
    };

  /// Plumbing job from Sara to Bilal. [upTo]: sent, accepted, arrived, quoted, started, done.
  Future<String> job(String title, String upTo) async {
    const steps = ['sent', 'accepted', 'arrived', 'quoted', 'started', 'done'];
    bool past(String s) => steps.indexOf(upTo) >= steps.indexOf(s);
    final cats = (await call('GET', '/categories', 'sara'))['items'] as List;
    final address = ((await call('GET', '/addresses', 'sara'))['items'] as List).first;
    final id = (await call('POST', '/jobs', 'sara', {
      'category_id': cats.firstWhere((c) => c['slug'] == 'plumbing')['id'],
      'title': title,
      'description': title,
      'address_id': address['id'],
      'customer_confirmed_category': true,
      'preferred_from': DateTime.now().toUtc().add(const Duration(days: 1)).toIso8601String(),
    }))['id'] as String;
    final pros = (await call('GET', '/jobs/$id/matches', 'sara'))['items'] as List;
    await call('POST', '/jobs/$id/request-pro', 'sara', {'professional_id': pros.firstWhere((p) => p['name'] == 'Bilal Ahmed')['id']});
    if (!past('accepted')) return id;
    final leads = (await call('GET', '/pro/leads', 'bilal'))['items'] as List;
    await call('POST', '/pro/leads/${leads.firstWhere((l) => '$l'.contains(title))['id']}/accept', 'bilal');
    if (!past('arrived')) return id;
    await call('POST', '/pro/jobs/$id/depart', 'bilal');
    await call('POST', '/pro/jobs/$id/arrive', 'bilal', {'code': null});
    if (!past('quoted')) return id;
    final quote = await call('POST', '/pro/jobs/$id/quotes', 'bilal', {
      'items': [
        {'label': 'Change washer', 'amount': 1000, 'kind': 'labour'}
      ],
      'scope': 'Worn washer',
      'include_visit_fee': true,
    });
    if (!past('started')) return id;
    await call('POST', '/quotes/${quote['id']}/accept', 'sara');
    await call('POST', '/pro/jobs/$id/start', 'bilal');
    if (!past('done')) return id;
    await call('POST', '/pro/jobs/$id/request-completion', 'bilal', {'note': 'Done', 'media': []});
    return id;
  }
}
