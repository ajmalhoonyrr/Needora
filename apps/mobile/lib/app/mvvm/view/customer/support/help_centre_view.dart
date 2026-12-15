import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/support/help_centre_controller.dart';

/// C-49 Help centre.
class HelpCentreView extends GetView<HelpCentreController> {
  const HelpCentreView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Help centre',
      subtitle: 'Find answers fast',
      bottom: PrimaryButton(
        label: 'Contact support',
        icon: Icons.chat_bubble_outline_rounded,
        onTap: controller.contactSupport,
      ),
      body: [
        SearchBox(hint: 'Search help articles...', controller: controller.query, onFilter: controller.chooseTopic),
        const SizedBox(height: 16),
        Obx(() {
          final faqs = controller.results;
          final topic = controller.topic.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (topic > 0) ...[
                StatusPill(HelpCentreController.topics[topic], tone: Tone.blue),
                const SizedBox(height: 12),
              ],
              if (faqs.isEmpty)
                const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No results',
                  message: 'Try other words or contact support and we will help you.',
                ),
              for (final f in faqs) _faq(f),
            ],
          );
        }),
      ],
    );
  }

  Widget _faq(Faq f) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: AppColors.blue,
          collapsedIconColor: AppColors.slate,
          title: Text(f.question, style: AppTextStyles.bodyStrong),
          children: [
            Align(alignment: Alignment.centerLeft, child: Text(f.answer, style: AppTextStyles.small.copyWith(fontSize: 14))),
          ],
        ),
      ),
    );
  }
}
