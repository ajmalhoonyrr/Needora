import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../config/app_contacts.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/device_service.dart';
import 'job_flow.dart';

/// P-30 Site Access Issue (customer not available).
class SiteIssueController extends GetxController {
  SiteIssueController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final notesCtrl = TextEditingController();
  final attempts = <String>[].obs;
  late final String arrivedAt;
  late final String calledAt;

  List<TimelineStep> get steps => [
        TimelineStep('Arrived $arrivedAt', 'Location verified', StepStatus.done),
        TimelineStep('Called customer', 'No answer · $calledAt', StepStatus.done),
        for (final a in attempts) TimelineStep('Called again', 'No answer · $a', StepStatus.done),
        const TimelineStep('Waiting', 'Wait up to 15 min', StepStatus.current),
      ];

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    arrivedAt = Fmt.time(now.subtract(const Duration(minutes: 5)));
    calledAt = Fmt.time(now);
  }

  void recordAttempt() {
    attempts.add(Fmt.time(DateTime.now()));
    AppToast.show('Attempt recorded at ${attempts.last}');
  }

  Future<void> callOrChat() async {
    final picked = await AppSheets.choose(
      title: 'Contact customer',
      subtitle: 'Calls go through a Needora relay number so both numbers stay private.',
      options: const ['Call customer', 'Chat with customer'],
      actionText: 'Continue',
    );
    if (picked == 0) {
      final ok = await DeviceService.call(AppContacts.callRelay);
      if (ok) recordAttempt();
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
