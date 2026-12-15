import 'package:get/get.dart';

import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';
import '../catalogue/category_router.dart';

/// C-27 Job record (read-only history of one job).
class JobRecordController extends GetxController {
  JobRecordController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final downloading = false.obs;

  CustomerJob get job => _repo.job(jobId);
  Professional get pro => _repo.pro(job.proId);

  bool get cancelled => job.status == JobStatus.cancelled;

  String get subtitle {
    if (cancelled) return 'Cancelled request';
    if (job.isDisputed) return 'Dispute ${job.disputeCode ?? ''} under review';
    return 'Completed on ${job.completedOn ?? job.when}';
  }

  List<(String, String)> get rows => [
        ('Job ID', job.code),
        ('Visit date', job.completedOn ?? job.when),
        ('Payment', job.payMethod ?? '-'),
        ('Total paid', job.paid == null ? '-' : Fmt.rs(job.paid!)),
      ];

  /// Photos saved with the job on the backend.
  List<(String, String)> get photos => [
        for (var i = 0; i < job.photos.length && i < 2; i++) (job.photos[i], i == 0 ? 'Before' : 'After'),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final id = args['jobId'] as String?;
    jobId = id ?? _repo.jobs.firstWhereOrNull((j) => j.status == JobStatus.completed)?.id ?? '';
    if (jobId.isNotEmpty) _repo.loadJob(jobId).catchError((_) => job);
  }

  Future<void> downloadReceipt() async {
    if (job.paid == null) {
      AppToast.show('There is no receipt for this job', error: true);
      return;
    }
    downloading.value = true;
    final path = await DeviceService.openPdf(
      fileName: 'needora_job_${job.code}',
      title: 'Job receipt',
      subtitle: '${job.title} with ${pro.name}',
      rows: [('Job', job.title), ('Professional', pro.name), ...rows],
      footer: 'Needora, Sahiwal. Keep this receipt for warranty and disputes.',
    );
    downloading.value = false;
    if (path != null) AppToast.show('Receipt saved on your phone');
  }

  /// Opens the same category the usual way (booking, scope or AI report).
  void bookAgain() => CategoryRouter.open(_repo.category(job.categoryId));
}
