import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/assessment_controller.dart';

/// C-13 AI Assessment Result.
class AssessmentView extends GetView<AssessmentController> {
  const AssessmentView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'AI assessment',
      subtitle: 'Based on your description and answers',
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Looks right, continue', icon: Icons.check_rounded, onTap: controller.looksRight),
        secondary: SecondaryButton(label: 'Edit details', icon: Icons.auto_awesome, onTap: controller.editDetails),
      ),
      body: [
        PhotoBanner(image: controller.photo, chip: controller.photoChip, height: 104),
        const SizedBox(height: 12),
        DetailRows(rows: controller.rows, emphasizeLast: true),
        const SizedBox(height: 14),
        const InfoBanner(
          text: 'You confirmed the service. The professional decides the final scope and price after inspection.',
          icon: Icons.auto_awesome,
        ),
      ],
    );
  }
}
