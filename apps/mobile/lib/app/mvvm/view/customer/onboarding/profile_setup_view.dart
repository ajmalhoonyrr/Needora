import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/profile_setup_controller.dart';

/// C-05 Profile Setup.
class ProfileSetupView extends GetView<ProfileSetupController> {
  const ProfileSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Set up your profile',
      subtitle: 'Professionals will see your first name and area only',
      trailing: const HeaderPill('Step 3 of 4'),
      bottom: PrimaryButton(label: 'Continue', icon: Icons.arrow_forward_rounded, onTap: controller.submit),
      body: [
        _photo(),
        const SizedBox(height: 16),
        Obx(
          () => NField(
            label: 'Full name',
            icon: Icons.person_outline_rounded,
            controller: controller.nameController,
            textCapitalization: TextCapitalization.words,
            valid: controller.nameValid,
            error: controller.nameError,
            onChanged: (v) => controller.name.value = v,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'Email (optional)',
            icon: Icons.mail_outline_rounded,
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            hint: 'you@example.com',
            error: controller.emailError,
            onChanged: (v) => controller.email.value = v,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'City',
            icon: Icons.location_on_outlined,
            controller: controller.cityController,
            textCapitalization: TextCapitalization.words,
            error: controller.cityError,
            onChanged: (v) => controller.city.value = v,
          ),
        ),
      ],
    );
  }

  Widget _photo() {
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: controller.pickPhoto,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Obx(
                  () => controller.hasPhoto.value
                      ? Avatar(image: controller.photoPath.value ?? AppImages.ajmal, size: 118, circle: true)
                      : Container(
                          width: 118,
                          height: 118,
                          decoration: const BoxDecoration(color: AppColors.slateTint, shape: BoxShape.circle),
                          child: const Icon(Icons.person_outline_rounded, size: 52, color: AppColors.muted),
                        ),
                ),
                Positioned(
                  right: -4,
                  bottom: 4,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Add a profile photo',
                style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w500, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
