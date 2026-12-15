import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// C-37 Add or edit an address.
class AddressEditController extends GetxController {
  AddressEditController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  Address? _editing;

  final label = TextEditingController();
  final line = TextEditingController();
  final area = TextEditingController();
  final isDefault = false.obs;

  final labelError = RxnString();
  final lineError = RxnString();
  final areaError = RxnString();
  final saving = false.obs;
  final locating = false.obs;

  bool get isEdit => _editing != null;

  /// Reads GPS and fills house/street and area from the phone's address.
  Future<void> useCurrentLocation() async {
    locating.value = true;
    final text = await DeviceService.currentAddress();
    locating.value = false;
    if (text == null) return;
    final parts = text.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (parts.length > 1) {
      line.text = parts.first;
      area.text = parts.skip(1).join(', ');
    } else {
      area.text = text;
    }
    lineError.value = null;
    areaError.value = null;
    AppToast.show('Address filled from your location');
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final id = args['addressId'] as String?;
    if (id != null) {
      _editing = _repo.addresses.firstWhereOrNull((a) => a.id == id);
    }
    final a = _editing;
    if (a != null) {
      label.text = a.label;
      line.text = a.line;
      area.text = a.area;
      isDefault.value = a.isDefault;
    } else {
      isDefault.value = _repo.addresses.isEmpty;
    }
  }

  bool _validate() {
    labelError.value = Validators.required(label.text, 'Label');
    lineError.value = Validators.required(line.text, 'House and street');
    areaError.value = Validators.required(area.text, 'Area and city');
    return labelError.value == null && lineError.value == null && areaError.value == null;
  }

  void onDefaultChanged(bool v) {
    // There must always be one default address.
    if (!v && (_editing?.isDefault ?? false)) {
      AppToast.show('Choose another address as default first', error: true);
      return;
    }
    isDefault.value = v;
  }

  Future<void> save() async {
    if (!_validate()) return;
    saving.value = true;
    try {
      await _repo.saveAddress(Address(
        id: _editing?.id ?? '',
        label: label.text.trim(),
        line: line.text.trim(),
        area: area.text.trim(),
        city: _editing?.city ?? Get.find<SessionRepository>().customerCity.value,
        isDefault: isDefault.value,
      ));
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    saving.value = false;
    Get.back();
    AppToast.show(isEdit ? 'Address updated' : 'Address saved');
  }

  /// DELETE /addresses/{id}, the backend picks a new default if needed.
  Future<void> delete() async {
    final a = _editing;
    if (a == null) return;
    final ok = await AppDialogs.confirm(
      title: 'Remove this address?',
      message: 'Old jobs keep their own copy of the address.',
      confirmText: 'Remove',
      kind: DialogKind.danger,
    );
    if (!ok) return;
    try {
      await _repo.deleteAddress(a);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    Get.back();
    AppToast.show('Address removed');
  }

  @override
  void onClose() {
    label.dispose();
    line.dispose();
    area.dispose();
    super.onClose();
  }
}
