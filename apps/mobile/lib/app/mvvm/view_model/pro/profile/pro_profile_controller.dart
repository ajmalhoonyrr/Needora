import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../account/pro_settings_menu.dart';

/// P-22 Profile, Categories, Skills & Portfolio (tab).
class ProProfileController extends GetxController {
  ProProfileController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  RxString get name => _repo.name;
  RxString get trade => _repo.trade;
  RxString get city => _repo.city;
  RxInt get years => _repo.years;
  RxList<String> get portfolio => _repo.portfolio;
  bool get verified => _repo.approved.value;

  /// All service categories; the pro's own ones are selected.
  List<String> get chips => [for (final c in _repo.catalogue) c['name'] as String];

  Set<int> get selectedChips {
    final all = chips;
    return {for (var i = 0; i < all.length; i++) if (_repo.categories.contains(all[i])) i};
  }

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadCatalogue();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// PUT /pro/me/skills. New categories are checked by the team again.
  Future<void> toggleChip(int i) async {
    final chip = chips[i];
    final set = _repo.categories;
    if (set.contains(chip)) {
      if (set.length == 1) {
        AppToast.show('Keep at least one category', error: true);
        return;
      }
      set.remove(chip);
    } else {
      if (set.length >= 4) {
        AppToast.show('You can offer up to 4 categories', error: true);
        return;
      }
      set.add(chip);
    }
    try {
      await _repo.saveSkills();
      AppToast.show('Categories updated');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      await _repo.loadMe();
    }
  }

  Future<void> addPhoto() async {
    final path = await DeviceService.photoFromCameraOrGallery(title: 'Add to portfolio');
    if (path == null) return;
    try {
      await _repo.addPortfolio(path);
      AppToast.show('Photo added to your portfolio');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> removePhoto(int i) async {
    try {
      await _repo.removePortfolio(i);
      AppToast.show('Photo removed from portfolio');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void openTrust() => Get.toNamed(AppRoutes.pTrust);

  void openMessages() => Get.toNamed(AppRoutes.pMessages);

  void openSettings() => ProSettingsMenu.open();
}
