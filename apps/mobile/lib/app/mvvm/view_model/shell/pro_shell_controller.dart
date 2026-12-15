import 'package:get/get.dart';

import '../../../custom_widgets/dialogs.dart';
import '../../../repository/pro_repository.dart';
import '../../../services/api_client.dart';

import '../pro/dashboard/dashboard_controller.dart';
import '../pro/earnings/earnings_controller.dart';
import '../pro/jobs/pro_jobs_controller.dart';
import '../pro/profile/pro_profile_controller.dart';
import '../pro/requests/requests_controller.dart';

/// Bottom tabs of Needora Pro: 0 Home, 1 Requests, 2 Jobs, 3 Earnings, 4 Profile.
class ProShellController extends GetxController {
  final index = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['tab'] is int) index.value = args['tab'] as int;
    load();
  }

  /// Fills all the tabs from the API. Live events keep them fresh after this.
  Future<void> load() async {
    try {
      await Get.find<ProRepository>().loadAll();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void openTab(int i) => index.value = i;
}

class ProShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProShellController());
    Get.lazyPut(() => ProDashboardController());
    Get.lazyPut(() => JobRequestsController());
    Get.lazyPut(() => ProJobsController());
    Get.lazyPut(() => EarningsController());
    Get.lazyPut(() => ProProfileController());
  }
}
