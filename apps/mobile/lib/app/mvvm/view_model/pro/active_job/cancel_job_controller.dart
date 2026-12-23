import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../config/app_contacts.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-26 Cancel Job, with the cancel dialog and the reason sheet.
class CancelJobController extends GetxController {
  CancelJobController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final reason = 0.obs;
  final detailsCtrl = TextEditingController();
  final cancelling = false.obs;

  Future<void> requestCancellation() async {
    final ok = await AppDialogs.confirm(
      title: 'Cancel this job?',
      message: 'It is free to cancel before you set off. Late cancellations lower your trust score.',
      confirmText: 'Yes, cancel job',
      cancelText: 'Keep job',
      kind: DialogKind.danger,
    );
    if (!ok) return;

    const reasons = ['Plan changed', 'Found another option', 'Booked by mistake', 'Other'];
    final why = await AppSheets.choose(
      title: 'Why are you cancelling?',
      options: reasons,
      actionText: 'Submit reason',
      secondaryText: 'Back',
    );
    if (why == null) return;

    final details = detailsCtrl.text.trim();
    cancelling.value = true;
    try {
      await _pro.cancelActiveJob(details.isEmpty ? reasons[why] : '${reasons[why]}: $details');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      cancelling.value = false;
    }
    Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 2});
    AppToast.show('Job cancelled. The customer has been told.');
  }

  Future<void> contactOperations() async {
    final picked = await AppSheets.choose(
      title: 'Contact operations',
      options: const ['Call Needora operations', 'Open help centre'],
      actionText: 'Continue',
    );
    if (picked == 0) {
      if (AppContacts.support.isEmpty) {
        AppToast.show('The support line is not open yet. Create a ticket and we will reply in the app.');
        Get.toNamed(AppRoutes.pHelp);
      } else {
        await DeviceService.call(AppContacts.support);
      }
    } else if (picked == 1) {
      Get.toNamed(AppRoutes.pHelp);
    }
  }

  @override
  void onClose() {
    detailsCtrl.dispose();
    super.onClose();
  }
}
