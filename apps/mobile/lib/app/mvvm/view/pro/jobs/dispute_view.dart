import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/jobs/dispute_controller.dart';

/// P-32 Dispute Response.
class DisputeView extends GetView<DisputeController> {
  const DisputeView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Dispute Response',
      subtitle: 'Respond within 48 hours',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Submit response',
            loading: controller.sending.value,
            onTap: controller.submit,
          ),
        ),
        secondary: SecondaryButton(label: 'Upload evidence', onTap: controller.uploadEvidence),
      ),
      body: [
        Obx(() => DetailRows(rows: controller.rows, emphasizeLast: true, compact: true)),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Your response',
            controller: controller.responseCtrl,
            hint: 'e.g. Leak was fixed and tested before leaving.',
            maxLines: 3,
            error: controller.responseError.value,
            onChanged: (_) => controller.responseError.value = null,
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => PhotoGrid(
            images: controller.photos.toList(),
            onAdd: controller.uploadEvidence,
            onRemove: controller.removePhoto,
            columns: 2,
            max: 4,
          ),
        ),
      ],
    );
  }
}
