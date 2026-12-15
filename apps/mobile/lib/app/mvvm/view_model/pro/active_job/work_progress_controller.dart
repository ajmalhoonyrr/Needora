import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import 'job_flow.dart';

/// P-15 Work in Progress.
class WorkProgressController extends GetxController {
  WorkProgressController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final seconds = 0.obs;
  final noteCtrl = TextEditingController();
  Timer? _timer;

  RxList<String> get evidence => _pro.evidence;

  String get timer => Fmt.timer(seconds.value);

  String get caption => 'Quote approved · ${Fmt.rs(_pro.quoteTotal)}';

  @override
  void onInit() {
    super.onInit();
    noteCtrl.text = _pro.workNote;
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    // The job can finish (P-16) while this screen is still in the stack.
    final start = ProRepository.date(_pro.booking?['started_at']);
    if (start != null) seconds.value = DateTime.now().difference(start).inSeconds;
  }

  Future<void> addPhoto() async {
    final path = await JobFlow.addPhoto(title: 'Add work evidence');
    if (path != null) evidence.add(path);
  }

  void removePhoto(int i) => evidence.removeAt(i);

  void markComplete() {
    if (evidence.isEmpty) {
      AppToast.show('Add at least one photo of the finished work', error: true);
      return;
    }
    _pro.workNote = noteCtrl.text.trim();
    Get.toNamed(AppRoutes.pCompletion);
  }

  void changeOrder() => Get.toNamed(AppRoutes.pChangeOrder);

  @override
  void onClose() {
    _timer?.cancel();
    noteCtrl.dispose();
    super.onClose();
  }
}
