import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import 'job_flow.dart';

/// P-27 Visit Detail (inspection fee). Arguments: {'jobId'} for a booked
/// job from My Jobs, otherwise the current job.
class VisitDetailController extends GetxController {
  VisitDetailController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final saving = false.obs;
  final loading = false.obs;

  Map<String, dynamic>? get _booking => _pro.booking;

  /// The visit fee is recorded on the server once the pro has arrived.
  bool get arrived => _booking?['arrived_at'] != null;

  /// Booked but the visit has not started.
  bool get upcoming => !arrived;

  int get fee => _pro.currentVisitFee;

  String get _visitTime {
    final from = _pro.current.value?['preferred_from'];
    return from == null ? 'As soon as possible' : ProRepository.when(from);
  }

  List<(String, String)> get rows => [
        ('Job', JobFlow.title(_pro)),
        ('Visit date', _visitTime),
        ('Inspection fee', Fmt.rs(fee)),
        ('Fee status', arrived ? 'Added to the bill' : 'Pending'),
      ];

  List<TimelineStep> get steps {
    if (upcoming) {
      return [
        const TimelineStep('Visit booked', 'Confirmed', StepStatus.done),
        TimelineStep('Arrive on site', '${JobFlow.area(_pro)} · $_visitTime', StepStatus.current),
        const TimelineStep('Inspection', 'After you arrive', StepStatus.pending),
      ];
    }
    final quoted = _pro.workQuotes.isNotEmpty;
    return [
      const TimelineStep('Arrived', 'Location verified', StepStatus.done),
      TimelineStep('Inspection', quoted ? 'Done' : 'In progress', quoted ? StepStatus.done : StepStatus.current),
      TimelineStep('Fee recorded', Fmt.rs(fee), StepStatus.done),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final id = args['jobId'] as String?;
    if (id != null && id != _pro.currentJobId) _load(id);
  }

  Future<void> _load(String id) async {
    loading.value = true;
    try {
      await _pro.loadJob(id);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      loading.value = false;
    }
  }

  Future<void> recordFee() async {
    if (upcoming) {
      AppToast.show('The fee is recorded when you arrive on $_visitTime.');
      return;
    }
    AppToast.show('The ${Fmt.rs(fee)} visit fee is already on the bill.');
  }

  /// Opens the job at the stage it is in.
  void startInspection() {
    if (upcoming) {
      Get.offNamed(AppRoutes.pActiveJob);
      return;
    }
    if (Get.previousRoute == AppRoutes.pArrival) {
      Get.back();
    } else {
      Get.offNamed(AppRoutes.pArrival);
    }
  }
}
