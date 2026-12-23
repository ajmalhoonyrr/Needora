import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/custom_widgets/widgets.dart';
import 'package:needora_mobile/app/repository/pro_repository.dart';

import '../helpers.dart' show loadFonts;
import 'phone.dart';

/// The less happy paths of the professional app, on a real backend.
void main() {
  if (needsBackend()) return;
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final server = Server();
  const limit = Timeout(Duration(minutes: 4));

  Future<Phone> bilal(WidgetTester tester) async {
    HttpOverrides.global = null;
    final phone = server.phone('bilal', tester, pro: true);
    await phone.pickUp();
    return phone;
  }

  Future<void> openJob(Phone p, String id) async {
    await Get.find<ProRepository>().loadJob(id);
    await p.wait();
  }

  testWidgets('login', (tester) async {
    HttpOverrides.global = null;
    await server.login('sara', '+923121111111', 'customer');
    await server.login('bilal', '+923011111111', 'professional');
    await server.login('admin', '+923000000001', 'staff');
  });

  testWidgets('decline a request', (tester) async {
    await server.job('Blocked kitchen drain', 'sent');
    final p = await bilal(tester);
    await p.tap(find.text('Requests'), then: 2);
    await p.tap(find.textContaining('Blocked kitchen drain'), then: 2);
    await p.tap('Decline', then: 2);
    await p.shot('decline');
    await p.tap('Other');
    await p.tap('Submit decline');
    await p.shot('decline-needs-note');
    await p.tap('Too far away');
    await p.tap('Submit decline', then: 3);
    await p.shot('declined');
    expect(find.textContaining('Blocked kitchen drain'), findsNothing);
    await p.putAway();
  }, timeout: limit);

  testWidgets('nobody opens the door, then change order and cash', (tester) async {
    final id = await server.job('Bathroom tap leaking', 'accepted');
    final p = await bilal(tester);
    await openJob(p, id);
    Get.toNamed(AppRoutes.pActiveJob);
    await p.wait(2);
    await p.tap('More');
    await p.tap('Customer not available');
    await p.tap('Open', then: 2);
    await p.type(0, 'Gate locked');
    await p.tap('Record attempt', then: 2);
    await p.see('Gate locked');
    await p.shot('no-answer');
    expect('${await server.call('GET', '/notifications', 'sara')}', contains('at the door'));
    Get.back();
    await p.wait();
    await p.tap('Navigate', then: 2);
    await p.tap('I have arrived', then: 2);
    await p.tap('Build quote', then: 2);
    await p.tap('Send quote to customer', then: 2);
    await p.shot('empty-quote');
    await p.type(0, 'New tap');
    await p.type(1, '900');
    await p.tap('+ Add line');
    await p.tap('Send quote to customer', then: 3);
    var job = await server.call('GET', '/jobs/$id', 'sara');
    var quote = (job['quotes'] as List).lastWhere((q) => q['status'] == 'SENT');
    await server.call('POST', '/quotes/${quote['id']}/accept', 'sara');
    await p.wait(3);
    await p.tap('Open latest', then: 3);
    await p.shot('work');
    await p.tap('Request change order', then: 2);
    await p.type(0, 'Replace old pipe');
    await p.type(1, '600');
    await p.tap('Send for approval');
    await p.shot('change-needs-photo');
    await p.tap(find.byType(AddPhotoTile));
    await p.tap('Continue', then: 2);
    await p.tap('Send for approval', then: 3);
    await p.shot('change-sent');
    job = await server.call('GET', '/jobs/$id', 'sara');
    quote = (job['quotes'] as List).lastWhere((q) => q['status'] == 'SENT');
    expect(quote['total'], 2000);
    await server.call('POST', '/quotes/${quote['id']}/accept', 'sara');
    await openJob(p, id);
    await p.shot('change-approved');
    if (Get.currentRoute != AppRoutes.pWorkProgress) Get.toNamed(AppRoutes.pWorkProgress);
    await p.wait(2);
    await p.tap(find.byType(AddPhotoTile));
    await p.tap('Continue', then: 2);
    await p.tap('Mark work complete', then: 2);
    await p.tap('Submit completion', then: 3);
    await server.call('POST', '/jobs/$id/completion/confirm', 'sara');
    await p.wait(3);
    await p.shot('collect-cash');
    await p.tap(find.byType(PrimaryButton), then: 3);
    await p.shot('cash-confirmed');
    expect((await server.call('GET', '/jobs/$id', 'sara'))['status'], 'CLOSED');
    await p.putAway();
  }, timeout: limit);

  testWidgets('unsafe site stops the work', (tester) async {
    final id = await server.job('Water near switch board', 'started');
    final p = await bilal(tester);
    await openJob(p, id);
    Get.toNamed(AppRoutes.pSafety);
    await p.wait(2);
    await p.type(0, 'Switch board is wet');
    await p.shot('safety');
    await p.tap('Stop work');
    await p.tap('Confirm', then: 3);
    await p.shot('stopped');
    expect('${await server.call('GET', '/support/tickets', 'bilal')}', contains('Work stopped for safety'));
    await p.putAway();
  }, timeout: limit);

  testWidgets('all other pro screens open with real data', (tester) async {
    final p = await bilal(tester);
    for (final tab in ['Requests', 'Jobs', 'Earnings', 'Profile']) {
      await p.tap(find.text(tab), then: 2);
      await p.shot('tab-$tab');
    }
    for (final route in [
      AppRoutes.pTrust, AppRoutes.pReviews, AppRoutes.pAvailability, AppRoutes.pCoverage, AppRoutes.pPayoutMethod,
      AppRoutes.pPayoutRequest, AppRoutes.pMessages, AppRoutes.pInbox, AppRoutes.pNotificationPrefs, AppRoutes.pSecurity, AppRoutes.pHelp,
      AppRoutes.pReverify,
    ]) {
      Get.toNamed(route);
      await p.wait(2.5);
      await p.shot(route.split('/').last);
      Get.back();
      await p.wait();
    }
    await p.putAway();
  }, timeout: limit);
}
