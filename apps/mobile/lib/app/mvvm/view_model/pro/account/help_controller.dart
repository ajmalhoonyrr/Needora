import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';

class HelpTopic {
  const HelpTopic(this.title, this.subtitle, this.icon, this.tone, this.faqs);

  final String title;
  final String subtitle;
  final IconData icon;
  final Tone tone;
  final List<(String, String)> faqs;
}

/// P-39 Professional Help Centre & Support Ticket.
class HelpController extends GetxController {
  static const topics = [
    HelpTopic('Payments and payouts', 'Fees, timing, statements', Icons.account_balance_wallet_outlined, Tone.green, [
      ('When do I get paid?', 'Payouts go out every Friday. Money reaches your bank or wallet in 1 to 2 working days.'),
      ('How much is the Needora fee?', 'A 10% service fee is taken from the approved quote. You can see it on every transaction.'),
      ('Can I change my payout method?', 'Yes. Open Payout method in settings. Changes need an OTP sent to your phone.'),
    ]),
    HelpTopic('Jobs and quotes', 'Accepting, quoting, completing', Icons.build_outlined, Tone.blue, [
      ('How long do I have to accept a request?', 'Each request shows a timer. If it runs out the request goes to the next professional.'),
      ('Can I change a quote after sending it?', 'Yes, send a revised quote. The customer has to approve the new version before you start.'),
      ('What if the customer is not home?', 'Use Customer not available on the active job. Record your attempt so the visit fee is protected.'),
    ]),
    HelpTopic('Safety and disputes', 'Reports and evidence', Icons.shield_outlined, Tone.red, [
      ('What should I do if I feel unsafe?', 'Stop work, leave the site and send a safety report from the active job. Call 15 in an emergency.'),
      ('How do I answer a dispute?', 'Open the dispute from your notifications, write your side and upload before and after photos within 48 hours.'),
    ]),
  ];

  final search = TextEditingController();
  final query = ''.obs;
  final openTopic = RxnInt();

  @override
  void onInit() {
    super.onInit();
    // tickets work the same for both roles, so they live in one place
    Get.find<CustomerRepository>().loadTickets().catchError((_) {});
    search.addListener(() => query.value = search.text.trim().toLowerCase());
  }

  bool _matches(String text) => text.toLowerCase().contains(query.value);

  /// Topics whose name or any answer matches the search.
  List<int> get visibleTopics {
    if (query.value.isEmpty) return [for (var i = 0; i < topics.length; i++) i];
    return [
      for (var i = 0; i < topics.length; i++)
        if (_matches(topics[i].title) || _matches(topics[i].subtitle) || faqsFor(i).isNotEmpty) i,
    ];
  }

  /// FAQs to show under a topic. While searching only matching ones are shown.
  List<(String, String)> faqsFor(int i) {
    final all = topics[i].faqs;
    if (query.value.isEmpty || _matches(topics[i].title)) return all;
    return all.where((f) => _matches(f.$1) || _matches(f.$2)).toList();
  }

  bool isOpen(int i) => openTopic.value == i || query.value.isNotEmpty;

  void toggle(int i) => openTopic.value = openTopic.value == i ? null : i;

  void newTicket() => Get.toNamed(AppRoutes.cNewTicket);

  @override
  void onClose() {
    search.dispose();
    super.onClose();
  }
}
