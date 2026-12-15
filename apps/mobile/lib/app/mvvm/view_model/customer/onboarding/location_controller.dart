import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

enum LocationChoice { none, current, manual }

/// C-06 Location Setup.
class LocationController extends GetxController {
  LocationController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  final choice = LocationChoice.none.obs;
  final submitted = false.obs;

  final labelController = TextEditingController(text: 'Home');
  final lineController = TextEditingController();
  final areaController = TextEditingController();

  final label = 'Home'.obs;
  final line = ''.obs;
  final area = ''.obs;

  /// Address text read from GPS, e.g. "Block 7, Farid Town, Sahiwal".
  final detected = RxnString();
  final locating = false.obs;
  final saving = false.obs;

  String get detectedArea {
    if (locating.value) return 'Finding your location...';
    return detected.value ?? 'Tap to detect with GPS';
  }

  /// Reads the real GPS position. The phone shows its own permission prompt.
  Future<void> useCurrent() async {
    if (locating.value) return;
    if (detected.value != null) {
      choice.value = LocationChoice.current;
      return;
    }
    locating.value = true;
    final address = await DeviceService.currentAddress();
    if (isClosed) return;
    locating.value = false;
    if (address == null) {
      // DeviceService already told the user why, typing it in still works
      choice.value = LocationChoice.manual;
      return;
    }
    detected.value = address;
    choice.value = LocationChoice.current;
  }

  void explainDisabled() {
    if (canConfirm) return;
    AppToast.show(locating.value ? 'Still finding your location...' : 'Choose current location or enter the address');
  }

  void useManual() => choice.value = LocationChoice.manual;

  String? get labelError => submitted.value ? Validators.required(label.value, 'Label') : null;
  String? get lineError => submitted.value ? Validators.required(line.value, 'House and street') : null;
  String? get areaError => submitted.value ? Validators.required(area.value, 'Area') : null;

  bool get canConfirm => choice.value != LocationChoice.none && !locating.value;

  Future<void> confirm() async {
    submitted.value = true;
    if (labelError != null || saving.value) return;
    final manual = choice.value == LocationChoice.manual;
    if (manual && (lineError != null || areaError != null)) return;

    final city = Get.find<SessionRepository>().customerCity.value;
    Address address;
    if (manual) {
      address = Address(
        id: '',
        label: label.value.trim(),
        line: line.value.trim(),
        area: area.value.trim(),
        city: city,
        isDefault: true,
      );
    } else {
      // save what GPS found as the new default address
      final parts = detected.value!.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
      final area = parts.length > 2 ? parts.sublist(parts.length - 2).join(', ') : detected.value!;
      final line = parts.length > 2 ? parts.sublist(0, parts.length - 2).join(', ') : detected.value!;
      address = Address(id: '', label: label.value.trim(), line: line, area: area, city: city, isDefault: true);
    }
    saving.value = true;
    try {
      await _repo.saveAddress(address);
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    saving.value = false;
    Get.toNamed(AppRoutes.cConsent);
  }

  @override
  void onClose() {
    labelController.dispose();
    lineController.dispose();
    areaController.dispose();
    super.onClose();
  }
}
