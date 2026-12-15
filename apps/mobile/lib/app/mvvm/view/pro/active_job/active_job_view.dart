import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/active_job_controller.dart';

/// P-12 Active Job.
class ActiveJobView extends GetView<ActiveJobController> {
  const ActiveJobView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Active Job',
      subtitle: 'Heading to customer · ${controller.area}',
      trailing: HeaderPill('More', onTap: controller.openMore),
      bottom: ButtonPair(
        primary: Obx(
          () => controller.departed
              ? PrimaryButton(
                  label: 'I have arrived',
                  icon: Icons.check_rounded,
                  kind: ButtonKind.success,
                  loading: controller.navigating.value,
                  onTap: () => controller.arrived(),
                )
              : PrimaryButton(
                  label: 'Navigate',
                  icon: Icons.location_on_outlined,
                  loading: controller.navigating.value,
                  onTap: controller.navigate,
                ),
        ),
        secondary: SecondaryButton(label: 'Call or chat customer', onTap: controller.contactCustomer),
      ),
      body: [
        const MapPreview(mode: MapMode.dot, height: 120),
        const SizedBox(height: 12),
        Obx(
          () => HeroCard(
            kicker: 'Visit time',
            value: controller.visitTime,
            badge: controller.departed ? 'En route' : 'Booked',
            caption: '${controller.distance} · ${controller.title}',
          ),
        ),
        const SizedBox(height: 14),
        Obx(() => StepTimeline(steps: controller.steps)),
        const SizedBox(height: 14),
        const InfoBanner(text: 'Customer contact is shared only during this job.', icon: Icons.phone_outlined),
        Obx(
          () => controller.departed
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Center(child: LinkText('Open directions again', onTap: controller.navigate)),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
