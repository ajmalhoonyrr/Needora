import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-21 Quote Review & Approval.
class QuoteReviewController extends GetxController {
  QuoteReviewController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final approving = false.obs;

  CustomerJob get job => _repo.job(jobId);

  String get proName => _repo.pro(job.proId).name;

  List<(String, String)> get rows => [
        for (final line in job.quote) (line.label, Fmt.rs(line.amount)),
        ('Total payable', Fmt.rs(job.quoteTotal)),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    _repo.currentJobId.value = jobId;
    _repo.loadJob(jobId).catchError((_) => job);
  }

  Future<void> approve() async {
    if (job.quoteId == null) {
      AppToast.show('There is no quote waiting for your approval', error: true);
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Approve this quote?',
      message: 'You approve the listed work and amount. Changes later need your approval again.',
      confirmText: 'Approve quote',
      cancelText: 'Review again',
      kind: DialogKind.success,
    );
    if (!ok) return;
    approving.value = true;
    try {
      await _repo.approveQuote(job);
    } on ApiException catch (e) {
      approving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    approving.value = false;
    AppToast.show('Quote approved. ${proName.split(' ').first} can start the work.');
    // Opened from tracking: go back to it. Opened from an alert: replace.
    if (Get.previousRoute == AppRoutes.cTracking) {
      Get.back();
    } else {
      Get.offNamed(AppRoutes.cTracking, arguments: {'jobId': jobId});
    }
  }

  void requestChanges() {
    if (job.quoteId == null) {
      AppToast.show('There is no quote waiting for your approval', error: true);
      return;
    }
    Get.toNamed(AppRoutes.cQuoteChanges, arguments: {'jobId': jobId});
  }
}
