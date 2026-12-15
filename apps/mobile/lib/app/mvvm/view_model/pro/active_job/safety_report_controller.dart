import 'package:get/get.dart';

import '../../../../config/app_contacts.dart';
import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-31 Safety Report.
class SafetyReportController extends GetxController {
  final type = 0.obs;
  final detailsCtrl = TextEditingController();
  final detailsError = RxnString();
  final sending = false.obs;

  void setType(int i) => type.value = i;

  Future<void> submit() async {
    if (detailsCtrl.text.trim().length < 5) {
      detailsError.value = 'Tell us briefly what happened';
      return;
    }
    sending.value = true;
    final pro = Get.find<ProRepository>();
    try {
      // Goes to Needora operations as a support ticket linked to the job.
      await pro.sendTicket('Safety', 'Safety report: ${const ['Unsafe site', 'Threat or abuse', 'Injury'][type.value]}', detailsCtrl.text.trim(), jobId: pro.currentJobId);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      sending.value = false;
    }
    Get.back();
    AppToast.show('Safety report sent. Operations will contact you shortly.');
  }

  /// Opens the dialer with Rescue 1122.
  Future<void> callRescue() => DeviceService.call(AppContacts.rescue);

  Future<void> stopWork() async {
    final ok = await AppDialogs.confirm(
      title: 'Confirm this action?',
      message: 'This will update the job and notify the other party. You can review it later in job history.',
      confirmText: 'Confirm',
      cancelText: 'Not now',
    );
    if (!ok) return;
    Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 0});
    AppToast.show('Work stopped. Needora operations have been told.');
  }

  @override
  void onClose() {
    detailsCtrl.dispose();
    super.onClose();
  }
}
