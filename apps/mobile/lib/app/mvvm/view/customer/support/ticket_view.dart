import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/support/ticket_controller.dart';
import 'widgets/reply_sheet.dart';

/// C-51 Ticket detail.
class TicketView extends GetView<TicketController> {
  const TicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = controller.ticket;
    return NPage(
      title: 'Ticket ${t.number}',
      subtitle: t.subject,
      bottom: PrimaryButton(label: 'Reply to support', icon: Icons.chat_bubble_outline_rounded, onTap: _openReply),
      body: [
        DetailRows(rows: [('Category', t.category), ('Created', t.created), ('Status', t.status)], emphasizeLast: true),
        if (controller.screenshots.isNotEmpty) ...[
          const SizedBox(height: 14),
          PhotoGrid(
            images: controller.screenshots,
            max: controller.screenshots.length,
            height: 90,
            onAdd: () {},
          ),
        ],
        const SizedBox(height: 14),
        Obx(
          () => StepTimeline(steps: [
            TimelineStep('Ticket submitted', t.created, StepStatus.done),
            if (controller.replies > 0)
              TimelineStep('You replied', '${controller.replies} message${controller.replies > 1 ? 's' : ''} sent',
                  StepStatus.done),
            if (controller.supportReplies > 0)
              TimelineStep('Support replied', '${controller.supportReplies} message${controller.supportReplies > 1 ? 's' : ''}',
                  StepStatus.done),
            TimelineStep('Support reviewing', 'Usually within 24 hours',
                controller.resolved ? StepStatus.done : StepStatus.current),
            TimelineStep('Resolved', controller.resolved ? controller.ticket.status : 'You will be notified',
                controller.resolved ? StepStatus.done : StepStatus.pending),
          ]),
        ),
      ],
    );
  }

  Future<void> _openReply() async {
    final text = await Get.bottomSheet<String>(
      const ReplySheet(),
      isScrollControlled: true,
      barrierColor: const Color(0xB3606F84),
    );
    controller.sendReply(text);
  }
}
