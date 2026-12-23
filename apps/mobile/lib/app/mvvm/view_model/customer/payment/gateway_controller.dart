import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../../services/live_service.dart';
import '../../../model/models.dart';

/// C-55 Pay securely. Card and wallets are paid on the gateway page in the
/// browser. When the customer comes back we ask the server for the result,
/// coming back alone never counts as paid.
class GatewayController extends GetxController with WidgetsBindingObserver {
  GatewayController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const _channels = ['CARD', 'JAZZCASH', 'EASYPAISA'];

  late final String jobId;
  final method = 0.obs;
  final redirecting = false.obs;

  /// The gateway page was opened and the result is not known yet.
  final waiting = false.obs;
  bool _checking = false;
  StreamSubscription? _live;

  CustomerJob get job => _repo.job(jobId);

  int get amountDue => job.paymentAmount ?? job.quoteTotal;

  RxBool get online => _repo.onlinePayment;
  RxBool get testMode => _repo.testPayment;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    method.value = args['method'] as int? ?? 0;
    WidgetsBinding.instance.addObserver(this);
    _live = Get.find<LiveService>().on('payment.updated').listen((_) => _checkQuietly());
    _repo.loadPaymentOptions().then((_) {
      if (!online.value) method.value = 3;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkQuietly();
  }

  void _checkQuietly() {
    if (waiting.value) checkResult(quiet: true);
  }

  void choose(int i) {
    method.value = i;
    waiting.value = false;
  }

  Future<void> next() async {
    if (method.value == 3) return _payCash();
    if (waiting.value) return checkResult();
    await _openGateway();
  }

  Future<void> _openGateway() async {
    redirecting.value = true;
    try {
      final url = await _repo.startCheckout(job, _channels[method.value]);
      waiting.value = await DeviceService.openLink(url);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      redirecting.value = false;
    }
  }

  Future<void> checkResult({bool quiet = false}) async {
    if (_checking) return;
    _checking = true;
    redirecting.value = !quiet;
    try {
      final (state, record) = await _repo.checkoutState(job);
      if (isClosed) return;
      if (record.settled) {
        _showReceipt(record);
      } else if (state == 'OPEN') {
        if (!quiet) AppToast.show('The payment is not done yet. Finish it on the gateway page.');
      } else {
        waiting.value = false;
        AppToast.show(
          switch (state) {
            'CANCELLED' => 'You cancelled the payment. Try again or pay cash.',
            'EXPIRED' => 'The payment page ran out of time. Please try again.',
            _ => 'The payment did not go through. Try again or pay cash.',
          },
          error: true,
        );
      }
    } on ApiException catch (e) {
      if (!quiet) AppToast.show(e.message, error: true);
    } finally {
      _checking = false;
      redirecting.value = false;
    }
  }

  Future<void> _payCash() async {
    final ok = await AppDialogs.confirm(
      title: 'Pay in cash?',
      message: 'Hand ${Fmt.rs(amountDue)} to the professional after the work.',
      confirmText: 'I will pay cash',
      kind: DialogKind.info,
    );
    if (!ok) return;
    redirecting.value = true;
    try {
      _showReceipt(await _repo.payCash(job));
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      redirecting.value = false;
    }
  }

  // The job is paid now, so back from the receipt goes to My jobs and not
  // into the payment or review screens again.
  void _showReceipt(PaymentRecord record) {
    waiting.value = false;
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
    Get.toNamed(AppRoutes.cReceipt, arguments: {'receiptNo': record.receiptNo});
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _live?.cancel();
    super.onClose();
  }
}
