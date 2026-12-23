import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';

/// C-54 Legal: terms, privacy, refunds and safety policy.
class LegalController extends GetxController {
  static const tabs = ['Terms', 'Privacy', 'Refunds', 'Safety'];

  static const headings = ['Terms of service', 'Privacy policy', 'Refund policy', 'Safety policy'];

  static const texts = [
    '1. Using Needora. Needora connects customers with independent service professionals.\n'
        '2. Accounts. You must provide accurate details.\n'
        '3. Payments. Amounts are shown before you confirm.\n'
        '4. Safety. Meet professionals only through the app.\n'
        '5. Disputes. Raise an issue within 72 hours of completion.',
    '1. What we collect. Your name, phone number, addresses, job details and photos you share.\n'
        '2. Why. To match you with professionals, process payments and keep jobs safe.\n'
        '3. Sharing. Professionals only see what they need for your job.\n'
        '4. Your choices. Change location, AI photo and marketing consent any time in Privacy and data.\n'
        '5. Your rights. You can download or request deletion of your data.',
    '1. Visit fee. The visit fee covers the inspection and is adjusted in the final quote.\n'
        '2. Cancellations. Cancelling before the professional sets off is free.\n'
        '3. Disputes. If a dispute is decided in your favour, the refund goes back to the original payment method.\n'
        '4. Cash payments. Cash refunds are handled by our support team case by case.',
    '1. Verification. Every professional is checked before going live.\n'
        '2. Arrival code. Share your 4-digit code only after checking the professional at your door.\n'
        '3. Emergencies. Use Emergency help in tracking to call 1122, 15 or alert Needora.\n'
        '4. Reporting. Report unsafe behaviour from the job screen. We act on every report.',
  ];

  /// Pages of the admin portal behind each tab.
  static const _pages = [
    ['terms'],
    ['privacy'],
    ['cancellation', 'disputes'],
    ['safety'],
  ];

  final tab = 0.obs;

  /// Text the team published itself, by tab. The built-in text stays until then.
  final published = <int, String>{}.obs;

  String textOf(int i) => published[i] ?? texts[i];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final i = tabs.indexOf(args['tab'] as String? ?? '');
    if (i >= 0) tab.value = i;
    _loadPublished();
  }

  Future<void> _loadPublished() async {
    final repo = Get.find<CustomerRepository>();
    for (final (i, slugs) in _pages.indexed) {
      final found = [for (final s in slugs) await repo.publishedPage(s)].nonNulls;
      if (found.isNotEmpty) published[i] = found.join('\n\n');
    }
  }

  void markRead() {
    Get.back();
    AppToast.show('Thanks for reading the ${headings[tab.value].toLowerCase()}');
  }
}
