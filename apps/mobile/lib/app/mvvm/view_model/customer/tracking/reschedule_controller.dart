import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import '../catalogue/category_router.dart';

/// C-39 Reschedule visit.
class RescheduleController extends GetxController {
  RescheduleController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  final slots = CategoryRouter.upcoming(['Today, 6 PM', 'Tomorrow, 10 AM', 'Tomorrow, 2 PM', 'Sat, 11 AM']);

  late final String jobId;
  late final slot = slots.indexOf('Tomorrow, 10 AM').obs;
  final saving = false.obs;

  CustomerJob get job => _repo.job(jobId);

  String get proName => _repo.pro(job.proId).name;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
  }

  Future<void> confirm() async {
    final when = CategoryRouter.timeFor(slots[slot.value]);
    if (when == null) return;
    saving.value = true;
    try {
      await _repo.reschedule(job, when);
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message,
          error: true);
      return;
    }
    saving.value = false;
    Get.back();
    AppToast.show(job.proId == null ? 'Visit time changed' : 'Visit time changed. ${proName.split(' ').first} has been told.');
  }

  void keepCurrent() => Get.back();
}
