import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/custom_widgets/widgets.dart';

// A small phone with big text and the keyboard open used to overflow the
// standard page (header + bottom button + keyboard taller than the screen).
void main() {
  Future<void> pumpPage(WidgetTester tester, {required double keyboard}) async {
    tester.view.physicalSize = const Size(360, 640) * 2;
    tester.view.devicePixelRatio = 2;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 2);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      GetMaterialApp(
        home: NPage(
          title: 'Enter your phone number',
          subtitle: 'We will text you a code to verify it',
          bottom: PrimaryButton(label: 'Send OTP', onTap: () {}),
          body: const [
            InfoBanner(text: 'A 4-digit code will be sent by SMS to verify your number.'),
            SizedBox(height: 14),
            TextField(),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('page fits a small phone with the keyboard open', (tester) async {
    await pumpPage(tester, keyboard: 300);
    expect(tester.takeException(), isNull);
    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('page fits a small phone without the keyboard', (tester) async {
    await pumpPage(tester, keyboard: 0);
    expect(tester.takeException(), isNull);
  });
}
