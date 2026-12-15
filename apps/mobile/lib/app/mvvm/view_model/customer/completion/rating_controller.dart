import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-24 Rate your experience.
class RatingController extends GetxController {
  RatingController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const tags = ['On time', 'Professional', 'Clean work', 'Fair price', 'Friendly'];
  static const _labels = ['Tap a star to rate', 'Poor', 'Fair', 'Good', 'Very good', 'Excellent service'];

  late final CustomerJob job;
  late final Professional pro;

  final stars = 0.obs;
  final selectedTags = <int>{}.obs;
  final review = TextEditingController();
  final submitting = false.obs;

  String get label => _labels[stars.value];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final id = args['jobId'] as String?;
    if (id != null) {
      job = _repo.job(id);
    } else {
      // Opened from a notification: rate the latest completed job not rated yet.
      job = _repo.jobs.firstWhere(
        (j) => j.status == JobStatus.completed && j.rating == null,
        orElse: () => _repo.currentJob,
      );
    }
    pro = _repo.pro(job.proId);
  }

  void toggleTag(int i) {
    if (selectedTags.contains(i)) {
      selectedTags.remove(i);
    } else {
      selectedTags.add(i);
    }
  }

  Future<void> submit() async {
    if (stars.value == 0) {
      AppToast.show('Please choose a star rating first', error: true);
      return;
    }
    submitting.value = true;
    try {
      await _repo.rateJob(
        job,
        stars.value,
        text: review.text.trim(),
        tags: [for (final i in selectedTags) tags[i]],
      );
    } on ApiException catch (e) {
      submitting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    submitting.value = false;
    AppToast.show('Thanks for rating ${pro.firstName}');
    Get.offNamed(AppRoutes.cJobRecord, arguments: {'jobId': job.id});
  }

  void skip() => Get.offAllNamed(AppRoutes.cShell);

  @override
  void onClose() {
    review.dispose();
    super.onClose();
  }
}
