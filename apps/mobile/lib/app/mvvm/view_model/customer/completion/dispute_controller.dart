import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// C-25 Report an issue (dispute).
class DisputeController extends GetxController {
  DisputeController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const reasons = ['Work not completed', 'Quality below expectation', 'Professional did not arrive', 'Price differs from quote'];
  static const maxFiles = 5;

  final reason = 1.obs;
  final details = TextEditingController();
  final photos = <String>[].obs;
  final submitting = false.obs;

  String jobId = '';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
  }

  Future<void> attachEvidence() async {
    if (photos.length >= maxFiles) {
      AppToast.show('You can attach up to $maxFiles files', error: true);
      return;
    }
    final path = await DeviceService.photoFromCameraOrGallery(title: 'Add evidence');
    if (path == null) return;
    photos.add(path);
    AppToast.show('Evidence added (${photos.length} of $maxFiles)');
  }

  void removePhoto(int i) => photos.removeAt(i);

  Future<void> submit() async {
    if (jobId.isEmpty) {
      AppToast.show('Open the job first, then report the issue', error: true);
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Submit this dispute?',
      message: 'Our team will review the job, photos and payment within 24 hours. Payment to the professional stays on hold.',
      confirmText: 'Submit dispute',
      kind: DialogKind.danger,
    );
    if (!ok) return;
    submitting.value = true;
    String code;
    try {
      code = await _repo.openDispute(jobId, reason: reasons[reason.value], details: details.text.trim(), photos: photos);
    } on ApiException catch (e) {
      submitting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    submitting.value = false;
    AppToast.show('Dispute $code submitted');
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
  }

  void cancel() => Get.back();

  @override
  void onClose() {
    details.dispose();
    super.onClose();
  }
}
