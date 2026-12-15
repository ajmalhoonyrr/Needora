import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-16 Matched professionals for the job just created.
class MatchesController extends GetxController {
  MatchesController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final loading = true.obs;

  /// Index of the card whose Request button is busy, -1 when none.
  final requesting = (-1).obs;

  RxList<Professional> get matches => _repo.matches;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.draft.jobId ?? _repo.currentJobId.value;
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      await _repo.loadMatches(jobId);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
    loading.value = false;
  }

  void openProfile(int index) {
    Get.toNamed(AppRoutes.cProProfile, arguments: {'proId': matches[index].id, 'index': index, 'jobId': jobId});
  }

  Future<void> request(int index) async {
    requesting.value = index;
    try {
      await _repo.requestPro(jobId, matches[index].id);
    } on ApiException catch (e) {
      requesting.value = -1;
      AppToast.show(e.message, error: true);
      return;
    }
    requesting.value = -1;
    // the request is now a real job, so back from here should go home and
    // not into the matches list again (that would send a second request)
    Get.offAllNamed(AppRoutes.cShell);
    Get.toNamed(AppRoutes.cRequestSent, arguments: {'jobId': jobId});
  }
}
