import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/profile/edit_profile_controller.dart';

/// C-47 Edit profile.
class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Edit profile',
      subtitle: 'Keep your details up to date',
      bottom: Obx(
        () => PrimaryButton(label: 'Save changes', icon: Icons.check_rounded, loading: c.saving.value, onTap: c.save),
      ),
      body: [
        _photo(),
        const SizedBox(height: 18),
        Obx(
          () => NField(
            label: 'Full name',
            controller: c.name,
            icon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
            error: c.nameError.value,
            onChanged: (_) => c.nameError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'Mobile',
            controller: c.phone,
            icon: Icons.call_outlined,
            keyboardType: TextInputType.phone,
            valid: c.phoneError.value == null && c.phoneValid.value,
            error: c.phoneError.value,
            onChanged: c.onPhoneChanged,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'Email',
            controller: c.email,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            error: c.emailError.value,
            onChanged: (_) => c.emailError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'City',
            controller: c.city,
            icon: Icons.location_on_outlined,
            error: c.cityError.value,
            onChanged: (_) => c.cityError.value = null,
          ),
        ),
      ],
    );
  }

  Widget _photo() {
    return Column(
      children: [
        GestureDetector(
          onTap: controller.changePhoto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Obx(
                () => Avatar(
                  image: controller.photo,
                  name: controller.displayName,
                  size: 110,
                  circle: true,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 4,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 17),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LinkText('Add a profile photo', onTap: controller.changePhoto),
      ],
    );
  }
}
