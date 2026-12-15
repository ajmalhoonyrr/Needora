import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-41 Request changes to a quote. On the backend this declines the quote
/// with the reason, and the pro sends a revised version.
class QuoteChangesController extends GetxController {
  QuoteChangesController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const topics = ['Price', 'Scope', 'Timeline', 'Parts'];

  late final String jobId;
  final picked = <int>{0}.obs;
  final message = TextEditingController();
  final messageError = RxnString();
  final sending = false.obs;

  CustomerJob get job => _repo.job(jobId);

  String get proFirst => _repo.pro(job.proId).firstName;

  /// Current total first, then the work lines (fee lines are left out).
  List<(String, String)> get rows => [
        ('Current quote', Fmt.rs(job.quoteTotal)),
        for (final line in job.quote.where((l) => !l.label.toLowerCase().contains('fee')))
          (line.label.split(':').first, Fmt.rs(line.amount)),
      ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
  }

  void toggle(int i) {
    if (picked.contains(i)) {
      picked.remove(i);
    } else {
      picked.add(i);
    }
  }

  Future<void> send() async {
    if (picked.isEmpty) {
      AppToast.show('Choose what should change', error: true);
      return;
    }
    messageError.value = Validators.required(message.text, 'A message');
    if (messageError.value != null) return;

    final about = (picked.toList()..sort()).map((i) => topics[i]).join(', ');
    sending.value = true;
    try {
      await _repo.declineQuote(job, 'Change: $about. ${message.text.trim()}');
    } on ApiException catch (e) {
      sending.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    sending.value = false;
    AppToast.show('Sent to $proFirst. You will be notified when the quote is revised.');
    Get.offAllNamed(AppRoutes.cShell, arguments: {'tab': 2});
  }

  @override
  void onClose() {
    message.dispose();
    super.onClose();
  }
}
