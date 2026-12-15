import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:needora_mobile/app/app_widget.dart';
import 'package:needora_mobile/app/config/material.dart';
import 'package:needora_mobile/app/repository/customer_repository.dart';
import 'package:needora_mobile/app/repository/pro_repository.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';
import 'package:needora_mobile/app/services/api_client.dart';
import 'package:needora_mobile/app/services/live_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone sizes we check (logical pixels). Pixel 8 is the default.
const pixel8 = Size(412, 889);
const smallPhone = Size(360, 760);
const tinyPhone = Size(320, 640);

/// Tests use a box font by default, which makes every text wider than on a
/// phone. Loading the real fonts keeps the overflow checks honest.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  const fonts = 'assets/fonts';
  await load('Inter', ['$fonts/Inter-400.ttf', '$fonts/Inter-500.ttf', '$fonts/Inter-600.ttf', '$fonts/Inter-700.ttf']);
  await load('Poppins', ['$fonts/Poppins-500.ttf', '$fonts/Poppins-600.ttf', '$fonts/Poppins-700.ttf', '$fonts/Poppins-800.ttf']);

  final icons = File('${Platform.environment['FLUTTER_ROOT'] ?? 'D:/flutter_sdk'}/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  if (icons.existsSync()) await load('MaterialIcons', [icons.path]);
}

/// One request the app sent to the fake backend.
class SentRequest {
  SentRequest(this.method, this.path, this.body, this.headers);

  final String method;
  final String path;
  final Map<String, dynamic> body;
  final Map<String, String> headers;
}

/// Stands in for the FastAPI backend. GET answers come from the JSON files in
/// test/fixtures (recorded from the real dev server with the demo accounts),
/// POST / PATCH answers can be set per test with [answer].
class FakeBackend {
  FakeBackend(this.role) {
    client = MockClient(_handle);
  }

  /// 'customer' or 'pro', picks the fixture folder.
  final String role;
  late final http.Client client;

  final sent = <SentRequest>[];
  final _answers = <(String, RegExp), Object? Function(Map<String, dynamic> body)>{};
  final _overrides = <String, Object?>{};

  static final _cache = <String, Object?>{};

  /// Fixture file as JSON, e.g. fixture('customer', 'job').
  static dynamic fixture(String role, String name) {
    final key = '$role/$name';
    final cached = _cache.putIfAbsent(key, () => jsonDecode(File('test/fixtures/$key.json').readAsStringSync()));
    // hand out a fresh copy so a test can change it freely
    return jsonDecode(jsonEncode(cached));
  }

  dynamic load(String name) => _overrides.containsKey(name) ? jsonDecode(jsonEncode(_overrides[name])) : fixture(role, name);

  /// Replaces what a fixture returns for the rest of the test (e.g. the job after it changed).
  void set(String name, Object? data) => _overrides[name] = data;

  /// Sets the answer for a write call, e.g. answer('POST', r'^/jobs/[^/]+/cancel$', (_) => {...}).
  void answer(String method, String pattern, Object? Function(Map<String, dynamic> body) reply) {
    _answers[(method, RegExp(pattern))] = reply;
  }

  /// Requests sent with this method whose path matches [pattern].
  List<SentRequest> calls(String method, String pattern) =>
      sent.where((r) => r.method == method && RegExp(pattern).hasMatch(r.path)).toList();

  Future<http.Response> _handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1', '');
    final body = request.body.isEmpty ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(request.body) as Map);
    sent.add(SentRequest(request.method, path, body, request.headers));

    for (final entry in _answers.entries) {
      if (entry.key.$1 == request.method && entry.key.$2.hasMatch(path)) {
        final reply = entry.value(body);
        // a test can answer with its own response, e.g. an error status
        return reply is http.Response ? reply : _json(reply);
      }
    }
    if (request.method == 'GET') return _json(_get(path));
    return _json(_write(request.method, path));
  }

  Object? _get(String path) {
    final shared = {'/me': 'me', '/categories': 'categories', '/zones': 'zones', '/notifications': 'notifications', '/support/tickets': 'tickets'};
    if (shared.containsKey(path)) return load(shared[path]!);
    if (role == 'customer') {
      final routes = {'/jobs': 'jobs', '/addresses': 'addresses', '/payments': 'payments', '/public/stats': 'stats'};
      if (routes.containsKey(path)) return load(routes[path]!);
      if (RegExp(r'^/jobs/[^/]+/matches$').hasMatch(path)) return load('matches');
      if (RegExp(r'^/jobs/[^/]+/messages$').hasMatch(path)) return load('messages');
      if (RegExp(r'^/jobs/[^/]+$').hasMatch(path)) return load('job');
    } else {
      final routes = {
        '/pro/me': 'pro_me',
        '/pro/me/status': 'status',
        '/pro/dashboard': 'dashboard',
        '/pro/leads': 'leads',
        '/pro/jobs': 'jobs',
        '/pro/earnings': 'earnings',
        '/pro/reviews': 'reviews',
      };
      if (routes.containsKey(path)) return load(routes[path]!);
      if (RegExp(r'^/pro/leads/[^/]+$').hasMatch(path)) return load('lead');
      if (RegExp(r'^/pro/jobs/[^/]+$').hasMatch(path)) return load('job');
      if (RegExp(r'^/pro/transactions/[^/]+$').hasMatch(path)) {
        return ((load('earnings') as Map)['transactions'] as List).first;
      }
    }
    return {'items': []};
  }

  // Write calls nobody set an answer for: reply with the record the screen most likely reloads.
  Object? _write(String method, String path) {
    if (path == '/auth/password/login') return {'access_token': 'test-token', 'is_new_user': false, 'user': load('me')};
    if (path == '/auth/otp/verify') return {'access_token': 'test-token', 'is_new_user': false, 'user': load('me')};
    if (role == 'customer' && (path.startsWith('/jobs') || path.startsWith('/quotes'))) return load('job');
    if (role == 'pro' && (path.startsWith('/pro/jobs') || path.startsWith('/pro/leads'))) return load('job');
    if (path == '/me' && method == 'PATCH') return load('me');
    return {'ok': true};
  }

  /// Error reply in the backend's format, for [answer].
  static http.Response error(int status, String code, String message) => http.Response(
        jsonEncode({'error': {'code': code, 'message': message, 'request_id': 'test'}}),
        status,
        headers: {'content-type': 'application/json'},
      );

  http.Response _json(Object? data) => http.Response.bytes(
        utf8.encode(jsonEncode(data)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
}

/// Live events without a socket: tests push them with [emit].
class FakeLive extends LiveService {
  FakeLive(super.api);

  final _events = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> get events => _events.stream;

  @override
  void connect() {}

  @override
  void disconnect() {}

  void emit(Map<String, dynamic> event) => _events.add(event);
}

/// Role a route belongs to, so each screen opens with the right session.
AppRole roleFor(String route) => route.startsWith('/p') ? AppRole.professional : AppRole.customer;

/// Starts the app on [route] against a fake backend. With [signedInAs] the
/// phone already has a token, like a returning user.
Future<FakeBackend> openApp(
  WidgetTester tester,
  String route, {
  AppRole? signedInAs,
  FakeBackend? backend,
  Size size = pixel8,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  // no GPS in tests: the location service reports as switched off
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
  );
  // permission plugin: "open phone settings" just says it worked
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (call) async => call.method == 'openAppSettings' ? true : null,
  );

  final fake = backend ?? FakeBackend(signedInAs == AppRole.professional ? 'pro' : 'customer');
  Get.reset();
  SharedPreferences.setMockInitialValues({
    if (signedInAs != null) ...{
      'access_token': 'test-token',
      'signed_in': true,
      'onboarded': true,
      'role': signedInAs == AppRole.professional ? 'pro' : 'customer',
    },
  });
  final prefs = await SharedPreferences.getInstance();
  final api = Get.put(ApiClient(prefs, client: fake.client), permanent: true);
  Get.put<LiveService>(FakeLive(api), permanent: true);
  final session = Get.put(SessionRepository(prefs), permanent: true);
  Get.put(CustomerRepository(), permanent: true);
  Get.put(ProRepository(), permanent: true);
  if (signedInAs != null) await session.loadMe();

  await tester.pumpWidget(NeedoraApp(initialRoute: route));
  await settle(tester);
  return fake;
}

/// Lets the fake requests finish and the frames settle (no pumpAndSettle:
/// some screens have endless animations).
Future<void> settle(WidgetTester tester, {int frames = 8}) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Removes the app so controllers close and their timers stop.
Future<void> closeApp(WidgetTester tester) async {
  // the pro sends his location every 30 s while online, stop that first
  if (Get.isRegistered<ProRepository>()) Get.find<ProRepository>().stopAll();
  // a sheet that is still sliding in must finish its animation before the app goes
  if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpWidget(const SizedBox());
  // let delayed work (splash check, toasts) finish while the services still exist
  await tester.pump(const Duration(seconds: 10));
  Get.reset();
}

/// Taps the last widget showing [text] and lets the app settle.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  expect(finder, findsWidgets, reason: 'No "$text" on ${Get.currentRoute}');
  await tester.ensureVisible(finder.last);
  await tester.tap(finder.last);
  await settle(tester);
}
