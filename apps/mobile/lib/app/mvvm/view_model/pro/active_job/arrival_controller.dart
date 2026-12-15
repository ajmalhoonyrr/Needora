import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../repository/pro_repository.dart';
import '../../../model/models.dart';
import 'job_flow.dart';

/// P-13 Arrival & Diagnosis.
class ArrivalController extends GetxController {
  ArrivalController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  static const issues = ['Worn washer', 'Pipe leak', 'Valve fault', 'Other'];

  final issue = 0.obs;
  final notesCtrl = TextEditingController();
  // Diagnosis photos stay on the phone for now (no API for them yet).
  RxList<String> get photos => _pro.diagnosisPhotos;

  @override
  void onInit() {
    super.onInit();
    if (_pro.stage.value == ProStage.enRoute) _pro.stage.value = ProStage.arrived;
  }

  void setIssue(int i) => issue.value = i;

  Future<void> addPhoto() async {
    final path = await JobFlow.addPhoto(title: 'Add a diagnosis photo');
    if (path != null) photos.add(path);
  }

  void removePhoto(int i) => photos.removeAt(i);

  void openVisitDetail() => Get.toNamed(AppRoutes.pVisitDetail);

  /// What was found goes into the quote as its scope.
  void buildQuote() {
    final notes = notesCtrl.text.trim();
    _pro.diagnosis = notes.isEmpty ? issues[issue.value] : '${issues[issue.value]}. $notes';
    Get.toNamed(AppRoutes.pQuoteBuilder);
  }

  @override
  void onClose() {
    notesCtrl.dispose();
    super.onClose();
  }
}
