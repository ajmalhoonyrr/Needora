import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:needora_mobile/app/custom_widgets/widgets.dart';

import '../helpers.dart' show loadFonts;
import 'phone.dart';

/// A new professional applies, the admin approves, he earns online and asks for a payout.
void main() {
  if (needsBackend()) return;
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final server = Server();

  testWidgets('apply, approval, first login as an approved pro', (tester) async {
    HttpOverrides.global = null;
    await server.login('admin', '+923000000001', 'staff');
    final p = Phone('newpro', tester);
    await p.pickUp();
    await p.tap('I am a professional');
    await p.tap('Continue', then: 2);
    await p.type(0, '3335559${DateTime.now().millisecondsSinceEpoch % 900 + 100}');
    await p.tap('Apply as a professional', then: 2);
    await p.shot('otp');
    await p.type(1, '1234');
    await p.wait(3);
    await p.shot('personal');
    await p.type(0, 'Kashif Mehmood');
    await p.type(1, '3520112345671');
    await tester.enterText(find.byType(EditableText).last, 'Sahiwal');
    await p.tap(find.textContaining('DATE OF BIRTH'));
    await p.wait();
    if (find.text('OK').evaluate().isEmpty) await p.tap(find.byType(EditableText).at(2));
    await p.shot('dob');
    await p.tap('OK');
    await p.tap(find.textContaining('selfie'), then: 2);
    await p.shot('selfie');
    await p.tap('Save & continue', then: 3);
    await p.shot('skills');
    await p.tap('Plumbing', last: false);
    await p.tap('Drain unblock');
    await p.type(0, 'Das saal ka tajurba, har qisam ki plumbing');
    await p.tap('Save & continue', then: 3);
    await p.shot('documents');
    for (final doc in ['CNIC front and back', 'Trade certificate']) {
      await p.tap(doc, then: 2);
      for (var i = 0; i < 2 && find.text('Continue').evaluate().isNotEmpty; i++) {
        await p.tap('Continue', then: 2);
      }
      await p.shot('doc-$doc');
    }
    await p.tap(find.byType(AddPhotoTile), then: 3);
    await p.tap('Save & continue', then: 3);
    await p.shot('area');
    await p.tap('Model Town');
    await p.tap('Set base & continue', then: 3);
    await p.shot('pricing');
    await p.tap('Save & continue', then: 3);
    await p.shot('payout');
    await p.type(0, 'Kashif Mehmood');
    await p.type(1, 'PK36SCBL0000001123456702');
    await p.tap('I accept the Professional Agreement');
    await p.tap('Submit application', then: 4);
    await p.shot('status');

    final queue = (await server.call('GET', '/admin/verification', 'admin'))['items'] as List;
    final mine = queue.firstWhere((x) => x['name'] == 'Kashif Mehmood');
    final detail = await server.call('GET', '/admin/professionals/${mine['id']}', 'admin');
    expect(detail['cnic_number'], '35201-1234567-1');
    expect(detail['hourly_rate'], 800);
    // ignore: avoid_print
    print('documents: ${[for (final d in detail['documents']) d['document_type']]} areas: ${(detail['areas'] as List).length} skills: ${detail['skills']}');
    for (final d in detail['documents'] as List) {
      await server.call('POST', '/admin/documents/${d['id']}/review', 'admin', {'status': 'APPROVED', 'note': 'Clear'});
    }
    await server.call('POST', '/admin/professionals/${mine['id']}/start-review', 'admin');
    await server.call('POST', '/admin/professionals/${mine['id']}/decision', 'admin', {'decision': 'APPROVE', 'reason': 'All fine'});
    await p.see('Open dashboard', within: 15);
    await p.shot('approved-live');
    await p.tap('Open dashboard', then: 3);
    await p.shot('dashboard');
    await p.putAway();
  }, timeout: const Timeout(Duration(minutes: 6)));

  testWidgets('online job money can be paid out', (tester) async {
    HttpOverrides.global = null;
    await server.login('sara', '+923121111111', 'customer');
    await server.login('bilal', '+923011111111', 'professional');
    final id = await server.job('Water motor pipe', 'done');
    await server.call('POST', '/jobs/$id/completion/confirm', 'sara');
    final paymentId = (await server.call('GET', '/jobs/$id', 'sara'))['payment']['id'];
    final checkout = await server.call('POST', '/payments/checkout', 'sara', {'payment_id': paymentId, 'channel': 'CARD'});
    // the bank says no first, then the second try goes through
    await http.post(Uri.parse(checkout['checkout']['url'] as String), body: {'outcome': 'failed'});
    expect((await server.call('GET', '/jobs/$id', 'sara'))['payment']['status'], isNot('PAID'));
    final again = await server.call('POST', '/payments/checkout', 'sara', {'payment_id': paymentId, 'channel': 'CARD'});
    await http.post(Uri.parse(again['checkout']['url'] as String), body: {'outcome': 'paid'});
    expect((await server.call('GET', '/jobs/$id', 'sara'))['payment']['status'], 'PAID');

    final p = server.phone('bilal', tester, pro: true);
    await p.pickUp();
    Get.toNamed(AppRoutes.pPayoutRequest);
    await p.wait(2);
    await p.shot('balance');
    await p.tap('Request payout', then: 2);
    await p.shot('needs-account');
    await p.type(0, 'Bilal Ahmed');
    await p.type(1, 'PK36SCBL0000001123456702');
    await p.wait(55); // a new code can be asked 30 seconds after the login one
    await p.tap('Save method', then: 2);
    await p.shot('account-code');
    await p.type(2, '1234');
    await p.wait();
    await p.tap('Verify', then: 3);
    await p.shot('account-saved');
    if (Get.currentRoute != AppRoutes.pPayoutRequest) Get.back();
    await p.wait(2);
    await p.tap('Request payout', then: 2);
    await p.tap('Request payout', then: 3);
    await p.shot('payout-pending');
    final payout = ((await server.call('GET', '/admin/payouts', 'admin'))['items'] as List).first;
    // ignore: avoid_print
    print('payout for admin: $payout');
    await server.call('POST', '/admin/payouts/${payout['id']}/decision', 'admin', {'status': 'PAID', 'note': 'Bank transfer done'});
    await p.see(find.text('Paid'), within: 10);
    await p.shot('payout-paid-live');
    await p.putAway();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
