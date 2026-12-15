import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/app_routes.dart';
import '../../../../repository/pro_repository.dart';
import '../../../model/models.dart';

/// P-18 Earnings tab.
class EarningsController extends GetxController {
  EarningsController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  RxInt get balance => _repo.balance;
  RxBool get pending => _repo.payoutPending;
  RxList<EarningTxn> get txns => _repo.txns;
  List<int> get daily => _repo.daily;

  /// Picks an icon for a transaction from the matching job, if there is one.
  IconData iconFor(EarningTxn txn) {
    if (txn.jobTitle.toLowerCase().contains('tap')) return Icons.home_outlined;
    final job = _repo.jobs.firstWhereOrNull((j) => j.title == txn.jobTitle);
    return job?.icon ?? Icons.build_outlined;
  }

  void openTxn(EarningTxn txn) => Get.toNamed(AppRoutes.pTransaction, arguments: {'txnId': txn.id});

  void requestPayout() => Get.toNamed(AppRoutes.pPayoutRequest);
}
