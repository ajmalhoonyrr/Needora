import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/account/help_controller.dart';
import '../../customer/support/widgets/my_tickets.dart';
import 'widgets/pro_tiles.dart';

/// P-39 Professional Help Centre & Support Ticket.
class HelpView extends GetView<HelpController> {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Help Centre',
      subtitle: 'We are here to help',
      bottom: PrimaryButton(
        label: 'Create support ticket',
        icon: Icons.chat_bubble_outline_rounded,
        onTap: controller.newTicket,
      ),
      body: [
        const Text('SEARCH', style: AppTextStyles.label),
        const SizedBox(height: 8),
        SearchBox(hint: 'Search help articles', controller: controller.search),
        const SizedBox(height: 14),
        Obx(() {
          final list = controller.visibleTopics;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No articles found',
              message: 'Try another word or create a support ticket.',
            );
          }
          return Column(children: [for (final i in list) _topic(i)]);
        }),
        const SizedBox(height: 4),
        const MyTickets(),
      ],
    );
  }

  Widget _topic(int i) {
    final topic = HelpController.topics[i];
    final open = controller.isOpen(i);
    return Column(
      children: [
        RowTile(
          title: topic.title,
          subtitle: topic.subtitle,
          icon: topic.icon,
          tone: topic.tone,
          trailing: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: AppColors.slate),
          onTap: () => controller.toggle(i),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              shadow: false,
              child: Column(
                children: [
                  for (final faq in controller.faqsFor(i))
                    ExpansionTile(
                      title: Text(faq.$1, style: AppTextStyles.bodyStrong.copyWith(fontSize: 14)),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(faq.$2, style: AppTextStyles.small)],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
