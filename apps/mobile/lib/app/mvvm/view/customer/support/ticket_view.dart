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
      bottom: Obx(
        () => controller.closed
            ? PrimaryButton(label: 'Create new ticket', icon: Icons.add_rounded, onTap: controller.newTicket)
            : PrimaryButton(label: 'Reply to support', icon: Icons.chat_bubble_outline_rounded, onTap: _openReply),
      ),
      body: [
        Obx(() {
          final t = controller.ticket;
          return DetailRows(
            rows: [('Category', t.category), ('Created', t.created), ('Status', t.status)],
            emphasizeLast: true,
          );
        }),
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
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final m in controller.messages) _message(m)],
          ),
        ),
        const SizedBox(height: 6),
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

  Widget _message(Map m) {
    final staff = m['from_staff'] == true;
    final photos = controller.photosOf(m);
    return Container(
      margin: EdgeInsets.only(bottom: 10, left: staff ? 0 : 36, right: staff ? 36 : 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: staff ? const Color(0xFFF1F4F8) : AppColors.blueTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${staff ? 'Needora support' : 'You'} · ${controller.timeOf(m)}', style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text('${m['body']}', style: AppTextStyles.body),
          // right after sending, the photos above are already the same ones
          if (photos.isNotEmpty && controller.screenshots.isEmpty) ...[
            const SizedBox(height: 8),
            PhotoGrid(images: photos, max: photos.length, height: 80, onAdd: () {}),
          ],
        ],
      ),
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
