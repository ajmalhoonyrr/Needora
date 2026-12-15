import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/account/inbox_controller.dart';
import 'widgets/pro_tiles.dart';

/// P-36 Professional Notification Inbox.
class InboxView extends GetView<InboxController> {
  const InboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Notifications',
      subtitle: 'Stay on top of your work',
      bottom: SecondaryButton(label: 'Mark all as read', onTap: controller.markAllRead),
      body: [
        Obx(
          () => ChipGroup(
            options: InboxController.filters,
            selected: {controller.filter.value},
            onTap: (i) => controller.filter.value = i,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final list = controller.visible;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing here',
              message: 'No notifications in this filter yet.',
            );
          }
          return Column(children: [for (final n in list) _row(n)]);
        }),
      ],
    );
  }

  Widget _row(AppNotice n) {
    return RowTile(
      title: n.title,
      subtitle: n.body,
      icon: n.icon,
      tone: n.tone,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TrailText(n.time, color: n.tone.color),
          if (n.unread) ...[
            const SizedBox(height: 6),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
      onTap: () => controller.open(n),
    );
  }
}
