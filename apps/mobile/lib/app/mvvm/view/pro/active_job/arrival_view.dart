import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/arrival_controller.dart';

/// P-13 Arrival & Diagnosis.
class ArrivalView extends GetView<ArrivalController> {
  const ArrivalView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Arrival & Diagnosis',
      subtitle: 'Confirm arrival and inspect the issue',
      trailing: HeaderPill('Visit fee', onTap: controller.openVisitDetail),
      bottom: PrimaryButton(label: 'Build quote', icon: Icons.request_quote_outlined, onTap: controller.buildQuote),
      body: [
        const StepTimeline(
          steps: [
            TimelineStep('Arrived on site', 'Location verified', StepStatus.done),
            TimelineStep('Inspection', 'In progress', StepStatus.current),
            TimelineStep('Quote', 'Next', StepStatus.pending),
          ],
        ),
        const SectionTitle('Issue found', top: 18),
        Obx(
          () => ChipGroup(
            options: ArrivalController.issues,
            selected: {controller.issue.value},
            onTap: controller.setIssue,
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Diagnosis notes',
          controller: controller.notesCtrl,
          hint: 'What did you find? e.g. washer is worn out',
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Obx(
          () => PhotoGrid(
            images: controller.photos.toList(),
            onAdd: controller.addPhoto,
            onRemove: controller.removePhoto,
          ),
        ),
      ],
    );
  }
}
