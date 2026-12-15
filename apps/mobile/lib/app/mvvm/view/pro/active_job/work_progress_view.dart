import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/work_progress_controller.dart';

/// P-15 Work in Progress.
class WorkProgressView extends GetView<WorkProgressController> {
  const WorkProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Work in Progress',
      subtitle: 'Document your work with photos',
      bottom: ButtonPair(
        primary: PrimaryButton(
          label: 'Mark work complete',
          icon: Icons.check_rounded,
          kind: ButtonKind.success,
          onTap: controller.markComplete,
        ),
        secondary: SecondaryButton(label: 'Request change order', onTap: controller.changeOrder),
      ),
      body: [
        Obx(() => HeroCard(kicker: 'Timer', value: controller.timer, badge: 'Working', caption: controller.caption)),
        const SectionTitle('Before and after evidence', top: 18),
        Obx(
          () => PhotoGrid(
            images: controller.evidence.toList(),
            onAdd: controller.addPhoto,
            onRemove: controller.removePhoto,
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Progress note',
          controller: controller.noteCtrl,
          hint: 'e.g. Cartridge replaced. Testing for leaks.',
          maxLines: 3,
        ),
      ],
    );
  }
}
