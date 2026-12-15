import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-16 Complete & Collect.
/// 1. IN_PROGRESS: send the completion request with the evidence photos.
/// 2. COMPLETION_REQUESTED: wait, the customer confirms in their app (live update).
/// 3. COMPLETED with cash due: confirm the cash was received, the job closes.
class CompletionController extends GetxController {
  CompletionController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  /// 0 cash received, 1 paid online (online payment is not ready yet).
  final method = 0.obs;
  final submitting = false.obs;

  int get visitFee => _pro.currentVisitFee;

  String get status => _pro.currentStatus;
  Map<String, dynamic>? get payment => _pro.payment;
  bool get cashDue => payment?['status'] == 'CASH_DUE';
  bool get waiting => status == 'COMPLETION_REQUESTED';
  bool get closed => status == 'CLOSED' || payment?['status'] == 'CASH_CONFIRMED';

  String get buttonLabel {
    if (cashDue) return 'Confirm cash received';
    if (waiting) return 'Waiting for customer';
    if (closed) return 'Job closed';
    return 'Submit completion';
  }

  List<(String, String)> get rows {
    final p = payment;
    if (p != null) {
      return [
        ('Customer pays', Fmt.rs(p['amount'] as int)),
        ('Needora fee', '- ${Fmt.rs((p['platform_fee'] ?? 0) as int)}'),
        ('Your earning', Fmt.rs((p['pro_earning'] ?? 0) as int)),
      ];
    }
    return [
      ('Approved quote', Fmt.rs(_pro.quoteTotal)),
      ('Needora fee', 'After customer confirms'),
      ('Your earning', 'After customer confirms'),
    ];
  }

  void setMethod(int i) {
    if (i == 1) {
      AppToast.show('Online payment is coming soon. Collect cash for now.');
      return;
    }
    method.value = 0;
  }

  Future<void> submit() async {
    if (submitting.value || waiting || closed) return;
    submitting.value = true;
    try {
      if (cashDue) {
        final paymentId = payment!['id'] as String;
        await _pro.confirmCash(paymentId);
        AppToast.show('Cash confirmed. The job is closed.');
        Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 3});
        Get.toNamed(AppRoutes.pTransaction, arguments: {'txnId': paymentId});
      } else {
        await _pro.requestCompletion();
        AppToast.show('Sent to the customer to confirm the work.');
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      submitting.value = false;
    }
  }
}
