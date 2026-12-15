import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-05 Service Area (step 4 of 6).
class ServiceAreaController extends GetxController {
  ServiceAreaController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  /// Area names from GET /zones.
  List<String> get allAreas => [for (final z in _pro.zones) z['name'] as String];
  static const modes = ['Bike', 'Car'];

  RxDouble get radius => _pro.radiusKm;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _pro.loadCatalogue();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Set<int> get selectedAreas => {for (var i = 0; i < allAreas.length; i++) if (_pro.areas.contains(allAreas[i])) i};

  int get modeIndex => modes.indexOf(_pro.travelMode.value).clamp(0, 1);

  void setRadius(double km) => radius.value = km.roundToDouble();

  void toggleArea(int i) {
    final area = allAreas[i];
    if (_pro.areas.contains(area)) {
      _pro.areas.remove(area);
    } else {
      _pro.areas.add(area);
    }
  }

  void setMode(int i) => _pro.travelMode.value = modes[i];

  void saveAndContinue() {
    if (_pro.areas.isEmpty) {
      AppToast.show('Pick at least one preferred area', error: true);
      return;
    }
    Get.toNamed(AppRoutes.pPricing);
  }
}
