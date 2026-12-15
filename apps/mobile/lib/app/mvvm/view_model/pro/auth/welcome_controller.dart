import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/password_sheet.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../view/pro/auth/widgets/otp_sheet.dart';

/// P-01 Welcome, Professional.
class ProWelcomeController extends GetxController {
  ProWelcomeController({SessionRepository? session, ProRepository? pro})
      : _session = session ?? Get.find<SessionRepository>(),
        _pro = pro ?? Get.find<ProRepository>();

  final SessionRepository _session;
  final ProRepository _pro;

  final phoneCtrl = TextEditingController();
  final phoneError = RxnString();

  RxString get language => _session.language;

  @override
  void onInit() {
    super.onInit();
    final saved = _session.pendingPhone;
    if (saved.isNotEmpty) phoneCtrl.text = '+92 $saved';
  }

  void setLanguage(int i) => _session.language.value = i == 0 ? 'English' : 'Urdu';

  /// The field shows +92, so drop the country code before checking the number.
  String get _localDigits {
    var digits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('92')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }

  void onPhoneChanged(String _) => phoneError.value = null;

  final busy = false.obs;

  Future<void> signInWithOtp() => _otpThen(apply: false);

  /// New professionals also verify the phone first, the application is saved on their account.
  Future<void> apply() => _otpThen(apply: true);

  Future<void> _otpThen({required bool apply}) async {
    final error = Validators.pkPhone(_localDigits);
    phoneError.value = error;
    if (error != null || busy.value) return;

    final local = _localDigits;
    final phone = '+92 ${local.substring(0, 3)} ${local.substring(3)}';
    busy.value = true;
    try {
      await _session.requestOtp(local);
    } on ApiException catch (e) {
      busy.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    busy.value = false;
    final code = await Get.bottomSheet<String>(
      OtpSheet(phone: phone),
      isScrollControlled: true,
      barrierColor: const Color(0xB3606F84),
    );
    if (code == null) return;
    await _finishSignIn(() => _session.verifyOtp(code, AppRole.professional), apply: apply);
  }

  /// Number + password instead of a code.
  Future<void> signInWithPassword() async {
    final error = Validators.pkPhone(_localDigits);
    phoneError.value = error;
    if (error != null || busy.value) return;
    final local = _localDigits;
    final password = await PasswordSheet.open('+92 ${local.substring(0, 3)} ${local.substring(3)}');
    if (password == null) return;
    await _finishSignIn(() => _session.signInWithPassword(local, password, AppRole.professional), apply: false);
  }

  Future<void> _finishSignIn(Future<void> Function() signIn, {required bool apply}) async {
    busy.value = true;
    try {
      await signIn();
      await _pro.loadMe();
    } on ApiException catch (e) {
      busy.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    busy.value = false;

    // Where to go depends on the verification status from the server.
    final status = _pro.verification.value;
    if (status == 'APPROVED' || status == 'SUSPENDED') {
      await _session.signIn(AppRole.professional);
      Get.offAllNamed(AppRoutes.pShell);
    } else if (status == 'DRAFT') {
      if (!apply) AppToast.show('Finish your application to start taking jobs.');
      Get.toNamed(AppRoutes.pPersonal);
    } else {
      Get.offAllNamed(AppRoutes.pStatus);
    }
  }

  /// Not signed in, so the splash asks customer or professional again.
  void switchSide() => Get.offAllNamed(AppRoutes.splash);

  @override
  void onClose() {
    phoneCtrl.dispose();
    super.onClose();
  }
}
