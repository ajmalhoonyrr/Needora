import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/documents_controller.dart';
import 'widgets/apply_steps.dart';

/// P-04 Documents & Portfolio (step 3 of 6).
class DocumentsView extends GetView<DocumentsController> {
  const DocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Documents & Portfolio',
      subtitle: 'Step 3 of 6 · Upload for verification',
      bottom: PrimaryButton(label: 'Save & continue', onTap: controller.saveAndContinue),
      body: [
        const ApplySteps(current: 2),
        Obx(
          () => _docRow(
            id: 'cnic',
            title: 'CNIC front and back',
            icon: Icons.credit_card_outlined,
            tone: Tone.green,
            done: controller.cnicUploaded.value,
            doneText: 'Uploaded · clear',
            pendingText: 'Front and back photo',
            action: 'Upload',
            actionColor: AppColors.blue,
          ),
        ),
        Obx(
          () => _docRow(
            id: 'trade',
            title: 'Trade certificate',
            icon: Icons.workspace_premium_outlined,
            tone: Tone.blue,
            done: controller.tradeCertificate.value,
            doneText: 'Uploaded · adds trust',
            pendingText: 'Optional · adds trust',
            action: 'Upload',
            actionColor: AppColors.blue,
          ),
        ),
        Obx(
          () => _docRow(
            id: 'police',
            title: 'Police clearance',
            icon: Icons.shield_outlined,
            tone: Tone.orange,
            done: controller.policeClearance.value,
            doneText: 'Uploaded · in review',
            pendingText: 'Pending upload',
            action: 'Add',
            actionColor: AppColors.warning,
          ),
        ),
        const SectionTitle('Equipment', top: 4),
        Obx(
          () => ChipGroup(
            options: DocumentsController.allEquipment,
            selected: controller.selectedEquipment,
            onTap: controller.toggleEquipment,
          ),
        ),
        const SectionTitle('Portfolio photos', top: 16),
        Obx(
          () => PhotoGrid(
            images: controller.portfolio.toList(),
            onAdd: controller.addPhoto,
            onRemove: controller.removePhoto,
            max: DocumentsController.maxPortfolio,
          ),
        ),
      ],
    );
  }

  Widget _docRow({
    required String id,
    required String title,
    required IconData icon,
    required Tone tone,
    required bool done,
    required String doneText,
    required String pendingText,
    required String action,
    required Color actionColor,
  }) {
    final busy = controller.uploading.value == id;
    final file = controller.files[id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(
        title: title,
        subtitle: done ? doneText : pendingText,
        icon: icon,
        tone: tone,
        softIcon: true,
        onTap: () => controller.upload(id),
        trailing: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // small preview of the photo the pro just uploaded
                  if (file != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AppImage(file, width: 34, height: 34),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    done ? 'Done' : action,
                    style: AppTextStyles.bodyStrong.copyWith(color: done ? AppColors.green : actionColor),
                  ),
                ],
              ),
      ),
    );
  }
}
