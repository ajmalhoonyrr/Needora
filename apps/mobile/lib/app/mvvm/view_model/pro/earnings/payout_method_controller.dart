import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';

class PayoutOption {
  const PayoutOption(this.name, this.subtitle, this.icon, this.tone);

  final String name;
  final String subtitle;
  final IconData icon;
  final Tone tone;
}

/// P-33 Payout Method Setup / Edit.
class PayoutMethodController extends GetxController {
  PayoutMethodController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  static const options = [
    PayoutOption('Bank account', 'IBAN transfer', Icons.credit_card_rounded, Tone.blue),
    PayoutOption('JazzCash', 'Mobile wallet', Icons.phone_outlined, Tone.red),
    PayoutOption('Easypaisa', 'Mobile wallet', Icons.phone_outlined, Tone.green),
  ];

  final title = TextEditingController();
  final account = TextEditingController();

  final selected = 0.obs;
  final titleError = RxnString();
  final accountError = RxnString();
  final saving = false.obs;

  bool get isBank => selected.value == 0;

  @override
  void onInit() {
    super.onInit();
    final saved = options.indexWhere((o) => o.name == _repo.payoutMethod.value);
    selected.value = saved < 0 ? 0 : saved;
    title.text = _repo.accountTitle.value;
    account.text = _repo.iban.value;
  }

  void pick(int i) {
    if (i == selected.value) return;
    selected.value = i;
    accountError.value = null;
    // Keep the saved value only when switching back to the saved method.
    account.text = options[i].name == _repo.payoutMethod.value ? _repo.iban.value : '';
  }

  String? _checkAccount(String value) {
    if (isBank) {
      final iban = value.replaceAll(' ', '').toUpperCase();
      if (iban.isEmpty) return 'Enter your IBAN';
      if (!iban.startsWith('PK') || iban.length < 16 || iban.length > 24) {
        return 'IBAN starts with PK, e.g. PK36 SCBL 0000 0011 2345 6702';
      }
      return null;
    }
    return Validators.pkPhone(value);
  }

  Future<void> save() async {
    titleError.value = Validators.required(title.text, 'Account title');
    accountError.value = _checkAccount(account.text);
    if (titleError.value != null || accountError.value != null) return;

    saving.value = true;
    try {
      await _repo.sendCode();
      final code = await PromptDialog.otp(_repo.phone.value);
      if (code == null) return;
      await _repo.savePayout(
        method: options[selected.value].name,
        title: title.text.trim(),
        account: account.text.trim().toUpperCase(),
        code: code,
      );
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      saving.value = false;
    }
    Get.back();
    AppToast.show('Payout method saved');
  }

  @override
  void onClose() {
    title.dispose();
    account.dispose();
    super.onClose();
  }
}
