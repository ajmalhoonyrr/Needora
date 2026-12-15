import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../active_job/job_flow.dart';

/// P-32 Dispute Response. The customer opened a dispute and the
/// professional has 48 hours to answer. Arguments: {'jobId'}
class DisputeController extends GetxController {
  DisputeController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final responseCtrl = TextEditingController();
  final responseError = RxnString();
  final photos = <String>[].obs;
  final sending = false.obs;
  final hoursLeft = 48.obs;
  final dispute = Rxn<Map<String, dynamic>>();

  DateTime? _deadline;
  Timer? _timer;

  List<(String, String)> get rows => [
        ('Job', (dispute.value?['job_title'] ?? '-') as String),
        ('Customer claim', (dispute.value?['reason'] ?? '-') as String),
        ('Time left', '${hoursLeft.value} h'),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final jobId = (args['jobId'] ?? args['job_id'] ?? _pro.currentJobId) as String;
    _load(jobId);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _updateHours());
  }

  Future<void> _load(String jobId) async {
    try {
      final d = await _pro.loadDispute(jobId);
      if (d == null) {
        AppToast.show('There is no dispute on this job.');
        Get.back();
        return;
      }
      dispute.value = d;
      final opened = ProRepository.date(d['created_at']);
      _deadline = opened?.add(const Duration(hours: 48));
      _updateHours();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void _updateHours() {
    if (_deadline == null) return;
    hoursLeft.value = _deadline!.difference(DateTime.now()).inHours.clamp(0, 48);
  }

  Future<void> uploadEvidence() async {
    if (photos.length >= 4) {
      AppToast.show('You can attach up to 4 photos', error: true);
      return;
    }
    final path = await JobFlow.addPhoto(title: 'Upload evidence');
    if (path == null) return;
    photos.add(path);
    AppToast.show('Evidence added');
  }

  void removePhoto(int i) => photos.removeAt(i);

  Future<void> submit() async {
    final text = responseCtrl.text.trim();
    if (text.length < 10) {
      responseError.value = 'Explain what happened (at least 10 characters)';
      return;
    }
    final id = dispute.value?['id'] as String?;
    if (id == null) return;
    sending.value = true;
    try {
      await _pro.answerDispute(id, text, photos);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      sending.value = false;
    }
    Get.back();
    AppToast.show('Response sent. Needora will review both sides.');
  }

  @override
  void onClose() {
    _timer?.cancel();
    responseCtrl.dispose();
    super.onClose();
  }
}
