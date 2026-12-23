import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-02 Personal Details (step 1 of 6).
class PersonalDetailsController extends GetxController {
  PersonalDetailsController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final nameCtrl = TextEditingController();
  final cnicCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  final cityCtrl = TextEditingController();

  final nameError = RxnString();
  final cnicError = RxnString();
  final dobError = RxnString();
  final cityError = RxnString();
  final nameValid = false.obs;

  final selfieTaken = false.obs;
  final selfiePath = ''.obs;
  final capturing = false.obs;
  final saving = false.obs;
  DateTime? _born;

  @override
  void onInit() {
    super.onInit();
    nameCtrl.text = _pro.name.value;
    cityCtrl.text = _pro.city.value;
    cnicCtrl.text = _pro.cnic;
    if (_pro.birthDate != null) _showDob(_pro.birthDate!);
    // A selfie sent earlier is already on the server.
    selfieTaken.value = _pro.selfieUploaded.value;
    nameValid.value = nameCtrl.text.trim().isNotEmpty;
  }

  void onNameChanged(String v) {
    nameError.value = null;
    nameValid.value = v.trim().length > 2;
  }

  /// Adds the dashes while typing: 35201-1234567-1.
  void onCnicChanged(String v) {
    cnicError.value = null;
    final digits = v.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length && i < 13; i++) {
      if (i == 5 || i == 12) buffer.write('-');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    if (text != v) {
      cnicCtrl.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    }
  }

  Future<void> pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: _born ?? DateTime(1994, 3, 14),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Date of birth',
    );
    if (picked == null) return;
    _showDob(picked);
    dobError.value = null;
  }

  void _showDob(DateTime date) {
    _born = date;
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    dobCtrl.text = '$d / $m / ${date.year}';
  }

  Future<void> captureSelfie() async {
    capturing.value = true;
    final path = await DeviceService.takePhoto(front: true);
    capturing.value = false;
    if (path == null) return;
    selfiePath.value = path;
    _pro.selfieUploaded.value = false; // new photo, send it again
    selfieTaken.value = true;
    AppToast.show('Selfie captured');
  }

  Future<void> saveAndContinue() async {
    nameError.value = nameCtrl.text.trim().length < 3 ? 'Enter your full name' : null;
    cnicError.value = Validators.cnic(cnicCtrl.text);
    dobError.value = Validators.required(dobCtrl.text, 'Date of birth');
    cityError.value = Validators.required(cityCtrl.text, 'City');
    final ok = nameError.value == null && cnicError.value == null && dobError.value == null && cityError.value == null;
    if (!ok || saving.value) return;
    if (!selfieTaken.value) {
      AppToast.show('Take a live selfie to continue', error: true);
      return;
    }
    final name = nameCtrl.text.trim();
    final city = cityCtrl.text.trim();
    saving.value = true;
    try {
      await _pro.saveIdentity(cnicCtrl.text.trim(), _born!);
      // The selfie goes to the verification team as a document.
      if (selfiePath.value.isNotEmpty && !_pro.selfieUploaded.value) {
        await _pro.uploadDocument('SELFIE', selfiePath.value);
        _pro.selfieUploaded.value = true;
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      saving.value = false;
    }
    _pro.name.value = name;
    _pro.city.value = city;
    Get.toNamed(AppRoutes.pSkills);
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    cnicCtrl.dispose();
    dobCtrl.dispose();
    cityCtrl.dispose();
    super.onClose();
  }
}
