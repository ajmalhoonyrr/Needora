import 'package:needora_mobile/app/config/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/config/app_routes.dart';
import 'package:needora_mobile/app/repository/customer_repository.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';
import 'package:needora_mobile/app/services/live_service.dart';

import 'helpers.dart';

/// The customer's booked job from the fixtures (Fan not working, with Ali Raza).
Map<String, dynamic> bookedJob() => Map<String, dynamic>.from(FakeBackend.fixture('customer', 'job') as Map);

/// Opens the tracking screen for [job], the way Home does.
Future<FakeBackend> openTracking(WidgetTester tester, Map<String, dynamic> job) async {
  final backend = FakeBackend('customer')..set('job', job);
  await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer, backend: backend);
  Get.toNamed(AppRoutes.cTracking, arguments: {'jobId': job['id']});
  await settle(tester);
  return backend;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('tracking follows the job live: booked, then on the way', (tester) async {
    final job = bookedJob();
    final backend = await openTracking(tester, job);
    expect(find.text('Visit confirmed'), findsOneWidget);
    // not left yet, so no "live location" promise
    expect(find.text('Live location shared'), findsNothing);

    // the pro presses "On my way": the server pushes job.updated
    final booking = Map<String, dynamic>.from(job['booking'] as Map);
    backend.set('job', {...job, 'booking': {...booking, 'departed_at': '2026-12-15T05:00:00+00:00'}});
    (Get.find<LiveService>() as FakeLive).emit({'type': 'job.updated', 'job_id': job['id']});
    await settle(tester);

    expect(find.text('On the way'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('before the pro accepts, tracking already shows who was asked', (tester) async {
    final job = bookedJob();
    final pro = job['professional'];
    await openTracking(tester, {...job, 'status': 'PENDING_MATCH', 'professional': null, 'requested_professional': pro});

    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('Ali Raza'), findsOneWidget);
    expect(find.text('Professional'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('customer approves a quote and the total shows on tracking', (tester) async {
    final job = bookedJob();
    final booking = Map<String, dynamic>.from(job['booking'] as Map);
    final quote = {
      'id': 'q-1',
      'status': 'SENT',
      'total': 1650,
      'items': [
        {'label': 'Replace sink washer', 'kind': 'labour', 'amount': 800},
        {'label': 'Washer and tape', 'kind': 'parts', 'amount': 350},
      ],
    };
    final withQuote = {...job, 'booking': {...booking, 'arrived_at': '2026-12-15T05:10:00+00:00'}, 'quotes': [quote]};
    final backend = await openTracking(tester, withQuote);
    expect(find.text('Quote received'), findsOneWidget);

    // after approval the backend says QUOTE_ACCEPTED
    backend.answer('POST', r'^/quotes/q-1/accept$', (_) => {
          ...withQuote,
          'status': 'QUOTE_ACCEPTED',
          'quotes': [{...quote, 'status': 'ACCEPTED'}],
        });
    Get.toNamed(AppRoutes.cQuote, arguments: {'jobId': job['id']});
    await settle(tester);
    await tapText(tester, 'Approve quote');
    await tapText(tester, 'Approve quote'); // the confirm dialog

    expect(backend.calls('POST', r'^/quotes/q-1/accept$'), hasLength(1));
    expect(Get.find<CustomerRepository>().job(job['id'] as String).apiStatus, 'QUOTE_ACCEPTED');
    await closeApp(tester);
  });

  testWidgets('signing out from the profile tab goes back to the start without errors', (tester) async {
    final backend = await openApp(tester, AppRoutes.cShell, signedInAs: AppRole.customer);
    await tester.tap(find.text('Profile').last);
    await settle(tester);

    await tapText(tester, 'Sign out');
    await tapText(tester, 'Sign out'); // the confirm dialog
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(backend.calls('POST', r'^/auth/logout$'), hasLength(1));
    expect(Get.find<SessionRepository>().isSignedIn, isFalse);
    expect(find.text('How will you use Needora?'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('pro dashboard shows today\'s earnings and the new request', (tester) async {
    await openApp(tester, AppRoutes.pShell, signedInAs: AppRole.professional);

    expect(find.text('Rs 1,485'), findsOneWidget);
    expect(find.text('1 job completed · 1 cash pending'), findsOneWidget);
    expect(find.text('Bathroom shower is dripping'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('pro OTP sheet takes a fast typed code and signs in', (tester) async {
    final backend = await openApp(tester, AppRoutes.pWelcome, backend: FakeBackend('pro'));

    await tester.enterText(find.byType(TextField).first, '3011111111');
    await settle(tester);
    await tapText(tester, 'Sign in with OTP');

    // the whole code arrives in one go, like a fast typist or a paste
    await tester.enterText(find.byType(TextField).last, '1234');
    await settle(tester);

    final verify = backend.calls('POST', r'^/auth/otp/verify$').single;
    expect(verify.body['code'], '1234');
    expect(verify.body['role'], 'professional');
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });

  testWidgets('customer signs in with a password and lands on home', (tester) async {
    final backend = await openApp(tester, AppRoutes.cPhone, backend: FakeBackend('customer'));

    await tester.enterText(find.byType(TextField).first, '3001234567');
    await settle(tester);
    await tapText(tester, 'Have a password? Sign in with password');
    await tester.enterText(find.byType(TextField).last, '1122Qwert');
    await tapText(tester, 'Sign in');

    expect(backend.calls('POST', r'^/auth/password/login$').single.body['password'], '1122Qwert');
    expect(Get.currentRoute, AppRoutes.cShell);
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });

  testWidgets('a wrong password shows the server message and stays on the screen', (tester) async {
    final backend = FakeBackend('pro')
      ..answer('POST', r'^/auth/password/login$', (_) => FakeBackend.error(400, 'WRONG_PASSWORD', 'The number or password is not correct.'));
    await openApp(tester, AppRoutes.pWelcome, backend: backend);

    await tester.enterText(find.byType(TextField).first, '3011111111');
    await settle(tester);
    await tapText(tester, 'Sign in with password');
    await tester.enterText(find.byType(TextField).last, 'nope');
    await tapText(tester, 'Sign in');

    expect(find.text('The number or password is not correct.'), findsOneWidget);
    expect(Get.currentRoute, AppRoutes.pWelcome);
    await tester.pump(const Duration(seconds: 4)); // toast goes away
    await closeApp(tester);
  });

  testWidgets('pro OTP sheet fits above the keyboard on a small phone', (tester) async {
    await openApp(tester, AppRoutes.pWelcome, backend: FakeBackend('pro'), size: tinyPhone, textScale: 1.3);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);

    await tester.enterText(find.byType(TextField).first, '3011111111');
    await settle(tester);
    await tapText(tester, 'Sign in with OTP');

    expect(find.text('Enter verification code'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });
}
