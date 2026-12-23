import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:needora_mobile/app/custom_widgets/widgets.dart';

import '../helpers.dart' show loadFonts;
import 'phone.dart';

/// A whole job on two phones against a real backend with the demo data:
/// flutter test --dart-define=API_BASE_URL=http://127.0.0.1:8010 test/e2e
void main() {
  if (needsBackend()) return;
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('new customer books a pro, the pro works, the customer pays and rates', (tester) async {
    HttpOverrides.global = null;
    final c = Phone('customer', tester);
    final p = Phone('pro', tester);

    // sign up
    await c.pickUp();
    await c.tap('I need a service');
    await c.tap('Continue', then: 2);
    await c.shot('onboarding');
    await c.tap('Skip', then: 2);
    await c.type(0, '3335550${DateTime.now().millisecondsSinceEpoch % 900 + 100}');
    await c.tap('Send OTP', then: 2);
    await c.shot('otp');
    await c.type(0, '1234');
    await c.wait(2);
    if (Get.currentRoute == '/c/otp') await c.tap('Verify and continue', then: 2);
    await c.shot('after-otp');
    await c.type(0, 'Maria Test');
    await c.tap('Continue', then: 2);
    await c.shot('location');
    await c.tap('Enter address manually');
    await c.shot('address');
    await c.type(0, 'House 9, Street 3');
    await c.type(1, 'Model Town, Sahiwal');
    await c.tap('Confirm location', then: 2);
    await c.shot('consent');
    await c.tap('Agree and continue', then: 3);
    await c.shot('home');

    // describe the problem
    await c.tap('Start a report', then: 2);
    await c.type(0, 'Kitchen ke sink ke neeche se pani leak ho raha hai');
    await c.shot('composer');
    await c.tap('Continue', then: 1);
    await c.see('Is this the right service?', within: 15);
    await c.wait();
    await c.shot('ai-suggestion');
    await c.tap('Continue', then: 2);
    await c.shot('questions');
    await c.tap('Continue');
    await c.see('Pick one answer for each question');
    await c.tap('Kitchen');
    await c.tap('Only drops');
    await c.tap('Today');
    await c.tap('Continue', then: 2);
    await c.shot('assessment');
    await c.tap('Looks right, continue', then: 2);
    if (Get.currentRoute == '/c/safety-alert') {
      await c.shot('safety');
      await c.tap('I have taken precautions', then: 2);
    }
    await c.shot('brief');
    await c.tap('Find professionals', then: 3);
    await c.shot('matches');
    await c.tap(find.textContaining('Bilal'), then: 2);
    await c.shot('pro-profile');
    await c.tap('Request this professional', then: 3);
    await c.shot('request-sent');
    await c.tap('Track request', then: 2);
    await c.shot('tracking-waiting');

    // pro
    await p.pickUp();
    await p.tap('I am a professional');
    await p.tap('Continue', then: 2);
    await p.shot('welcome');
    await p.type(0, '3011111111');
    await p.tap('Sign in with OTP', then: 2);
    await p.shot('otp');
    await p.type(1, '1234');
    await p.wait(3);
    await p.shot('dashboard');
    await p.tap(find.text('Requests'), then: 2);
    await p.shot('requests');
    await p.tap(find.textContaining('Kitchen ke sink'), then: 2, last: false);
    await p.shot('request');
    await p.tap('Accept job', then: 3);
    await p.shot('accepted');
    await p.tap('Navigate', then: 2);
    await p.shot('on-the-way');
    await c.pickUp();
    await c.wait(2);
    await c.shot('home-with-active-job');
    await c.tap(find.text('Jobs'), then: 2);
    await c.shot('my-jobs');
    await c.tap(find.textContaining('Kitchen ke sink'), then: 2);
    await c.shot('tracking-on-the-way');
    final code = RegExp(r'\b\d{4}\b').allMatches(c.screen).map((m) => m[0]).toList();
    // ignore: avoid_print
    print('codes on tracking: $code');

    await p.pickUp();
    await p.wait(2);
    await p.shot('dashboard-active');
    await p.tap('Active job', then: 2);
    await p.shot('active-job');
    await p.tap('I have arrived', then: 2);
    await p.shot('arrival');
    await p.type(0, 'Joint seal is worn out');
    await p.tap('Build quote', then: 2);
    await p.shot('quote-builder');
    await p.type(0, 'Replace joint seal');
    await p.type(1, '1200');
    await p.tap('+ Add line');
    await p.shot('quote-line');
    await p.tap('Send quote to customer', then: 3);
    await p.shot('quote-sent');

    await c.pickUp();
    await c.wait(2);
    await c.shot('home-quote');
    await c.tap(find.text('Jobs'), then: 2);
    await c.tap(find.textContaining('Kitchen ke sink'), then: 2);
    await c.shot('tracking-quote');
    await c.tap('Approve quote');
    await c.shot('approve-dialog');
    await c.tap('Approve quote', then: 3);
    await c.shot('approved');

    await p.pickUp();
    await p.wait(2);
    await p.tap('Active job', then: 2);
    await p.shot('after-approval');
    await p.tap('Open latest', then: 3);
    await p.shot('work');
    await p.tap(find.byType(AddPhotoTile));
    await p.tap('Continue', then: 2);
    await p.shot('work-photo');
    await p.type(0, 'Seal replaced, no leak');
    await p.tap('Mark work complete', then: 3);
    await p.shot('complete');
    await p.tap('Submit completion', then: 3);
    await p.shot('completion-sent');

    await c.pickUp();
    await c.wait(2);
    await c.tap(find.text('Jobs'), then: 2);
    await c.tap(find.textContaining('Kitchen ke sink'), then: 2);
    await c.shot('tracking-done');
    await c.tap('Confirm completion', then: 3);
    await c.shot('how-to-pay');
    await c.tap('Card or mobile wallet');
    await c.tap('Continue', then: 2);
    await c.shot('gateway');
    await c.tap('Mobile wallet');
    await c.tap('Pay Rs 1,700', then: 2);
    await c.shot('gateway-page');
    await c.tap('Continue to secure gateway', then: 3);
    await c.shot('gateway-waiting');
    await tester.runAsync(() => http.post(Uri.parse(Phone.opened.last), body: {'outcome': 'paid'}));
    await c.wait(3);
    await c.shot('receipt');
    await c.tap('Rate your experience', then: 2);
    await c.shot('rating');
    await c.tap(find.byIcon(Icons.star_outline_rounded).at(4));
    await c.type(0, 'Good work');
    await c.tap('Submit review', then: 3);
    await c.shot('rated');

    await p.pickUp();
    await p.wait(2);
    await p.shot('dashboard-after');
    await p.tap(find.text('Earnings'), then: 2);
    await p.shot('earnings');
    await p.putAway();
  }, timeout: const Timeout(Duration(minutes: 10)));
}
