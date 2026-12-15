import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/completion/dispute_controller.dart';

/// C-25 Report an issue.
class DisputeView extends GetView<DisputeController> {
  const DisputeView({super.key});

  @override
  Widget build(BuildContext context) {
    const reasons = DisputeController.reasons;
    return NPage(
      title: 'Report an issue',
      subtitle: 'Our team will review within 24 hours',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Submit dispute',
            icon: Icons.flag_outlined,
            kind: ButtonKind.danger,
            loading: controller.submitting.value,
            onTap: controller.submit,
          ),
        ),
        secondary: SecondaryButton(label: 'Cancel', onTap: controller.cancel),
      ),
      body: [
        Obx(
          () => Column(
            children: [
              for (var i = 0; i < reasons.length; i++)
                OptionCard(
                  title: reasons[i],
                  selected: controller.reason.value == i,
                  onTap: () => controller.reason.value = i,
                ),
            ],
          ),
        ),
        NoteBox(
          label: 'Describe what happened',
          controller: controller.details,
          hint: 'Add details so we can help faster...',
          maxLength: 1000,
        ),
        const SizedBox(height: 14),
        Obx(() {
          final photos = controller.photos.toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListRowCard(
                title: 'Attach evidence',
                subtitle: photos.isEmpty
                    ? 'Photos or short video, up to ${DisputeController.maxFiles} files'
                    : '${photos.length} of ${DisputeController.maxFiles} files attached',
                icon: Icons.photo_camera_outlined,
                tone: Tone.red,
                showChevron: false,
                onTap: controller.attachEvidence,
              ),
              if (photos.isNotEmpty) ...[
                const SizedBox(height: 12),
                PhotoGrid(
                  images: photos,
                  max: DisputeController.maxFiles,
                  height: 90,
                  onAdd: controller.attachEvidence,
                  onRemove: controller.removePhoto,
                ),
              ],
            ],
          );
        }),
      ],
    );
  }
}
