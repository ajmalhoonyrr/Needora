import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-40 Cancel request.
class CancelRequestController extends GetxController {
  CancelRequestController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const reasons = ['Found another solution', 'Booked by mistake', 'Price is too high', 'Other reason'];
  static const otherReasons = ['Plan changed', 'Found another option', 'Booked by mistake', 'Other'];

  late final String jobId;
  final reason = 0.obs;

  /// Detail picked from the "Why are you cancelling?" sheet for Other reason.
  final otherDetail = RxnString();
  final cancelling = false.obs;

  CustomerJob get job => _repo.job(jobId);

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
  }

  Future<void> pickReason(int i) async {
    reason.value = i;
    if (i != reasons.length - 1) return;
    final picked = await AppSheets.choose(
      title: 'Why are you cancelling?',
      options: otherReasons,
      initial: otherDetail.value == null ? null : otherReasons.indexOf(otherDetail.value!),
      actionText: 'Submit reason',
      secondaryText: 'Back',
    );
    if (picked != null) otherDetail.value = otherReasons[picked];
  }

  String get _reasonText {
    if (reason.value == reasons.length - 1 && otherDetail.value != null) return otherDetail.value!;
    return reasons[reason.value];
  }

  Future<void> cancelRequest() async {
    final ok = await AppDialogs.confirm(
      title: 'Cancel this job?',
      message: 'Proposed: free cancellation before a professional sets off. After that the visit fee may apply.',
      confirmText: 'Yes, cancel job',
      cancelText: 'Keep job',
      kind: DialogKind.danger,
    );
    if (!ok) return;
    cancelling.value = true;
    try {
      await _repo.cancelJob(job, _reasonText);
    } on ApiException catch (e) {
      cancelling.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    cancelling.value = false;
    AppToast.show('Request ${job.code} cancelled');
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
  }

  void keepRequest() => Get.back();
}
