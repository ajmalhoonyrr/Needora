import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-34 Payout Request & Batch Status.
class PayoutRequestController extends GetxController {
  PayoutRequestController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  final sending = false.obs;

  RxInt get balance => _repo.balance;
  RxBool get pending => _repo.payoutPending;

  /// "To bank account PK00 ••••" or "To JazzCash •••• 4567".
  String get destination {
    final number = _repo.iban.value.replaceAll(' ', '');
    if (number.isEmpty) return 'No bank or wallet added yet';
    if (_repo.payoutMethod.value == 'Bank account') {
      final start = number.length > 4 ? number.substring(0, 4) : number;
      return 'To bank account $start ••••';
    }
    final end = number.length > 4 ? number.substring(number.length - 4) : number;
    return 'To ${_repo.payoutMethod.value} •••• $end';
  }

  List<TimelineStep> get steps {
    final last = _repo.lastPayout.value;
    final paid = last?['status'] == 'PAID';
    final requested = last != null && last['status'] != 'REJECTED';
    return [
      TimelineStep('Requested', requested ? ProRepository.when(last['created_at']) : 'Not requested yet',
          requested ? StepStatus.done : StepStatus.pending),
      TimelineStep('In weekly batch', 'Friday', pending.value ? StepStatus.current : (paid ? StepStatus.done : StepStatus.pending)),
      TimelineStep('Paid to account', paid ? 'Paid' : '1-2 days', paid ? StepStatus.done : StepStatus.pending),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadEarnings();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> request() async {
    if (balance.value < _repo.minPayout.value) {
      AppToast.show('Minimum payout is ${Fmt.rs(_repo.minPayout.value)}. Cash jobs are already paid to you on site.', error: true);
      return;
    }
    if (_repo.iban.value.isEmpty) {
      AppToast.show('Add your bank or wallet first, then request the payout.');
      await Get.toNamed(AppRoutes.pPayoutMethod);
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Request payout?',
      message: '${Fmt.rs(balance.value)} will be added to the Friday payout batch.',
      confirmText: 'Request payout',
      cancelText: 'Not now',
    );
    if (!ok) return;
    sending.value = true;
    try {
      await _repo.requestPayout();
      AppToast.show('Payout requested. It will go out on Friday.');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      sending.value = false;
    }
  }

  Future<void> cancel() async {
    if (!pending.value) {
      AppToast.show('Nothing to cancel. Request a payout first.');
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Cancel this payout?',
      message: 'The amount goes back to your available balance.',
      confirmText: 'Cancel payout',
      cancelText: 'Keep it',
    );
    if (!ok) return;
    try {
      await _repo.cancelPayout();
      AppToast.show('Payout cancelled');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void changeMethod() => Get.toNamed(AppRoutes.pPayoutMethod);
}
