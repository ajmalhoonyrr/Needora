import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import 'category_router.dart';

/// C-35 Schedule Inspection. Creates the job, then the customer picks a pro.
class InspectionController extends GetxController {
  InspectionController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  final slots = CategoryRouter.upcoming(['Today, 5 PM', 'Tomorrow, 10 AM', 'Tomorrow, 3 PM', 'Sat, 11 AM']);

  late final ServiceCategory category;
  late final String scope;

  late final slot = slots.indexOf('Tomorrow, 10 AM').obs;
  final confirming = false.obs;

  int get visitFee => category.visitFee;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    category = _repo.category(args['categoryId'] as String? ?? 'electrical');
    scope = args['scope'] as String? ?? '${category.name} site inspection';
  }

  Future<void> confirm() async {
    confirming.value = true;
    try {
      final job = await _repo.createJob(
        title: '${category.name} site inspection',
        categoryId: category.id,
        description: scope,
        when: CategoryRouter.timeFor(slots[slot.value]),
      );
      _repo.startDraft();
      CategoryRouter.useCategory(_repo.draft, category);
      _repo.draft.jobId = job.id;
      confirming.value = false;
      Get.toNamed(AppRoutes.cMatches, arguments: {'jobId': job.id});
    } on ApiException catch (e) {
      confirming.value = false;
      AppToast.show(e.message, error: true);
    }
  }
}
