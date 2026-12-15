import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/jobs/pro_jobs_controller.dart';

/// P-17 My Jobs tab.
class ProJobsView extends GetView<ProJobsController> {
  const ProJobsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'My Jobs',
      subtitle: 'Track your work',
      showBack: false,
      body: [
        Obx(
          () => ChipGroup(
            options: ProJobsController.filters,
            selected: {controller.filter.value},
            onTap: controller.setFilter,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final list = controller.visible;
          if (list.isEmpty) return _empty();
          return Column(children: [for (final j in list) _jobCard(j)]);
        }),
      ],
    );
  }

  Widget _empty() {
    final name = ProJobsController.filters[controller.filter.value].toLowerCase();
    return EmptyState(
      icon: Icons.build_outlined,
      title: controller.filter.value == 0 ? 'No active or booked jobs' : 'No $name jobs',
      message: controller.filter.value == 0 ? 'Accept a request and it will show here.' : 'Jobs will show here when there are some.',
    );
  }

  Widget _jobCard(ProJob job) {
    final (String label, Color color) = switch (job.status) {
      ProJobStatus.active => ('Active', AppColors.blue),
      ProJobStatus.upcoming => ('Booked', AppColors.teal),
      ProJobStatus.completed => (job.amount > 0 ? Fmt.rs(job.amount) : 'Done', AppColors.success),
      ProJobStatus.cancelled => ('Cancelled', AppColors.error),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(
        title: job.title,
        subtitle: job.status == ProJobStatus.active ? '${job.area} · ${job.when}' : job.when,
        icon: job.icon,
        tone: job.tone,
        softIcon: true,
        onTap: () => controller.open(job),
        trailing: Text(label, style: AppTextStyles.bodyStrong.copyWith(color: color)),
      ),
    );
  }
}
