import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/visit_detail_controller.dart';

/// P-27 Visit Detail.
class VisitDetailView extends GetView<VisitDetailController> {
  const VisitDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Visit Detail',
      subtitle: 'Inspection fee record',
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Start inspection', onTap: controller.startInspection),
        secondary: Obx(
          () => SecondaryButton(
            label: controller.arrived ? 'Fee recorded' : (controller.saving.value ? 'Recording...' : 'Record fee'),
            icon: controller.arrived ? Icons.check_rounded : null,
            onTap: controller.arrived || controller.saving.value ? null : controller.recordFee,
          ),
        ),
      ),
      body: [
        Obx(() => DetailRows(rows: controller.rows, emphasizeLast: true, compact: true)),
        const SizedBox(height: 14),
        Obx(() => StepTimeline(steps: controller.steps)),
        const SizedBox(height: 14),
        InfoBanner(
          text: 'Proposed: ${Fmt.rs(controller.fee)} inspection fee, recorded once per visit.',
          tone: Tone.orange,
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }
}
