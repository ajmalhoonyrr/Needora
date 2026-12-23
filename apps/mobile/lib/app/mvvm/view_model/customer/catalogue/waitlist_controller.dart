import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-38 Coming Soon / Waitlist.
class WaitlistController extends GetxController {
  WaitlistController({CustomerRepository? repo, SessionRepository? session})
      : _repo = repo ?? Get.find<CustomerRepository>(),
        _session = session ?? Get.find<SessionRepository>();

  final CustomerRepository _repo;
  final SessionRepository _session;

  late final ServiceCategory category;

  final bySms = true.obs;
  final inApp = true.obs;
  final joining = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    category = _repo.category(args['categoryId'] as String? ?? 'pest');
    _repo.loadWaitlist().catchError((_) {});
  }

  /// "Sahiwal, Punjab" -> "Sahiwal"
  String get city => _session.customerCity.value.split(',').first.trim();

  bool get alreadyJoined => _repo.waitlist.contains(category.id);

  Future<void> join() async {
    if (!bySms.value && !inApp.value) {
      AppToast.show('Turn on at least one way to notify you', error: true);
      return;
    }
    if (alreadyJoined) {
      AppToast.show('You are already on the ${category.name.toLowerCase()} waitlist');
      Get.back();
      return;
    }
    joining.value = true;
    try {
      await _repo.joinWaitlist(category.id);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      joining.value = false;
    }
    AppToast.show('You will be notified when ${category.name.toLowerCase()} launches in $city');
    Get.back();
  }

  void browseOther() => Get.back();
}
