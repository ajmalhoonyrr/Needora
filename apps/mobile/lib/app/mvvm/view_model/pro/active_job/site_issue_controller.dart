import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../config/app_contacts.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import 'job_flow.dart';

/// P-30 Site Access Issue (customer not available).
class SiteIssueController extends GetxController {
  SiteIssueController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final notesCtrl = TextEditingController();
  final saving = false.obs;

  List<TimelineStep> get steps {
    final arrived = ProRepository.date(_pro.booking?['arrived_at']);
    return [
      if (arrived != null) TimelineStep('Arrived', Fmt.time(arrived), StepStatus.done),
      for (final a in _pro.accessAttempts) TimelineStep('No answer', _line(a), StepStatus.done),
      const TimelineStep('Waiting', 'Wait up to 15 min', StepStatus.current),
    ];
  }

  String _line(Map event) {
    final at = ProRepository.date(event['created_at']);
    final note = (event['note'] as String?) ?? '';
    return [if (at != null) Fmt.time(at), if (note.isNotEmpty) note].join(' · ');
  }

  Future<void> recordAttempt() async {
    saving.value = true;
    try {
      await _pro.recordAttempt(notesCtrl.text.trim());
      notesCtrl.clear();
      AppToast.show('Attempt recorded. The customer has been told you are there.');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      saving.value = false;
    }
  }

  Future<void> callOrChat() async {
    final picked = await AppSheets.choose(
      title: 'Contact customer',
      options: const ['Call customer', 'Chat with customer'],
      actionText: 'Continue',
    );
    if (picked == 0) {
      if (AppContacts.canCall) {
        await DeviceService.call(AppContacts.callRelay);
      } else {
        AppToast.show('Calling is not available yet. Send a message instead.');
        JobFlow.openChat(_pro);
      }
    } else if (picked == 1) {
      JobFlow.openChat(_pro);
    }
  }

  @override
  void onClose() {
    notesCtrl.dispose();
    super.onClose();
  }
}
