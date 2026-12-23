import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/site_issue_controller.dart';

/// P-30 Site Access Issue.
class SiteIssueView extends GetView<SiteIssueController> {
  const SiteIssueView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Site Access Issue',
      subtitle: 'Customer not available at the location',
      bottom: ButtonPair(
        primary: Obx(() => PrimaryButton(label: 'Record attempt', loading: controller.saving.value, onTap: controller.recordAttempt)),
        secondary: SecondaryButton(label: 'Call or chat', onTap: controller.callOrChat),
      ),
      body: [
        Obx(() => StepTimeline(steps: controller.steps)),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Notes',
          controller: controller.notesCtrl,
          hint: 'e.g. Gate locked, no reply.',
          maxLines: 2,
        ),
        const SizedBox(height: 14),
        const InfoBanner(
          text: 'Wait up to 15 minutes for the customer.',
          tone: Tone.orange,
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }
}
