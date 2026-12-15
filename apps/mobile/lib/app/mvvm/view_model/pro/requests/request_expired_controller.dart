import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-24 Request Expired.
class RequestExpiredController extends GetxController {
  RequestExpiredController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  Future<void> refreshRequests() async {
    try {
      await _pro.refreshRequests();
      AppToast.show('Requests refreshed');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
    Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 1});
  }

  void backToDashboard() => Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 0});
}
