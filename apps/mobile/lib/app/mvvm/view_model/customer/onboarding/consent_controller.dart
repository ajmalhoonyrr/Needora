import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';

/// C-07 Consent & Terms.
class ConsentController extends GetxController {
  ConsentController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  final terms = true.obs;
  final privacy = true.obs;
  final safety = true.obs;
  final saving = false.obs;

  RxBool get shareAiPhotos => _session.shareAiPhotos;

  bool get canAgree => terms.value && privacy.value && safety.value;

  Future<void> agree() async {
    if (!canAgree) return;
    saving.value = true;
    try {
      await _session.saveConsents();
    } on ApiException catch (e) {
      saving.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    await _session.signIn(AppRole.customer);
    saving.value = false;
    Get.offAllNamed(AppRoutes.cShell);
  }

  void explainDisabled() {
    if (canAgree) return;
    AppToast.show('Turn on Terms, Privacy and Safety to continue');
  }

  void readTerms() => Get.toNamed(AppRoutes.cLegal);
}
