import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/requests/requests_controller.dart';
import 'widgets/request_card.dart';

/// P-10 Job Requests tab.
class JobRequestsView extends GetView<JobRequestsController> {
  const JobRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => NPage(
        title: 'Job Requests',
        subtitle: '${controller.total} new near you',
        showBack: false,
        trailing: HeaderPill('Filter', onTap: controller.openSort),
        body: [
          ChipGroup(
            options: controller.filters,
            selected: {controller.filter.value},
            onTap: controller.setFilter,
          ),
          const SizedBox(height: 16),
          ..._list(),
        ],
      ),
    );
  }

  List<Widget> _list() {
    final list = controller.visible;
    if (list.isEmpty) {
      return [
        const EmptyState(
          icon: Icons.notifications_none_rounded,
          title: 'No requests here',
          message: 'Stay online. New jobs near you will show up here.',
        ),
        Center(child: LinkText('Refresh requests', onTap: controller.refreshList)),
      ];
    }
    return [for (final r in list) RequestCard(request: r, onTap: () => controller.open(r))];
  }
}
