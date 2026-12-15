import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-28 Quote History.
class QuoteHistoryController extends GetxController {
  QuoteHistoryController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final opening = false.obs;

  RxList<QuoteVersion> get versions => _pro.quoteVersions;

  Future<void> compare() async {
    if (versions.length < 2) {
      AppToast.show('Only one version so far, nothing to compare');
      return;
    }
    final latest = versions.first;
    final previous = versions[1];
    final diff = latest.amount - previous.amount;
    final change = diff == 0 ? 'same amount' : '${diff < 0 ? 'down' : 'up'} ${Fmt.rs(diff.abs())}';
    await AppSheets.choose(
      title: 'Compare versions',
      subtitle: 'Version ${latest.version} is $change from version ${previous.version}.',
      options: [for (final v in versions) 'Version ${v.version} · ${Fmt.rs(v.amount)} · ${v.status}'],
      initial: 0,
      actionText: 'Done',
    );
  }

  @override
  void onInit() {
    super.onInit();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await _pro.refreshCurrent();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// Checks the latest version on the server. When the customer approved it
  /// the work is started (POST start), otherwise the pro waits or revises.
  Future<void> openLatest() async {
    if (versions.isEmpty) {
      Get.offNamed(AppRoutes.pQuoteBuilder);
      return;
    }
    opening.value = true;
    try {
      await _pro.refreshCurrent();
      final latest = versions.first;
      if (latest.status == 'Sent') {
        AppToast.show('Version ${latest.version} is still waiting for the customer.');
      } else if (latest.status == 'Approved') {
        if (_pro.currentStatus == 'BOOKED') await _pro.startWork();
        _startWork();
      } else {
        AppToast.show('Latest version was ${latest.status.toLowerCase()}. Send a revised quote.');
        Get.offNamed(AppRoutes.pQuoteBuilder);
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      opening.value = false;
    }
  }

  /// Once work starts, back from P-15 should go to the app, not to the
  /// arrival or quote screens that are already done.
  void _startWork() => Get.offNamedUntil(AppRoutes.pWorkProgress, (route) => route.settings.name == AppRoutes.pShell);

  String get bannerText {
    if (versions.isEmpty) return 'Compare versions before sending a revision.';
    final latest = versions.first;
    if (latest.status == 'Sent') return 'Version ${latest.version} is waiting for the customer. This list updates when the customer answers.';
    if (latest.status == 'Approved' && _pro.stage.value != ProStage.completed) {
      return 'Version ${latest.version} is approved. Tap Open latest to start the work.';
    }
    return 'Compare versions before sending a revision.';
  }
}
