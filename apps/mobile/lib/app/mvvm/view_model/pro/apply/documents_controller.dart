import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-04 Documents & Portfolio (step 3 of 6).
class DocumentsController extends GetxController {
  DocumentsController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  static const allEquipment = ['Own toolkit', 'Own vehicle', 'Ladder', 'Drill machine'];

  static const maxPortfolio = 6;

  RxBool get cnicUploaded => _pro.cnicUploaded;

  /// Photo picked for each document, keyed by 'cnic' / 'trade' / 'police'.
  final files = <String, String>{}.obs;

  /// Name of the document being uploaded right now, to show a spinner on its row.
  final uploading = ''.obs;

  RxBool get tradeCertificate => _pro.tradeCertificateUploaded;
  RxBool get policeClearance => _pro.policeClearanceUploaded;
  RxList<String> get portfolio => _pro.portfolio;

  Set<int> get selectedEquipment =>
      {for (var i = 0; i < allEquipment.length; i++) if (_pro.equipment.contains(allEquipment[i])) i};

  void toggleEquipment(int i) {
    final item = allEquipment[i];
    if (_pro.equipment.contains(item)) {
      _pro.equipment.remove(item);
    } else {
      _pro.equipment.add(item);
    }
  }

  Future<void> upload(String doc) async {
    if (uploading.value.isNotEmpty) return;
    final done = switch (doc) {
      'cnic' => cnicUploaded.value,
      'trade' => tradeCertificate.value,
      _ => policeClearance.value,
    };
    if (done) {
      AppToast.show('This document is already uploaded');
      return;
    }
    // CNIC needs both sides, the others are one photo.
    final front = await DeviceService.photoFromCameraOrGallery(
        title: doc == 'cnic' ? 'CNIC front side' : 'Upload ${docName(doc)}');
    if (front == null) return;
    String? back;
    if (doc == 'cnic') {
      back = await DeviceService.photoFromCameraOrGallery(title: 'CNIC back side');
      if (back == null) return;
    }
    uploading.value = doc;
    try {
      switch (doc) {
        case 'cnic':
          await _pro.uploadDocument('CNIC_FRONT', front);
          await _pro.uploadDocument('CNIC_BACK', back!);
          cnicUploaded.value = true;
        case 'trade':
          await _pro.uploadDocument('CERTIFICATE', front);
          tradeCertificate.value = true;
        default:
          await _pro.uploadDocument('POLICE_CERTIFICATE', front);
          policeClearance.value = true;
      }
      files[doc] = front;
      AppToast.show('${docName(doc)} uploaded for review');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      uploading.value = '';
    }
  }

  static String docName(String doc) => switch (doc) {
        'cnic' => 'CNIC',
        'trade' => 'Trade certificate',
        _ => 'Police clearance',
      };

  final addingPhoto = false.obs;

  Future<void> addPhoto() async {
    if (addingPhoto.value) return;
    final picked = await DeviceService.pickPhotos(limit: maxPortfolio - portfolio.length);
    addingPhoto.value = true;
    try {
      for (final path in picked) {
        await _pro.addPortfolio(path);
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      addingPhoto.value = false;
    }
  }

  Future<void> removePhoto(int i) async {
    try {
      await _pro.removePortfolio(i);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void saveAndContinue() {
    if (!cnicUploaded.value) {
      AppToast.show('Upload your CNIC to continue', error: true);
      return;
    }
    if (portfolio.isEmpty) {
      AppToast.show('Add at least one portfolio photo', error: true);
      return;
    }
    Get.toNamed(AppRoutes.pArea);
  }
}
