import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-18 Request sent. Turns to "accepted" when the pro accepts in his app
/// (the job.updated live event refreshes the job in the repository).
class RequestSentController extends GetxController {
  RequestSentController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final accepted = false.obs;
  Worker? _worker;

  CustomerJob get job => _repo.job(jobId);
  Professional get pro => _repo.pro(job.proId);

  bool get _isAccepted => job.status != JobStatus.requested && job.status != JobStatus.cancelled;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    _repo.currentJobId.value = jobId;
    accepted.value = _isAccepted;
    _worker = ever(_repo.jobs, (_) => accepted.value = _isAccepted);
  }

  void trackRequest() => Get.offNamed(AppRoutes.cTracking, arguments: {'jobId': jobId});

  void backToHome() => Get.offAllNamed(AppRoutes.cShell);

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
