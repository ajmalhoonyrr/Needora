import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/password_sheet.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';

/// C-03 Phone Number Entry.
class PhoneController extends GetxController {
  PhoneController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  final phoneController = TextEditingController();
  final phone = ''.obs;
  final sending = false.obs;

  /// Keeps only digits and adds the space after the network code: 300 1234567.
  final formatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
    TextInputFormatter.withFunction((oldValue, newValue) {
      final digits = newValue.text;
      final text = digits.length > 3 ? '${digits.substring(0, 3)} ${digits.substring(3)}' : digits;
      return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    }),
  ];

  bool get isValid => Validators.pkPhone(phone.value) == null;

  /// Only show the error once a full number has been typed.
  String? get error {
    final digits = phone.value.replaceAll(' ', '');
    if (digits.length < 10) return null;
    return Validators.pkPhone(phone.value);
  }

  void explainDisabled() {
    if (isValid || sending.value) return;
    AppToast.show(error ?? 'Enter your 10-digit mobile number, like 300 1234567');
  }

  Future<void> sendOtp() async {
    if (!isValid) return;
    sending.value = true;
    try {
      await _session.requestOtp(phone.value);
    } on ApiException catch (e) {
      sending.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    sending.value = false;
    AppToast.show('Code sent to +92 ${phone.value}');
    Get.toNamed(AppRoutes.cOtp);
  }

  /// Number + password instead of a code (accounts that have a password).
  Future<void> signInWithPassword() async {
    if (!isValid) {
      explainDisabled();
      return;
    }
    final password = await PasswordSheet.open('+92 ${phone.value}');
    if (password == null) return;
    sending.value = true;
    try {
      await _session.signInWithPassword(phone.value, password, AppRole.customer);
    } on ApiException catch (e) {
      sending.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    if (isClosed) return;
    sending.value = false;
    // same as after the OTP: returning customers go home, new ones set up the profile
    if (_session.hasProfile) {
      await _session.signIn(AppRole.customer);
      Get.offAllNamed(AppRoutes.cShell);
    } else {
      Get.offNamed(AppRoutes.cProfileSetup);
    }
  }

  void openTerms() => Get.toNamed(AppRoutes.cLegal);

  /// Used when this screen is the first one in the stack (came from splash).
  void backToStart() => Get.offAllNamed(AppRoutes.splash);

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
