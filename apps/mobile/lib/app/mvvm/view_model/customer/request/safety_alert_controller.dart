import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

class Precaution {
  const Precaution(this.title, this.detail);

  final String title;
  final String detail;
}

/// C-14 Safety Alert.
class SafetyAlertController extends GetxController {
  SafetyAlertController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String headline;
  late final String reason;
  late final List<Precaution> steps;

  /// Steps the customer has ticked off. The first step starts done, like Figma.
  final done = <int>{0}.obs;

  RequestDraft get draft => _repo.draft;

  @override
  void onInit() {
    super.onInit();
    if (draft.emergency) {
      headline = 'This may be an emergency';
      reason = draft.safetyMessage.isEmpty ? 'Move away from the area and stay safe.' : draft.safetyMessage;
      steps = const [
        Precaution('Move away from the area', 'Take children and pets with you'),
        Precaution('Do not touch switches or appliances', 'They can cause a spark'),
        Precaution('Call Rescue 1122 if it gets worse', 'Then wait for the professional'),
      ];
    } else if (draft.category == 'Electrical') {
      headline = 'Possible electrical risk';
      reason = 'Sparking points can cause shocks or a fire.';
      steps = const [
        Precaution('Switch off the main breaker', 'Usually in the distribution board'),
        Precaution('Do not touch the sparking point', 'Even if the power seems off'),
        Precaution('Keep children and pets away', 'Until the professional arrives'),
      ];
    } else {
      headline = 'Possible water and electrical risk';
      reason = 'Water near sockets can be dangerous.';
      steps = const [
        Precaution('Turn off the main water valve', 'Usually under the sink or near the meter'),
        Precaution('Switch off power near the leak', 'Use the main breaker if unsure'),
        Precaution('Keep children and pets away', 'Until the area is dry'),
      ];
    }
  }

  /// First step that is not done yet, shown with the blue ring.
  int get currentStep {
    for (var i = 0; i < steps.length; i++) {
      if (!done.contains(i)) return i;
    }
    return steps.length;
  }

  void toggle(int i) {
    if (done.contains(i)) {
      done.remove(i);
    } else {
      done.add(i);
    }
  }

  void requestUrgentHelp() {
    draft.urgent = true;
    AppToast.show('Marked as urgent. Nearby professionals will see it first.');
    Get.toNamed(AppRoutes.cBrief);
  }

  void precautionsTaken() => Get.toNamed(AppRoutes.cBrief);
}
