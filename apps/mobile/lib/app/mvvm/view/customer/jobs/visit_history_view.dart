import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/jobs/visit_history_controller.dart';
import 'widgets/job_card.dart';

/// C-42 Visit history.
class VisitHistoryView extends GetView<VisitHistoryController> {
  const VisitHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final visits = controller.visits;
      return NPage(
        title: 'Visit history',
        subtitle: 'All your completed and past visits',
        body: [
          ChipGroup(
            options: VisitHistoryController.filters,
            selected: {controller.filter.value},
            onTap: (i) => controller.filter.value = i,
          ),
          const SizedBox(height: 16),
          if (visits.isEmpty)
            const EmptyState(
              icon: Icons.history_rounded,
              title: 'Nothing here yet',
              message: 'Past visits will show here once a job is closed.',
            ),
          for (final job in visits) _card(job),
        ],
      );
    });
  }

  Widget _card(CustomerJob job) {
    final category = controller.category(job);
    final done = job.status == JobStatus.completed;
    return JobCard(
      icon: category.icon,
      tone: category.tone,
      title: job.title,
      line: controller.line(job),
      trailing: StatusPill(done ? 'Completed' : 'Cancelled', tone: done ? Tone.green : Tone.red),
      onTap: () => controller.open(job),
    );
  }
}
