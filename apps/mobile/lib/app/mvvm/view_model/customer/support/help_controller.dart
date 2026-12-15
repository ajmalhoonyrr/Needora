import 'package:get/get.dart';

import '../../../../config/app_routes.dart';

/// C-31 Help and support.
class HelpController extends GetxController {
  void search() => Get.toNamed(AppRoutes.cHelpCentre);

  void openTopic(String topic) => Get.toNamed(AppRoutes.cHelpCentre, arguments: {'topic': topic});

  void createTicket() => Get.toNamed(AppRoutes.cNewTicket);
}
