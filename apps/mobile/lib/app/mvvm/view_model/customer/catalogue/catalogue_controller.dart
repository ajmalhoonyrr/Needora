import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';
import 'category_router.dart';

/// C-32 Service Catalogue & Search. Used as the Browse tab (tag 'tab') and
/// as a pushed screen with a back button.
class CatalogueController extends GetxController {
  CatalogueController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  final searchController = TextEditingController();
  final query = ''.obs;
  final filter = 0.obs;

  static const filters = ['All', 'Active', 'Fixed price', 'Coming soon'];

  List<ServiceCategory> get visible {
    final q = query.value.trim().toLowerCase();
    return _repo.categories.where((c) {
      if (q.isNotEmpty && !c.name.toLowerCase().contains(q)) return false;
      switch (filter.value) {
        case 1:
          return c.available;
        case 2:
          return c.directBooking;
        case 3:
          return !c.available;
        default:
          return true;
      }
    }).toList();
  }

  String subtitleFor(ServiceCategory c) {
    if (!c.available) return 'Coming soon';
    if (c.prosNearby != null) return '${c.prosNearby} pros nearby';
    return c.visitFee > 0 ? 'Visit fee ${Fmt.rs(c.visitFee)}' : 'No visit fee';
  }

  /// Opens the filter sheet. Returns true when a filter was applied or reset.
  Future<bool> pickFilter() async {
    final picked = await AppSheets.choose(
      title: 'Filter',
      subtitle: 'Narrow the list by status and type.',
      options: filters,
      initial: filter.value,
      actionText: 'Apply filters',
      secondaryText: 'Reset',
      secondaryResult: 0,
    );
    if (picked == null) return false;
    filter.value = picked;
    return true;
  }

  void clearSearch() {
    searchController.clear();
    query.value = '';
  }

  void open(ServiceCategory category) => CategoryRouter.open(category);

  void describeToAi() => CategoryRouter.startReport();

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
