import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// C-44 Receipt.
class ReceiptController extends GetxController {
  ReceiptController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String receiptNo;
  final downloading = false.obs;

  PaymentRecord get record =>
      _repo.payments.firstWhereOrNull((p) => p.receiptNo == receiptNo) ??
      PaymentRecord(receiptNo: receiptNo, jobId: '', title: '', date: '', method: 'Cash', amount: 0, proName: '');

  String get statusText => record.settled ? 'Received by the professional' : 'Waiting for the professional to confirm';

  List<(String, String)> get rows => [
        ('Receipt no.', record.receiptNo),
        ('Job', record.title),
        ('Professional', record.proName.isEmpty ? '-' : record.proName),
        ('Method', record.method),
        ('Status', statusText),
        ('Total paid', Fmt.rs(record.amount)),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    receiptNo = args['receiptNo'] as String? ?? (_repo.payments.isEmpty ? '' : _repo.payments.first.receiptNo);
  }

  /// Already rated jobs (e.g. opened again from Payments) go to the record.
  bool get rated => _repo.jobs.any((j) => j.id == record.jobId && j.rating != null);

  void rate() => Get.toNamed(AppRoutes.cRating, arguments: {'jobId': record.jobId});

  void openRecord() => Get.toNamed(AppRoutes.cJobRecord, arguments: {'jobId': record.jobId});

  Future<void> downloadPdf() async {
    downloading.value = true;
    final path = await DeviceService.openPdf(
      fileName: 'needora_receipt_${record.receiptNo}',
      title: 'Payment receipt',
      subtitle: '${Fmt.rs(record.amount)} paid on ${record.date}',
      rows: rows,
      footer: 'Needora, Sahiwal. Keep this receipt for warranty and disputes.',
    );
    downloading.value = false;
    if (path != null) AppToast.show('Receipt saved on your phone');
  }
}
