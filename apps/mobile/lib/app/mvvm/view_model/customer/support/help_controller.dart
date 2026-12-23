import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';

/// C-31 Help and support.
class HelpController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    Get.find<CustomerRepository>().loadTickets().catchError((_) {});
  }

  void search() => Get.toNamed(AppRoutes.cHelpCentre);

  void openTopic(String topic) => Get.toNamed(AppRoutes.cHelpCentre, arguments: {'topic': topic});

  void createTicket() => Get.toNamed(AppRoutes.cNewTicket);
}
