import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/notifications/notifications_controller.dart';

/// C-29 Notifications (Alerts tab inside the customer shell).
class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final notices = controller.notices;
      return NTabPage(
        title: 'Notifications',
        subtitle: 'Updates on your requests and jobs',
        children: [
          if (notices.isEmpty)
            const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are all caught up',
              message: 'Updates about your requests and jobs will show here.',
            ),
          for (final n in notices) _card(n),
        ],
      );
    });
  }

  Widget _card(AppNotice n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        onTap: () => controller.open(n),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon: n.icon, tone: n.tone, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.title, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(n.body, style: AppTextStyles.small),
                  const SizedBox(height: 4),
                  Text(n.time, style: AppTextStyles.caption),
                ],
              ),
            ),
            if (n.unread)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 18),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
