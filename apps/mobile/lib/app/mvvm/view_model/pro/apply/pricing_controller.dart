import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';

/// P-06 Availability & Pricing (step 5 of 6).
class PricingController extends GetxController {
  PricingController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final feeCtrl = TextEditingController();
  final rateCtrl = TextEditingController();
  final feeError = RxnString();
  final rateError = RxnString();

  RxBool get weekdays => _pro.weekdays;
  RxBool get saturday => _pro.saturday;
  RxBool get sunday => _pro.weekend;
  RxString get weekdayHours => _pro.weekdayHours;

  @override
  void onInit() {
    super.onInit();
    feeCtrl.text = Fmt.rs(_pro.visitFee.value);
    rateCtrl.text = Fmt.rs(_pro.hourlyRate.value);
  }

  void saveAndContinue() {
    feeError.value = Validators.amount(feeCtrl.text);
    rateError.value = Validators.amount(rateCtrl.text);
    if (feeError.value != null || rateError.value != null) return;
    if (!weekdays.value && !saturday.value && !sunday.value) {
      AppToast.show('Turn on at least one working day', error: true);
      return;
    }
    _pro.visitFee.value = Validators.parseAmount(feeCtrl.text);
    _pro.hourlyRate.value = Validators.parseAmount(rateCtrl.text);
    Get.toNamed(AppRoutes.pPayout);
  }

  @override
  void onClose() {
    feeCtrl.dispose();
    rateCtrl.dispose();
    super.onClose();
  }
}
