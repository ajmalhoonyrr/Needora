import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-17 Professional profile. Opened from the matches list (with a
/// "Match 1 of 2" pill) or from saved professionals (no pill).
class ProProfileController extends GetxController {
  ProProfileController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final Professional pro;
  int? matchIndex;
  String? jobId;

  final selectedSkill = 0.obs;
  final requesting = false.obs;
  final reviews = <PublicReview>[].obs;

  int get matchCount => _repo.matches.length;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    pro = _repo.pro(args['proId'] as String?);
    matchIndex = args['index'] as int?;
    jobId = args['jobId'] as String?;
    _loadReviews();
  }

  // the profile is still useful without reviews, so an error stays quiet
  Future<void> _loadReviews() async {
    if (pro.id.isEmpty) return;
    try {
      reviews.assignAll(await _repo.loadReviews(pro.id));
    } on ApiException catch (_) {}
  }

  Future<void> requestPro() async {
    final id = jobId;
    if (id == null) {
      AppToast.show('Describe your problem first, then pick ${pro.firstName} from the matches');
      return;
    }
    requesting.value = true;
    try {
      await _repo.requestPro(id, pro.id);
    } on ApiException catch (e) {
      requesting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    requesting.value = false;
    // the request is now a real job, so back from here should go home and
    // not into the matches list again (that would send a second request)
    Get.offAllNamed(AppRoutes.cShell);
    Get.toNamed(AppRoutes.cRequestSent, arguments: {'jobId': id});
  }

  bool get isSaved => _repo.savedProIds.contains(pro.id);

  Future<void> toggleSave() async {
    final wasSaved = isSaved;
    try {
      await _repo.toggleSaved(pro.id);
      AppToast.show(wasSaved ? '${pro.firstName} removed from saved' : '${pro.firstName} saved to your profile');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  // chat on the backend belongs to a job and opens once the pro accepts
  void messageFirst() => AppToast.show('Chat opens once ${pro.firstName} accepts your request');
}
