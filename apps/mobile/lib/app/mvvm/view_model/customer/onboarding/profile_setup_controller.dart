import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// C-05 Profile Setup.
class ProfileSetupController extends GetxController {
  ProfileSetupController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  late final nameController = TextEditingController(text: _session.customerName.value);
  late final emailController = TextEditingController(text: _session.customerEmail.value);
  late final cityController = TextEditingController(text: _session.customerCity.value);

  final name = ''.obs;
  final email = ''.obs;
  final city = ''.obs;
  final submitted = false.obs;

  RxBool get hasPhoto => _session.customerPhoto;

  final saving = false.obs;

  @override
  void onInit() {
    super.onInit();
    name.value = nameController.text;
    email.value = emailController.text;
    city.value = cityController.text;
  }

  String? get nameError => submitted.value ? Validators.required(name.value, 'Full name') : null;
  String? get emailError => Validators.optionalEmail(email.value);
  String? get cityError => submitted.value ? Validators.required(city.value, 'City') : null;

  bool get nameValid => Validators.required(name.value) == null;
  bool get emailValid => email.value.trim().isNotEmpty && emailError == null;
  bool get cityValid => Validators.required(city.value) == null;

  /// Picked photo (a phone file), kept in the session for the Profile tab.
  RxnString get photoPath => _session.customerPhotoPath;

  Future<void> pickPhoto() async {
    final path = await DeviceService.photoFromCameraOrGallery(title: 'Profile photo');
    if (path == null) return;
    photoPath.value = path;
    _session.customerPhoto.value = true;
    AppToast.show('Profile photo added');
  }

  Future<void> submit() async {
    submitted.value = true;
    if (!nameValid || !cityValid || emailError != null || saving.value) return;
    saving.value = true;
    try {
      await _session.updateProfile({
        'full_name': name.value.trim(),
        'email': email.value.trim().isEmpty ? null : email.value.trim(),
        'city': city.value.trim(),
        'language': _session.language.value == 'Urdu' ? 'ur' : 'en',
      });
      if (photoPath.value != null) await _session.uploadAvatar(photoPath.value!);
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    saving.value = false;
    Get.toNamed(AppRoutes.cLocation);
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    cityController.dispose();
    super.onClose();
  }
}
