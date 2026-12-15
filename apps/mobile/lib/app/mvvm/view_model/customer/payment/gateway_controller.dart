import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-55 Pay securely. The online gateway is not live on the backend yet,
/// so card and wallets show its "coming soon" message and cash still works.
class GatewayController extends GetxController {
  GatewayController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final method = 0.obs;
  final redirecting = false.obs;

  CustomerJob get job => _repo.job(jobId);

  int get amountDue => job.paymentAmount ?? job.quoteTotal;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    method.value = args['method'] as int? ?? 0;
  }

  Future<void> continueToGateway() async {
    final cash = method.value == 3;
    if (!cash) {
      redirecting.value = true;
      try {
        await _repo.payOnline(job);
      } on ApiException catch (e) {
        redirecting.value = false;
        AppToast.show(e.message, error: true);
        return;
      }
      redirecting.value = false;
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Pay in cash?',
      message: 'Hand ${Fmt.rs(amountDue)} to the professional after the work.',
      confirmText: 'I will pay cash',
      kind: DialogKind.info,
    );
    if (!ok) return;
    redirecting.value = true;
    PaymentRecord record;
    try {
      record = await _repo.payCash(job);
    } on ApiException catch (e) {
      redirecting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    redirecting.value = false;
    // The job is paid now, so back from the receipt goes to My jobs and not
    // into the payment or review screens again.
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
    Get.toNamed(AppRoutes.cReceipt, arguments: {'receiptNo': record.receiptNo});
  }
}
