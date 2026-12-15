import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-28 Saved professionals.
class SavedProsController extends GetxController {
  SavedProsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  List<Professional> get saved => _repo.pros.where((p) => _repo.savedProIds.contains(p.id)).toList();

  void open(Professional pro) => Get.toNamed(AppRoutes.cProProfile, arguments: {'proId': pro.id});

  @override
  void onInit() {
    super.onInit();
    // fresh list from the server, errors keep what we already have
    _repo.loadSaved().catchError((_) {});
  }

  Future<void> unsave(Professional pro) async {
    try {
      await _repo.toggleSaved(pro.id);
      AppToast.show('${pro.name} removed from saved');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }
}
