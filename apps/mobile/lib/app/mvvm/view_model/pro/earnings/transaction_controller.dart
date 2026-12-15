import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// P-35 Earnings transaction detail. Arguments: {'txnId': ...}
class TransactionController extends GetxController {
  TransactionController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  final current = Rxn<EarningTxn>();
  EarningTxn get txn => current.value!;
  final downloading = false.obs;

  bool get isCash => txn.method == 'Cash';

  List<(String, String)> get rows => [
        ('Job', txn.jobTitle),
        ('Customer paid', Fmt.rs(txn.customerPaid)),
        ('Needora fee', '- ${Fmt.rs(txn.fee)}'),
        ('Your earning', Fmt.rs(txn.earning)),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final id = (args['txnId'] ?? '') as String;
    current.value = _repo.txns.firstWhereOrNull((t) => t.id == id);
    _load(id);
  }

  /// GET /pro/transactions/{id} for the latest status.
  Future<void> _load(String id) async {
    if (id.isEmpty) return;
    try {
      current.value = await _repo.loadTxn(id);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      if (current.value == null) Get.back();
    }
  }

  void openJob() => Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 2});

  Future<void> downloadStatement() async {
    downloading.value = true;
    final path = await DeviceService.openPdf(
      fileName: 'needora_statement_${txn.code}',
      title: 'Earning statement',
      subtitle: '${txn.code} · ${txn.when}',
      rows: [
        ...rows,
        ('Payment method', isCash ? 'Cash on site' : 'Paid online'),
        ('Status', txn.status),
      ],
      footer: 'Needora fee is deducted from the amount the customer paid.',
    );
    downloading.value = false;
    if (path != null) AppToast.show('Statement ${txn.code} saved');
  }
}
