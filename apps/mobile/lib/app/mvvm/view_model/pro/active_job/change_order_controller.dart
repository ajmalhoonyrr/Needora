import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import 'job_flow.dart';

/// P-29 Change Order.
class ChangeOrderController extends GetxController {
  ChangeOrderController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final workCtrl = TextEditingController();
  final costCtrl = TextEditingController();
  final workError = RxnString();
  final costError = RxnString();
  final photos = <String>[].obs; // kept on the phone, shown to the customer in chat if needed
  final sending = false.obs;

  Future<void> addPhoto() async {
    final path = await JobFlow.addPhoto(title: 'Add evidence');
    if (path != null) photos.add(path);
  }

  void removePhoto(int i) => photos.removeAt(i);

  Future<void> send() async {
    workError.value = Validators.required(workCtrl.text, 'Additional work');
    costError.value = Validators.amount(costCtrl.text);
    if (workError.value != null || costError.value != null) return;
    if (photos.isEmpty) {
      AppToast.show('Add a photo as evidence', error: true);
      return;
    }
    sending.value = true;
    try {
      // Sent as a new quote version; work waits until the customer approves it.
      await _pro.sendChangeOrder(workCtrl.text.trim(), Validators.parseAmount(costCtrl.text));
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      sending.value = false;
    }
    Get.back();
    AppToast.show('Sent to customer for approval');
  }

  @override
  void onClose() {
    workCtrl.dispose();
    costCtrl.dispose();
    super.onClose();
  }
}
