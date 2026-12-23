import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/custom_widgets/widgets.dart';

import '../helpers.dart' show loadFonts;
import 'phone.dart';

/// The less happy paths of the customer app, on a real backend.
void main() {
  if (needsBackend()) return;
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final server = Server();
  const limit = Timeout(Duration(minutes: 4));

  Future<Phone> sara(WidgetTester tester) async {
    HttpOverrides.global = null;
    final phone = server.phone('sara', tester, pro: false);
    await phone.pickUp();
    return phone;
  }

  Future<void> open(Phone p, String route, String jobId) async {
    Get.toNamed(route, arguments: {'jobId': jobId});
    await p.wait(3);
  }

  testWidgets('login', (tester) async {
    HttpOverrides.global = null;
    await server.login('sara', '+923121111111', 'customer');
    await server.login('bilal', '+923011111111', 'professional');
  });

  testWidgets('move and cancel a visit', (tester) async {
    final id = await server.job('Slow drain in bath', 'accepted');
    final c = await sara(tester);
    await open(c, AppRoutes.cTracking, id);
    await c.shot('tracking');
    await c.tap('Options');
    await c.tap('Reschedule visit');
    await c.tap('Continue', then: 2);
    await c.shot('reschedule');
    await c.tap('Tomorrow, 2 PM');
    await c.tap('Confirm new time', then: 2);
    await c.shot('rescheduled');
    await c.tap('Call Bilal');
    await c.shot('call');
    Get.back();
    await c.wait();
    await c.tap('Options');
    await c.tap('Cancel request');
    await c.tap('Continue', then: 2);
    await c.shot('cancel');
    await c.tap('Booked by mistake');
    await c.tap('Cancel request');
    await c.tap('Yes, cancel job', then: 3);
    await c.shot('cancelled');
    expect((await server.call('GET', '/jobs/$id', 'sara'))['status'], 'CANCELLED');
    await c.putAway();
  }, timeout: limit);

  testWidgets('chat both ways and SOS without GPS', (tester) async {
    final id = await server.job('Tap handle broken', 'arrived');
    final c = await sara(tester);
    await open(c, AppRoutes.cTracking, id);
    await c.tap('Chat with Bilal', then: 2);
    await c.type(0, 'Gate khula hai, andar aa jayen');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await c.wait(2);
    await c.shot('chat-sent');
    final conversation = await server.call('GET', '/jobs/$id/messages', 'bilal');
    expect('$conversation', contains('Gate khula hai'));
    await server.call('POST', '/jobs/$id/messages', 'bilal', {'body': 'Theek hai, 2 minute'});
    await c.see('Theek hai, 2 minute');
    await c.shot('chat-reply-live');
    Get.back();
    await c.wait();
    await open(c, AppRoutes.cEmergency, id);
    await c.shot('emergency');
    await c.tap('Alert Needora support');
    await c.tap('Send alert', then: 2);
    await c.shot('alerted');
    final tickets = await server.call('GET', '/support/tickets', 'sara');
    expect('$tickets', contains('Emergency help needed'));
    await server.call('POST', '/jobs/$id/cancel', 'sara', {'reason': 'Test over'});
    await c.putAway();
  }, timeout: limit);

  testWidgets('ask for a cheaper quote, then approve the new one and pay cash', (tester) async {
    final id = await server.job('Shower mixer leaking', 'quoted');
    final c = await sara(tester);
    await open(c, AppRoutes.cQuote, id);
    await c.tap('Request changes', then: 2);
    await c.shot('changes');
    await c.tap('Send to professional');
    await c.shot('changes-empty');
    await c.tap('Parts');
    await c.type(0, 'Thora kam kar dein');
    await c.tap('Send to professional', then: 3);
    await c.shot('changes-sent');
    await server.call('POST', '/pro/jobs/$id/quotes', 'bilal', {
      'items': [
        {'label': 'Change washer', 'amount': 800, 'kind': 'labour'}
      ],
      'include_visit_fee': true,
    });
    await open(c, AppRoutes.cQuote, id);
    await c.see('Rs 1,300');
    await c.shot('new-quote');
    await c.tap('Approve quote');
    await c.tap('Approve quote', then: 3);
    await server.call('POST', '/pro/jobs/$id/start', 'bilal');
    await server.call('POST', '/pro/jobs/$id/request-completion', 'bilal', {'note': 'Done', 'media': []});
    await open(c, AppRoutes.cCompletion, id);
    await c.tap('Confirm completion', then: 2);
    await c.tap('Cash on completion');
    await c.tap('Continue', then: 2);
    await c.shot('cash');
    final job = await server.call('GET', '/jobs/$id', 'bilal');
    await server.call('POST', '/payments/${job['payment']['id']}/confirm-cash', 'bilal');
    await c.wait(3);
    await c.see('Job record');
    await c.shot('cash-confirmed-live');
    await c.putAway();
  }, timeout: limit);

  testWidgets('dispute', (tester) async {
    final id = await server.job('Geyser pipe drip', 'done');
    final c = await sara(tester);
    await open(c, AppRoutes.cCompletion, id);
    await c.tap('Report an issue', then: 2);
    await c.shot('dispute');
    await c.tap('Quality below expectation');
    await c.type(0, 'Abhi bhi pani tapak raha hai');
    await c.tap('Submit dispute');
    await c.tap('Submit dispute', then: 3);
    await c.shot('disputed');
    expect((await server.call('GET', '/jobs/$id', 'sara'))['status'], 'DISPUTED');
    await c.putAway();
  }, timeout: limit);

  testWidgets('a saved draft comes back', (tester) async {
    var c = await sara(tester);
    await c.tap('Start a report', then: 2);
    await c.type(0, 'Bijli ka switch garam ho raha hai');
    await c.tap('Continue');
    await c.see('Is this the right service?', within: 15);
    await c.wait();
    await c.shot('switch-suggestion');
    await c.tap('Continue', then: 2);
    for (final group in tester.widgetList<ChipGroup>(find.byType(ChipGroup)).toList()) {
      group.onTap(0);
      await c.wait(0.3);
    }
    await c.tap('Continue', then: 2);
    await c.tap('Looks right, continue', then: 2);
    if (Get.currentRoute == AppRoutes.cSafetyAlert) await c.tap('I have taken precautions', then: 2);
    await c.tap('Save as draft', then: 2);
    await c.shot('draft-saved');
    await c.putAway(); // app closed and opened again
    await c.pickUp();
    await c.tap('Start a report', then: 2);
    await c.shot('draft-question');
    await c.tap('Continue', then: 2);
    await c.see('Electrical');
    await c.shot('draft-back');
    await c.putAway();
  }, timeout: limit);

  testWidgets('support ticket, saved pro, profile screens', (tester) async {
    final c = await sara(tester);
    for (final route in [
      AppRoutes.cAddresses, AppRoutes.cPayments, AppRoutes.cVisitHistory, AppRoutes.cHelp, AppRoutes.cSavedPros,
      AppRoutes.cEditProfile, AppRoutes.cNotificationPrefs, AppRoutes.cPrivacy, AppRoutes.cLeave, AppRoutes.cLegal,
    ]) {
      Get.toNamed(route);
      await c.wait(2.5);
      await c.shot(route.split('/').last);
      Get.back();
      await c.wait();
    }
    Get.toNamed(AppRoutes.cNewTicket);
    await c.wait(2);
    await c.tap('Submit ticket');
    await c.shot('ticket-empty');
    await c.type(0, 'Receipt nahi mil rahi');
    await c.type(1, 'Pichle kaam ki receipt download nahi hoti');
    await c.tap('Submit ticket', then: 3);
    await c.shot('ticket');
    await c.putAway();
  }, timeout: limit);
}
