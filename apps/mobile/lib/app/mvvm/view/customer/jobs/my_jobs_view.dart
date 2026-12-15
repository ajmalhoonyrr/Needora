import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/jobs/my_jobs_controller.dart';
import 'widgets/job_card.dart';

/// C-26 My jobs (tab inside the customer shell).
class MyJobsView extends GetView<MyJobsController> {
  const MyJobsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final jobs = controller.visibleJobs;
      final filter = controller.filter.value;
      return NTabPage(
        title: 'My jobs',
        subtitle: 'Track requests, quotes and completed work',
        header: ChipGroup(
          options: MyJobsController.filters,
          selected: {filter},
          onTap: (i) => controller.filter.value = i,
        ),
        children: [
          if (jobs.isEmpty) _empty(filter),
          for (final job in jobs) _card(job),
          if (filter == 1)
            Center(child: LinkText('View visit history', onTap: controller.openHistory)),
        ],
      );
    });
  }

  Widget _card(CustomerJob job) {
    final category = controller.category(job);
    return JobCard(
      icon: category.icon,
      tone: category.tone,
      title: job.title,
      line: controller.statusLine(job),
      caption: job.code,
      trailing: controller.needsAction(job) ? const ActionDot() : null,
      onTap: () => controller.open(job),
    );
  }

  Widget _empty(int filter) {
    switch (filter) {
      case 1:
        return const EmptyState(
          icon: Icons.task_alt_rounded,
          title: 'No completed jobs yet',
          message: 'Finished jobs and their receipts will show here.',
        );
      case 2:
        return const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'No cancelled jobs',
          message: 'Requests you cancel will show here.',
        );
      default:
        return const EmptyState(
          icon: Icons.work_outline_rounded,
          title: 'No active jobs',
          message: 'Describe a problem on the Home tab to get matched with a professional.',
        );
    }
  }
}
