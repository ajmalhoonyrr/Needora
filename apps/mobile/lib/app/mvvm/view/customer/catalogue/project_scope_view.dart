import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/catalogue/project_scope_controller.dart';

/// C-34 Project Scope Builder.
class ProjectScopeView extends GetView<ProjectScopeController> {
  const ProjectScopeView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Describe your project',
      subtitle: 'For installation or multi-step work',
      trailing: const HeaderPill('Scope'),
      bottom: PrimaryButton(
        label: 'Request site inspection',
        icon: Icons.arrow_forward_rounded,
        onTap: controller.requestInspection,
      ),
      body: [
        Text('What do you need?', style: AppTextStyles.h3),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChipGroup(
                options: controller.needs,
                selected: controller.selected.toSet(),
                onTap: controller.toggle,
              ),
              if (controller.needsError != null) FieldError(controller.needsError!),
            ],
          ),
        ),
        const SizedBox(height: 16),
        NField(
          label: 'Rooms',
          icon: Icons.home_outlined,
          controller: controller.roomsController,
          readOnly: true,
          onTap: controller.pickRooms,
        ),
        const SizedBox(height: 14),
        NField(
          label: 'Timeline',
          icon: Icons.calendar_today_outlined,
          controller: controller.timelineController,
          readOnly: true,
          onTap: controller.pickTimeline,
        ),
        const SizedBox(height: 14),
        const InfoBanner(text: 'A site inspection may be needed before an accurate quote.'),
      ],
    );
  }
}
