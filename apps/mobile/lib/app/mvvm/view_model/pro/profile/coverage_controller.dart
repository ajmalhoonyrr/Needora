import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-41 Service Coverage & Area Editor.
class CoverageController extends GetxController {
  CoverageController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  /// Area names from GET /zones.
  List<String> get areaOptions => [for (final z in _repo.zones) z['name'] as String];

  final radius = 10.0.obs;
  final areas = <String>{}.obs;
  final saving = false.obs;

  /// Circle size on the map preview for the current radius.
  double get mapFactor => 0.2 + radius.value / 25 * 0.5;

  Set<int> get selectedAreas => {
        for (var i = 0; i < areaOptions.length; i++)
          if (areas.contains(areaOptions[i])) i,
      };

  @override
  void onInit() {
    super.onInit();
    radius.value = _repo.radiusKm.value.clamp(1, 25).toDouble();
    areas.addAll(_repo.areas);
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadCatalogue();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void setRadius(double km) => radius.value = km.roundToDouble();

  void toggleArea(int i) {
    final area = areaOptions[i];
    if (areas.contains(area)) {
      areas.remove(area);
    } else {
      areas.add(area);
    }
  }

  Future<void> save() async {
    if (areas.isEmpty) {
      AppToast.show('Pick at least one area you cover', error: true);
      return;
    }
    saving.value = true;
    final oldRadius = _repo.radiusKm.value;
    final oldAreas = _repo.areas.toSet();
    _repo.radiusKm.value = radius.value;
    _repo.areas
      ..clear()
      ..addAll(areas);
    try {
      await _repo.saveAreas();
      // The radius is measured from where the pro is now. If location is
      // refused the picked areas are still saved.
      final pos = await DeviceService.currentPosition();
      if (pos != null) await _repo.updateMe({'base_latitude': pos.latitude, 'base_longitude': pos.longitude});
    } on ApiException catch (e) {
      _repo.radiusKm.value = oldRadius;
      _repo.areas
        ..clear()
        ..addAll(oldAreas);
      AppToast.show(e.message, error: true);
      return;
    } finally {
      saving.value = false;
    }
    Get.back();
    AppToast.show('Coverage saved: ${radius.value.round()} km');
  }
}
