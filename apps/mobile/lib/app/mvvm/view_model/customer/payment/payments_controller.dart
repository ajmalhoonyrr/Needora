import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-43 Payments (history of receipts from GET /payments).
class PaymentsController extends GetxController {
  PaymentsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  RxList<PaymentRecord> get payments => _repo.payments;

  int get total => payments.fold(0, (sum, p) => sum + p.amount);

  @override
  void onInit() {
    super.onInit();
    _repo.loadPayments().catchError((_) {});
  }

  void open(PaymentRecord p) => Get.toNamed(AppRoutes.cReceipt, arguments: {'receiptNo': p.receiptNo});
}
