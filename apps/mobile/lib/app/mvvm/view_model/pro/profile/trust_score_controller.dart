import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-19 Trust Score & Performance. Numbers come from GET /pro/me.
class TrustScoreController extends GetxController {
  TrustScoreController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  RxInt get score => _repo.trustScore;

  Map<String, dynamic> get _me => _repo.me.value ?? const {};

  int get _done => (_me['jobs_completed'] ?? 0) as int;
  int get cancelled => (_me['jobs_cancelled'] ?? 0) as int;
  int get _received => (_me['leads_received'] ?? 0) as int;
  int get answered => (_me['leads_answered'] ?? 0) as int;

  String _percent(int part, int total) => total == 0 ? '-' : '${(part * 100 / total).round()}%';

  String get completion => _percent(_done, _done + cancelled);
  String get response => _percent(answered, _received);
  String get rating => _repo.rating.value == 0 ? '-' : _repo.rating.value.toStringAsFixed(1);
  String get cancelRate => _percent(cancelled, _done + cancelled);

  String get label {
    final s = score.value;
    if (s >= 90) return 'Excellent · Keep it up';
    if (s >= 75) return 'Good · Keep it up';
    return 'Needs attention';
  }

  /// Jobs that are in dispute right now.
  int get openDisputes => _repo.jobs.where((j) => j.backendStatus == 'DISPUTED').length;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadMe();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void openReviews() => Get.toNamed(AppRoutes.pReviews);

  void openJobs() => Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 2});
}
