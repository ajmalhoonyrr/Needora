import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';

class Faq {
  const Faq(this.topic, this.question, this.answer);

  final String topic;
  final String question;
  final String answer;
}

/// C-49 Help centre and FAQ search.
class HelpCentreController extends GetxController {
  static const topics = ['All topics', 'Booking', 'Payments', 'Safety', 'Problems'];

  static const _faqs = [
    Faq('Booking', 'How do I book a professional?',
        'Describe the problem on the Home tab or pick a service. Needora suggests nearby verified professionals and you choose one to send the request.'),
    Faq('Booking', 'Can I change the visit time?',
        'Yes. Open the job from My jobs, tap Options and choose Reschedule visit. The professional is asked to confirm the new time.'),
    Faq('Booking', 'What is the visit fee?',
        'It is a small fee for the inspection visit. It is shown before you send the request and is adjusted in the final quote.'),
    Faq('Payments', 'Which payment methods can I use?',
        'You can pay by debit or credit card, JazzCash, Easypaisa or cash after the work is complete.'),
    Faq('Payments', 'When do I pay?',
        'Only after you confirm the work is complete. You can raise a dispute within 48 hours of completion.'),
    Faq('Payments', 'How do refunds work?',
        'If a dispute is decided in your favour, the refund goes back to the method you paid with. Our team keeps you updated in the ticket.'),
    Faq('Safety', 'Are professionals verified?',
        'Every professional submits CNIC, trade documents and a live selfie, and is reviewed by the Needora team before going live.'),
    Faq('Safety', 'What is the arrival code?',
        'A 4-digit code you share with the professional only after checking their photo at your door. It confirms the right person arrived.'),
    Faq('Problems', 'The professional did not arrive. What should I do?',
        'Open the job and use Report an issue, or cancel the request. Our team reviews no-shows within 24 hours.'),
    Faq('Problems', 'I am not happy with the work.',
        'Do not confirm completion. Tap Report an issue on the Review the work screen and add photos so we can help faster.'),
  ];

  final query = TextEditingController();
  final topic = 0.obs;
  final _text = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final start = topics.indexOf(args['topic'] as String? ?? '');
    if (start > 0) topic.value = start;
    query.addListener(() => _text.value = query.text);
  }

  List<Faq> get results {
    final q = _text.value.trim().toLowerCase();
    final t = topic.value;
    return _faqs.where((f) {
      final topicOk = t == 0 || f.topic == topics[t];
      final textOk = q.isEmpty || f.question.toLowerCase().contains(q) || f.answer.toLowerCase().contains(q);
      return topicOk && textOk;
    }).toList();
  }

  Future<void> chooseTopic() async {
    final picked = await AppSheets.choose(title: 'Filter by topic', options: topics, initial: topic.value, actionText: 'Apply');
    if (picked != null) topic.value = picked;
  }

  void contactSupport() => Get.toNamed(AppRoutes.cNewTicket);

  @override
  void onClose() {
    query.dispose();
    super.onClose();
  }
}
