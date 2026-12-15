import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';

/// C-04 OTP Verification.
class OtpController extends GetxController {
  OtpController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  final codeController = TextEditingController();
  final focusNode = FocusNode();

  final code = ''.obs;
  final secondsLeft = 30.obs;
  final verifying = false.obs;
  final error = RxnString();

  Timer? _timer;

  String get phone => _session.pendingPhone;

  bool get isComplete => code.value.length == 4;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft.value = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        t.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  void onCodeChanged(String value) {
    code.value = value;
    error.value = null;
    // 4th digit typed: verify straight away, same as tapping the button
    if (value.length == 4) verify();
  }

  void focusBoxes() => focusNode.requestFocus();

  Future<void> resend() async {
    try {
      await _session.requestOtp();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    _startTimer();
    codeController.clear();
    code.value = '';
    AppToast.show('A new code was sent to +92 $phone');
  }

  Future<void> verify() async {
    if (verifying.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!isComplete) {
      error.value = 'Enter the 4-digit code';
      return;
    }
    verifying.value = true;
    try {
      await _session.verifyOtp(code.value, AppRole.customer);
    } on ApiException catch (e) {
      verifying.value = false;
      error.value = e.message;
      return;
    }
    if (isClosed) return;
    verifying.value = false;
    // a returning customer already has a profile, so skip the setup screens
    if (!_session.isNewUser && _session.hasProfile) {
      await _session.signIn(AppRole.customer);
      Get.offAllNamed(AppRoutes.cShell);
      return;
    }
    Get.offNamed(AppRoutes.cProfileSetup);
  }

  void changeNumber() => Get.back();

  @override
  void onClose() {
    _timer?.cancel();
    codeController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
