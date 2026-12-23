import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/custom_widgets/widgets.dart';

import '../helpers.dart' show loadFonts;
import 'phone.dart';

/// A ticket from the app is answered by the team and the answer is readable in the app.
void main() {
  if (needsBackend()) return;
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final server = Server();
  const limit = Timeout(Duration(minutes: 4));

  testWidgets('customer reads the answer live, from the alert and in the list', (tester) async {
    HttpOverrides.global = null;
    await server.login('sara', '+923121111111', 'customer');
    await server.login('bilal', '+923011111111', 'professional');
    await server.login('admin', '+923000000001', 'staff');
    final c = server.phone('sara', tester, pro: false);
    await c.pickUp();
    await c.wait(4);
    Get.toNamed(AppRoutes.cNewTicket);
    await c.wait(2);
    await c.type(0, 'Receipt nahi mil rahi');
    await c.type(1, 'Pichle kaam ki receipt download nahi hoti');
    await c.tap('Submit ticket', then: 3);
    await c.see('Pichle kaam ki receipt download nahi hoti');

    final ticket = ((await server.call('GET', '/admin/tickets', 'admin'))['items'] as List).first;
    await server.call('POST', '/admin/tickets/${ticket['id']}/reply', 'admin', {'body': 'App band kar ke dobara kholein'});
    await c.see('App band kar ke dobara kholein', within: 10);
    await c.shot('answered-live');

    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 3});
    await c.wait(3);
    await c.tap('Reply on ${ticket['code']}', then: 3);
    await c.see('App band kar ke dobara kholein');
    await c.shot('from-alert');
    Get.offAllNamed(AppRoutes.cHelp);
    await c.wait(3);
    await c.see('MY TICKETS');
    await c.see('Answered');
    await c.shot('help-list');

    await server.call('POST', '/admin/tickets/${ticket['id']}/reply', 'admin', {'body': 'Masla hal ho gaya', 'status': 'CLOSED'});
    Get.toNamed(AppRoutes.cTicket, arguments: {'ticketId': ticket['id']});
    await c.wait(3);
    await c.see('Create new ticket');
    await c.shot('closed');
    await c.putAway();
  }, timeout: limit);

  testWidgets('professional reads the answer too', (tester) async {
    HttpOverrides.global = null;
    final t = await server.call('POST', '/support/tickets', 'bilal', {'topic': 'Safety', 'subject': 'Bare wires', 'body': 'Board khula hai'});
    await server.call('POST', '/admin/tickets/${t['id']}/reply', 'admin', {'body': 'Kaam rok dein'});
    final p = server.phone('bilal', tester, pro: true);
    await p.pickUp();
    await p.wait(4);
    Get.toNamed(AppRoutes.pHelp);
    await p.wait(3);
    await p.shot('pro-help');
    await p.tap('Bare wires', then: 3);
    await p.see('Kaam rok dein');
    await p.shot('pro-ticket');
    await p.putAway();
  }, timeout: limit);
}
