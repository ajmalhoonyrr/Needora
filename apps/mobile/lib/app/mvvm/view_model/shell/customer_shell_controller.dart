import 'package:get/get.dart';

import '../../../custom_widgets/dialogs.dart';
import '../../../repository/customer_repository.dart';

import '../customer/catalogue/catalogue_controller.dart';
import '../customer/home/home_controller.dart';
import '../customer/jobs/my_jobs_controller.dart';
import '../customer/notifications/notifications_controller.dart';
import '../customer/profile/profile_controller.dart';

/// Holds the selected bottom tab of the customer app.
/// Tabs: 0 Home, 1 Browse, 2 Jobs, 3 Alerts, 4 Profile.
class CustomerShellController extends GetxController {
  final index = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['tab'] is int) index.value = args['tab'] as int;
    refreshData();
  }

  /// Loads jobs, alerts, addresses and payments for all the tabs.
  Future<void> refreshData() async {
    try {
      await Get.find<CustomerRepository>().loadAll();
    } catch (e) {
      AppToast.show('$e', error: true);
    }
  }

  void openTab(int i) => index.value = i;
}

class CustomerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CustomerShellController());
    Get.lazyPut(() => CustomerHomeController());
    Get.lazyPut(() => CatalogueController(), tag: 'tab');
    Get.lazyPut(() => MyJobsController());
    Get.lazyPut(() => NotificationsController());
    Get.lazyPut(() => CustomerProfileController());
  }
}
