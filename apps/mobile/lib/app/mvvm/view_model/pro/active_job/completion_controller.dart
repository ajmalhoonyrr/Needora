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

  final submitting = false.obs;

  int get visitFee => _pro.currentVisitFee;

  String get status => _pro.currentStatus;
  Map<String, dynamic>? get payment => _pro.payment;
  /// The customer opened the payment page. Cash is still possible until it is paid.
  bool get payingOnline => payment?['status'] == 'INITIATED';
  bool get paidOnline => payment?['status'] == 'PAID';
  bool get cashDue => payment?['status'] == 'CASH_DUE' || payingOnline;
  bool get waiting => status == 'COMPLETION_REQUESTED';
  bool get closed => status == 'CLOSED' || payment?['status'] == 'CASH_CONFIRMED' || paidOnline;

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

  String get onlineText {
    if (paidOnline) return 'Paid, added to your balance';
    return payingOnline ? 'The customer is on the payment page' : 'The customer can pay in their app';
  }

  void onlineInfo() => AppToast.show('The customer pays from their app. This screen updates by itself.');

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
