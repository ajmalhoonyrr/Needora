import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-25 Decline Request.
class DeclineController extends GetxController {
  DeclineController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  JobRequest? request;

  static const reasonNames = ['Too far away', 'Not my skill', 'Busy right now', 'Other'];
  final reason = 0.obs;
  final submitting = false.obs;
  final noteCtrl = TextEditingController();
  final noteError = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    request = _pro.requests.firstWhereOrNull((r) => r.id == args['requestId']);
  }

  void setReason(int i) {
    reason.value = i;
    noteError.value = null;
  }

  Future<void> submit() async {
    // "Other" needs a short note so operations know why.
    if (reason.value == 3 && noteCtrl.text.trim().isEmpty) {
      noteError.value = 'Add a short note for "Other"';
      return;
    }
    if (request == null) {
      Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 1});
      return;
    }
    final note = noteCtrl.text.trim();
    final text = note.isEmpty ? reasonNames[reason.value] : '${reasonNames[reason.value]}: $note';
    submitting.value = true;
    try {
      await _pro.declineRequest(request!, text);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      submitting.value = false;
    }
    Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 1});
    AppToast.show('Request declined');
  }

  void keep() => Get.back();

  @override
  void onClose() {
    noteCtrl.dispose();
    super.onClose();
  }
}
