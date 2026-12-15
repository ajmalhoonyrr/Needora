import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/personal_controller.dart';
import 'widgets/apply_steps.dart';

/// P-02 Personal Details (step 1 of 6).
class PersonalDetailsView extends GetView<PersonalDetailsController> {
  const PersonalDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Personal Details',
      subtitle: 'Step 1 of 6 · Tell us about yourself',
      bottom: Obx(
        () => PrimaryButton(label: 'Save & continue', loading: controller.saving.value, onTap: controller.saveAndContinue),
      ),
      body: [
        const ApplySteps(current: 0),
        Obx(
          () => LabeledField(
            label: 'Full name',
            controller: controller.nameCtrl,
            icon: Icons.person_outline_rounded,
            hint: 'Your name as on CNIC',
            valid: controller.nameValid.value,
            error: controller.nameError.value,
            onChanged: controller.onNameChanged,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'CNIC number',
            controller: controller.cnicCtrl,
            icon: Icons.credit_card_outlined,
            hint: '35201-XXXXXXX-X',
            keyboardType: TextInputType.number,
            error: controller.cnicError.value,
            onChanged: controller.onCnicChanged,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Date of birth',
            controller: controller.dobCtrl,
            icon: Icons.calendar_today_outlined,
            hint: 'DD / MM / YYYY',
            readOnly: true,
            onTap: controller.pickDob,
            error: controller.dobError.value,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'City',
            controller: controller.cityCtrl,
            icon: Icons.location_on_outlined,
            hint: 'Sahiwal',
            error: controller.cityError.value,
          ),
        ),
        const SizedBox(height: 16),
        _selfieRow(),
        const SizedBox(height: 12),
        const InfoBanner(text: 'Your details are used only for verification.', icon: Icons.lock_outline_rounded),
      ],
    );
  }

  Widget _selfieRow() {
    return Obx(() {
      final done = controller.selfieTaken.value;
      final busy = controller.capturing.value;
      return ListRowCard(
        title: done ? 'Live selfie captured' : 'Take a live selfie',
        subtitle: 'Used to match your ID document',
        icon: Icons.person_outline_rounded,
        softIcon: true,
        onTap: busy ? null : controller.captureSelfie,
        trailing: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (controller.selfiePath.value.isNotEmpty) ...[
                    ClipOval(child: AppImage(controller.selfiePath.value, width: 34, height: 34)),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    done ? 'Retake' : 'Capture',
                    style: AppTextStyles.bodyStrong.copyWith(color: done ? AppColors.green : AppColors.blue),
                  ),
                ],
              ),
      );
    });
  }
}
