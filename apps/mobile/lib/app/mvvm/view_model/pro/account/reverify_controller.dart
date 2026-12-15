import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-40 Reverification & Document Resubmission.
class ReverifyController extends GetxController {
  ReverifyController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  final reply = TextEditingController();
  final replyError = RxnString();
  final uploading = false.obs;
  final sending = false.obs;

  RxBool get certificateUploaded => _repo.tradeCertificateUploaded;

  /// Note from the verification team, if they asked for something.
  String? get reason => _repo.reviewReason.value;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadMe();
      await _repo.loadStatus();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// "Verified", "In review" ... for a document type from GET /pro/me.
  String docStatus(String type) {
    final docs = List<Map>.from(_repo.me.value?['documents'] as List? ?? const []);
    final doc = docs.firstWhereOrNull((d) => d['document_type'] == type);
    return switch (doc?['review_status']) {
      null => 'Not uploaded',
      'APPROVED' => 'Verified',
      'REJECTED' => 'Rejected · upload again',
      _ => 'In review',
    };
  }

  /// Uploads what is missing first, otherwise a new trade certificate.
  /// If the team had sent the application back, it is submitted again.
  Future<void> uploadReplacement() async {
    if (uploading.value) return;
    final missing = _repo.missingDocs.isNotEmpty ? _repo.missingDocs.first : 'CERTIFICATE';
    final title = switch (missing) {
      'CNIC_FRONT' => 'CNIC front side',
      'CNIC_BACK' => 'CNIC back side',
      'SELFIE' => 'Take a selfie',
      _ => 'Photo of your new certificate',
    };
    final path = missing == 'SELFIE'
        ? await DeviceService.takePhoto(front: true)
        : await DeviceService.photoFromCameraOrGallery(title: title);
    if (path == null) return;
    uploading.value = true;
    try {
      await _repo.uploadDocument(missing, path);
      await _repo.loadStatus();
      final status = _repo.verification.value;
      if (_repo.missingDocs.isEmpty && (status == 'NEEDS_INFO' || status == 'REJECTED' || status == 'DRAFT')) {
        await _repo.submitApplication();
      }
      await _repo.loadMe();
      AppToast.show('Document uploaded for review');
      if (_repo.missingDocs.isEmpty) Get.back();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      uploading.value = false;
    }
  }

  /// The reply goes to the team as a support ticket.
  Future<void> answerQuery() async {
    replyError.value = Validators.required(reply.text, 'Reply');
    if (replyError.value != null) return;
    sending.value = true;
    try {
      await _repo.sendTicket('Verification', 'Reply to verification query', reply.text.trim());
      reply.clear();
      AppToast.show('Reply sent to the verification officer');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      sending.value = false;
    }
  }

  @override
  void onClose() {
    reply.dispose();
    super.onClose();
  }
}
