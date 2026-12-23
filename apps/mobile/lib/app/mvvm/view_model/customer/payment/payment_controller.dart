import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-23 Payment. Cash: the customer marks it as paid and the job closes when
/// the pro confirms it in his app. Card and wallet go on to the gateway screen.
class PaymentController extends GetxController {
  PaymentController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;

  /// 0 card, 1 mobile wallet, 2 cash.
  final method = 2.obs;
  final paying = false.obs;

  CustomerJob get job => _repo.job(jobId);

  RxBool get online => _repo.onlinePayment;

  int get amountDue => job.paymentAmount ?? job.quoteTotal;

  String get proFirst => _repo.pro(job.proId).firstName;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    method.value = args['method'] as int? ?? 2;
    _repo.loadJob(jobId).catchError((_) => job);
    _repo.loadPaymentOptions().then((_) {
      if (!online.value) method.value = 2;
    });
  }

  Future<void> pay() async {
    if (method.value != 2) {
      Get.toNamed(AppRoutes.cGateway, arguments: {'jobId': jobId, 'method': method.value == 0 ? 0 : 1});
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Pay in cash?',
      message: 'Hand ${Fmt.rs(amountDue)} to $proFirst after the work. He will confirm the payment in his app.',
      confirmText: 'I will pay cash',
      kind: DialogKind.info,
    );
    if (!ok) return;
    paying.value = true;
    PaymentRecord record;
    try {
      record = await _repo.payCash(job);
    } on ApiException catch (e) {
      paying.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    paying.value = false;
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
    Get.toNamed(AppRoutes.cReceipt, arguments: {'receiptNo': record.receiptNo});
  }
}
