import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';

/// C-47 Edit profile.
class EditProfileController extends GetxController {
  EditProfileController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  late final name = TextEditingController(text: _session.customerName.value);
  late final phone = TextEditingController(text: '+92 ${_session.customerPhone.value}');
  late final email = TextEditingController(text: _session.customerEmail.value);
  late final city = TextEditingController(text: _session.customerCity.value);

  final nameError = RxnString();
  final phoneError = RxnString();
  final emailError = RxnString();
  final cityError = RxnString();
  final saving = false.obs;

  RxBool get hasPhoto => _session.customerPhoto;

  String get _phoneDigits => phone.text.replaceFirst('+92', '').trim();

  String get displayName => _session.customerName.value;

  /// Drives the green tick on the mobile field.
  late final phoneValid = (Validators.pkPhone(_phoneDigits) == null).obs;

  void onPhoneChanged(String _) {
    phoneError.value = null;
    phoneValid.value = Validators.pkPhone(_phoneDigits) == null;
  }

  /// Picked photo is kept in the session so every screen shows the same one.
  RxnString get photoPath => _session.customerPhotoPath;

  String? get photo => photoPath.value;

  Future<void> changePhoto() async {
    final path = await DeviceService.photoFromCameraOrGallery(title: 'Profile photo');
    if (path == null) return;
    try {
      await _session.uploadAvatar(path);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    photoPath.value = path;
    _session.customerPhoto.value = true;
    AppToast.show('Profile photo updated');
  }

  bool _validate() {
    nameError.value = Validators.required(name.text, 'Full name');
    phoneError.value = Validators.pkPhone(_phoneDigits);
    emailError.value = Validators.optionalEmail(email.text);
    cityError.value = Validators.required(city.text, 'City');
    return nameError.value == null && phoneError.value == null && emailError.value == null && cityError.value == null;
  }

  Future<void> save() async {
    if (!_validate()) return;
    // the number is the login, so a new one has to be confirmed with a code
    final digits = _phoneDigits.replaceAll(RegExp(r'\D'), '');
    final number = '${digits.substring(0, 3)} ${digits.substring(3)}';
    saving.value = true;
    try {
      if (number != _session.customerPhone.value) {
        await _session.sendPhoneCode(number);
        final code = await PromptDialog.otp('+92 $number');
        if (code == null) {
          saving.value = false;
          return;
        }
        await _session.changePhone(number, code);
      }
      await _session.updateProfile({
        'full_name': name.text.trim(),
        'email': email.text.trim().isEmpty ? null : email.text.trim(),
        'city': city.text.trim(),
      });
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    saving.value = false;
    Get.back();
    AppToast.show('Profile updated');
  }

  @override
  void onClose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    city.dispose();
    super.onClose();
  }
}
