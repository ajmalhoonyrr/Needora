import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';

/// C-46 Notification preferences. Changes stay local until Save.
class NotificationPrefsController extends GetxController {
  NotificationPrefsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final jobUpdates = _repo.jobUpdates.value.obs;
  late final quoteUpdates = _repo.quoteUpdates.value.obs;
  late final offers = _repo.offers.value.obs;
  late final smsBackup = _repo.smsBackup.value.obs;
  final saving = false.obs;

  void safetyLocked() => AppToast.show('Safety alerts cannot be turned off');

  Future<void> save() async {
    saving.value = true;
    try {
      await _repo.savePrefs(jobs: jobUpdates.value, quotes: quoteUpdates.value, offer: offers.value, sms: smsBackup.value);
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    saving.value = false;
    Get.back();
    AppToast.show('Notification preferences saved');
  }
}
