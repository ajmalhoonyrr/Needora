import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/account/messages_controller.dart';
import 'widgets/pro_tiles.dart';

/// P-23 Chat, Notifications, Settings & Support.
class MessagesView extends GetView<MessagesController> {
  const MessagesView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Messages',
      subtitle: 'Chat with customers and Needora',
      bottom: SecondaryButton(label: 'Open settings', onTap: controller.openSettings),
      body: [
        Obx(
          () => ChipGroup(
            options: MessagesController.tabs,
            selected: {controller.tab.value},
            onTap: (i) => controller.tab.value = i,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          switch (controller.tab.value) {
            case 1:
              return _alerts();
            case 2:
              return _support();
            default:
              return _chats();
          }
        }),
      ],
    );
  }

  Widget _chats() {
    if (controller.threads.isEmpty) {
      return const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No chats yet',
        message: 'Chats with your customers will show up here.',
      );
    }
    return Column(
      children: [
        for (final t in controller.threads)
          RowTile(
            title: t.name,
            subtitle: t.last,
            icon: t.support ? Icons.verified_user_outlined : Icons.chat_bubble_outline_rounded,
            tone: t.support ? Tone.green : Tone.blue,
            trailing: TrailText(t.time, color: _timeColor(t)),
            onTap: () => controller.openThread(t),
          ),
      ],
    );
  }

  Color _timeColor(ChatThread t) {
    if (t.support) return AppColors.green;
    return t.time.contains('min') || t.time == 'Now' ? AppColors.blue : AppColors.teal;
  }

  Widget _alerts() {
    if (controller.notices.isEmpty) {
      return const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No alerts',
        message: 'Job, payout and account alerts will show up here.',
      );
    }
    return Column(
      children: [
        for (final n in controller.notices)
          RowTile(
            title: n.title,
            subtitle: n.body,
            icon: n.icon,
            tone: n.tone,
            trailing: TrailText(n.time, color: n.tone.color),
            onTap: controller.openInbox,
          ),
      ],
    );
  }

  Widget _support() {
    return Column(
      children: [
        RowTile(
          title: 'Help centre',
          subtitle: 'Payments, jobs, safety and disputes',
          icon: Icons.help_outline_rounded,
          onTap: controller.openHelp,
        ),
        RowTile(
          title: 'Create support ticket',
          subtitle: 'Our team replies within 24 hours',
          icon: Icons.chat_bubble_outline_rounded,
          tone: Tone.teal,
          onTap: controller.newTicket,
        ),
      ],
    );
  }
}
