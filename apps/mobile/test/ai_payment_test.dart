import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/config/app_routes.dart';
import 'package:needora_mobile/app/repository/customer_repository.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';
import 'package:needora_mobile/app/services/live_service.dart';

import 'helpers.dart';

Map<String, dynamic> intake({List<String> slugs = const ['plumbing'], String status = 'OK'}) => {
      'assessment_id': 'ai-1',
      'status': status,
      'message': '',
      'decision': slugs.length == 1 ? 'SUGGEST' : 'CHOOSE',
      'suggested_slug': slugs.isEmpty ? null : slugs.first,
      'candidates': [for (final s in slugs) {'slug': s, 'name': s, 'confidence': 0.9}],
      'questions': [
        {'text': 'Where is the leak?', 'options': ['Tap', 'Pipe']},
      ],
      'urgency': 'NORMAL',
    };

/// Opens C-11 for a typed problem, as after pressing Continue on C-10.
Future<FakeBackend> openAi(WidgetTester tester, Object? Function(Map<String, dynamic>) reply) async {
  final backend = FakeBackend('customer')..answer('POST', r'^/ai/intake$', reply);
  await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer, backend: backend);
  Get.find<CustomerRepository>().startDraft();
  Get.find<CustomerRepository>().draft.description = 'Water is leaking under the sink';
  Get.toNamed(AppRoutes.cAiProcessing);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
    await settle(tester, frames: 3);
  }
  return backend;
}

Map<String, dynamic> payment(String status) => {
      'id': 'pay-1',
      'code': 'TX-1',
      'job_id': (FakeBackend.fixture('customer', 'job') as Map)['id'],
      'job_title': 'Fan not working',
      'method': status == 'CASH_DUE' ? 'CASH' : 'JAZZCASH',
      'amount': 1650,
      'status': status,
      'test_mode': true,
      'created_at': '2026-12-15T05:10:00+00:00',
    };

void main() {
  setUpAll(loadFonts);

  testWidgets('customer confirms the suggested service and gets its questions', (tester) async {
    await openAi(tester, (_) => intake());
    expect(find.text('Is this the right service?'), findsOneWidget);
    await tapText(tester, 'Continue');

    expect(Get.currentRoute, AppRoutes.cQuestions);
    expect(find.text('Where is the leak?'), findsOneWidget);
    final draft = Get.find<CustomerRepository>().draft;
    expect(draft.categoryId, 'plumbing');
    expect(draft.aiResultId, 'ai-1');
    await closeApp(tester);
  });

  testWidgets('picking the second guess loads the questions of that service', (tester) async {
    final backend = await openAi(tester, (_) => intake(slugs: ['plumbing', 'electrical']));
    expect(find.text('Which one fits better?'), findsOneWidget);
    final second = Get.find<CustomerRepository>().category('electrical').name;
    await tapText(tester, second);
    await tapText(tester, 'Continue');

    expect(Get.find<CustomerRepository>().draft.categoryId, 'electrical');
    expect(backend.calls('GET', r'^/ai/questions/electrical$'), hasLength(1));
    await closeApp(tester);
  });

  testWidgets('with AI off the customer picks the service himself', (tester) async {
    await openAi(tester, (_) => FakeBackend.error(503, 'AI_OFF', 'AI is off.'));
    expect(find.text('Is this the right service?'), findsNothing);
    final name = Get.find<CustomerRepository>().category('plumbing').name;
    expect(find.text(name), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('online payment: only the server answer opens the receipt', (tester) async {
    var status = 'OPEN';
    final job = {...Map<String, dynamic>.from(FakeBackend.fixture('customer', 'job') as Map), 'payment': payment('CASH_DUE')};
    final backend = FakeBackend('customer')
      ..set('job', job)
      ..answer('GET', r'^/payments/options$', (_) => {'cash': true, 'online': true, 'test_mode': true})
      ..answer('POST', r'^/payments/checkout$', (_) => {
            'payment': payment('INITIATED'),
            'checkout': {'status': 'OPEN', 'url': 'https://pay.example.test/x'},
          })
      ..answer('GET', r'^/payments/pay-1/checkout$', (_) => {
            'payment': payment(status == 'PAID' ? 'PAID' : 'INITIATED'),
            'checkout': {'status': status, 'url': 'https://pay.example.test/x'},
          });
    // the browser "opens"
    const channel = 'dev.flutter.pigeon.url_launcher_android.UrlLauncherApi';
    for (final m in ['launchUrl', 'canLaunchUrl', 'openUrlInApp', 'supportsCustomTabs']) {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        '$channel.$m',
        (_) async => const StandardMessageCodec().encodeMessage([true]),
      );
    }
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (_) async => true,
    );

    await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer, backend: backend);
    await Get.find<CustomerRepository>().loadJob(job['id'] as String).timeout(const Duration(seconds: 1), onTimeout: () => Get.find<CustomerRepository>().job(job['id'] as String));
    Get.toNamed(AppRoutes.cGateway, arguments: {'jobId': job['id'], 'method': 1});
    await settle(tester);
    expect(find.textContaining('no real money moves'), findsOneWidget);

    await tapText(tester, 'Continue to secure gateway');
    expect(backend.calls('POST', r'^/payments/checkout$').single.body, {'payment_id': 'pay-1', 'channel': 'JAZZCASH'});
    await tapText(tester, 'Check payment');
    expect(Get.currentRoute, AppRoutes.cGateway); // still open, so no receipt

    status = 'PAID';
    (Get.find<LiveService>() as FakeLive).emit({'type': 'payment.updated'});
    await settle(tester, frames: 14);
    expect(Get.currentRoute, AppRoutes.cReceipt);
    expect(find.textContaining('JazzCash (test)'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('new number is saved only after the server accepts the code', (tester) async {
    final backend = FakeBackend('customer')
      ..answer('POST', r'^/me/phone/verify$', (_) => FakeBackend.error(400, 'OTP_WRONG', 'The code is not correct.'));
    await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer, backend: backend);
    final session = Get.find<SessionRepository>();
    final before = session.customerPhone.value;
    await tester.runAsync(() async {
      await expectLater(session.changePhone('300 5550099', '0000'), throwsA(anything));
    });
    expect(session.customerPhone.value, before);
    expect(backend.calls('POST', r'^/me/phone/verify$').single.body['phone'], '03005550099');
    await closeApp(tester);
  });
}
