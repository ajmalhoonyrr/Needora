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

  static const slots = ['Today, 6 PM', 'Tomorrow, 10 AM', 'Tomorrow, 2 PM', 'Sat, 11 AM'];

  late final String jobId;
  final slot = 1.obs;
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
      AppToast.show(e.status == 404 ? 'Rescheduling is not available yet. Please chat with ${proName.split(' ').first}.' : e.message,
          error: true);
      return;
    }
    saving.value = false;
    Get.back();
    AppToast.show('New time sent. ${proName.split(' ').first} will confirm it.');
  }

  void keepCurrent() => Get.back();
}
