import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-07 Payout & Agreement (step 6 of 6).
class PayoutSetupController extends GetxController {
  PayoutSetupController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final titleCtrl = TextEditingController();
  final accountCtrl = TextEditingController();
  final titleError = RxnString();
  final accountError = RxnString();

  /// 0 bank account, 1 mobile wallet.
  final method = 0.obs;
  final agreed = false.obs;
  final submitting = false.obs;

  bool get isBank => method.value == 0;

  @override
  void onInit() {
    super.onInit();
    titleCtrl.text = _pro.accountTitle.value;
    method.value = _pro.payoutMethod.value == 'Mobile wallet' ? 1 : 0;
  }

  void setMethod(int i) {
    method.value = i;
    accountCtrl.clear();
    accountError.value = null;
  }

  String? _checkAccount(String value) {
    if (!isBank) return Validators.pkPhone(value);
    final iban = value.replaceAll(' ', '').toUpperCase();
    if (iban.isEmpty) return 'Enter your IBAN';
    if (!RegExp(r'^PK\d{2}[A-Z]{4}\d{16}$').hasMatch(iban)) return 'Enter a valid IBAN like PK36SCBL0000001123456702';
    return null;
  }

  Future<void> submit() async {
    titleError.value = Validators.required(titleCtrl.text, 'Account title');
    accountError.value = _checkAccount(accountCtrl.text);
    if (titleError.value != null || accountError.value != null) return;

    _pro.payoutMethod.value = isBank ? 'Bank account' : 'Mobile wallet';
    _pro.accountTitle.value = titleCtrl.text.trim();
    _pro.iban.value = accountCtrl.text.trim();

    submitting.value = true;
    try {
      await _pro.savePayout();
      await _pro.saveWorkingHours();
      await _pro.saveApplication(submit: true);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      submitting.value = false;
    }
    Get.offAllNamed(AppRoutes.pStatus);
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    accountCtrl.dispose();
    super.onClose();
  }
}
