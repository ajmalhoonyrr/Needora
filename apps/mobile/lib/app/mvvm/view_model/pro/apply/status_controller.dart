import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';

/// P-08 Application Status. GET /pro/me/status, and the live
/// verification.updated event moves it forward when the admin decides.
class ApplicationStatusController extends GetxController {
  ApplicationStatusController({ProRepository? pro, SessionRepository? session})
      : _pro = pro ?? Get.find<ProRepository>(),
        _session = session ?? Get.find<SessionRepository>();

  final ProRepository _pro;
  final SessionRepository _session;

  final loading = true.obs;

  String get status => _pro.verification.value;

  /// Approved by the admin team.
  RxBool get live => _pro.approved;

  /// The team asked for more information, or rejected it.
  bool get flagged => !live.value && (status == 'NEEDS_INFO' || status == 'REJECTED' || _pro.missingDocs.isNotEmpty);

  String get flagText {
    if (_pro.missingDocs.isNotEmpty) {
      return 'Missing: ${_pro.missingDocs.map(_docName).join(', ')}.';
    }
    final reason = _pro.reviewReason.value;
    final head = status == 'REJECTED' ? 'Application not approved' : 'More information needed';
    return reason == null || reason.isEmpty ? '$head.' : '$head: $reason';
  }

  static String _docName(String type) => switch (type) {
        'CNIC_FRONT' => 'CNIC front',
        'CNIC_BACK' => 'CNIC back',
        'SELFIE' => 'selfie',
        _ => type.toLowerCase(),
      };

  String get submittedAt => _pro.submittedAt.value == null ? 'Not submitted yet' : ProRepository.when(_pro.submittedAt.value);

  List<TimelineStep> get steps {
    final submitted = _pro.submittedAt.value != null;
    final docsOk = _pro.missingDocs.isEmpty;
    final reviewing = status == 'SUBMITTED' || status == 'UNDER_REVIEW';
    return [
      TimelineStep('Application submitted', submittedAt, submitted ? StepStatus.done : StepStatus.current),
      TimelineStep('Documents check', docsOk ? 'All documents received' : 'Documents missing',
          docsOk ? StepStatus.done : StepStatus.current),
      TimelineStep(
        'Background review',
        live.value ? 'Cleared' : (reviewing ? 'In progress' : (flagged ? 'Waiting for you' : 'Waiting')),
        live.value ? StepStatus.done : (reviewing ? StepStatus.current : StepStatus.pending),
      ),
      TimelineStep('Approved and live', live.value ? 'You can take jobs now' : 'Waiting', live.value ? StepStatus.done : StepStatus.pending),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      await _pro.loadStatus();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      loading.value = false;
    }
  }

  void fixFlagged() => Get.toNamed(AppRoutes.pReverify);

  Future<void> openDashboard() async {
    await _session.signIn(AppRole.professional);
    Get.offAllNamed(AppRoutes.pShell);
  }

  void contactSupport() => Get.toNamed(AppRoutes.pHelp);

  void back() => Get.offAllNamed(AppRoutes.pWelcome);
}
