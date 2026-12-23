import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-22 Review the work.
class CompletionController extends GetxController {
  CompletionController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final confirming = false.obs;

  CustomerJob get job => _repo.job(jobId);

  String get proFirst => _repo.pro(job.proId).firstName;

  /// Photos from the job (problem photos and the pro's completion photos).
  List<(String, String)> get photos => [
        for (var i = 0; i < job.photos.length && i < 3; i++) (job.photos[i], 'Photo ${i + 1}'),
      ];

  /// Time between "work started" and "marked complete".
  String get duration {
    final start = job.eventTimes['work_started'];
    final end = job.eventTimes['completion_requested'];
    if (start == null || end == null) return '-';
    final minutes = end.difference(start).inMinutes;
    if (minutes < 1) return 'Under 1 min';
    if (minutes < 60) return '$minutes min';
    return '${minutes ~/ 60} h ${minutes % 60} min';
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    _repo.currentJobId.value = jobId;
    _repo.loadJob(jobId).catchError((_) => job);
  }

  void openPhoto(int i) {
    Get.toNamed(AppRoutes.cAttachment, arguments: {
      'image': photos[i].$1,
      'sender': _repo.pro(job.proId).name,
      'time': job.completedOn ?? '',
      'name': 'job-photo-${i + 1}.jpg',
    });
  }

  /// Confirms the work, then asks how the customer wants to pay.
  Future<void> confirmCompletion() async {
    if (job.status == JobStatus.workDone) {
      confirming.value = true;
      try {
        await _repo.confirmCompletion(job);
      } on ApiException catch (e) {
        confirming.value = false;
        AppToast.show(e.message, error: true);
        return;
      }
      confirming.value = false;
    }

    await _repo.loadPaymentOptions();
    if (!_repo.onlinePayment.value) {
      Get.toNamed(AppRoutes.cPayment, arguments: {'jobId': jobId, 'method': 2});
      return;
    }
    final method = await AppSheets.choose(
      title: 'How will you pay?',
      subtitle: 'Pay online now or give cash to the professional.',
      options: const ['Card or mobile wallet', 'Cash on completion'],
      initial: 1,
      actionText: 'Continue',
    );
    if (method == null) return;
    Get.toNamed(AppRoutes.cPayment, arguments: {'jobId': jobId, 'method': method == 0 ? 0 : 2});
  }

  void reportIssue() => Get.toNamed(AppRoutes.cDispute, arguments: {'jobId': jobId});
}
