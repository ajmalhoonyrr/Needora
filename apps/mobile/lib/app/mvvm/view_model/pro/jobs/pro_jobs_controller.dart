import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import '../active_job/job_flow.dart';

/// P-17 My Jobs tab.
class ProJobsController extends GetxController {
  ProJobsController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  static const filters = ['Active', 'Upcoming', 'Completed', 'Cancelled'];

  final filter = 0.obs;

  ProJobStatus get _status => ProJobStatus.values[filter.value];

  /// Like Figma, the Active list also shows booked visits so the pro sees
  /// all ongoing work in one place (active job first).
  List<ProJob> get visible {
    if (filter.value == 0) {
      return [
        ..._pro.jobs.where((j) => j.status == ProJobStatus.active),
        ..._pro.jobs.where((j) => j.status == ProJobStatus.upcoming),
      ];
    }
    return _pro.jobs.where((j) => j.status == _status).toList();
  }

  void setFilter(int i) => filter.value = i;

  Future<void> open(ProJob job) async {
    if (job.status == ProJobStatus.cancelled) {
      AppToast.show('${job.title} was cancelled.');
      return;
    }
    if (job.backendStatus == 'DISPUTED') {
      Get.toNamed(AppRoutes.pDispute, arguments: {'jobId': job.id});
      return;
    }
    if (job.status == ProJobStatus.completed && job.paymentStatus != 'CASH_DUE') {
      if (job.paymentId == null) {
        AppToast.show('No payment record for this job yet');
        return;
      }
      Get.toNamed(AppRoutes.pTransaction, arguments: {'txnId': job.paymentId});
      return;
    }
    if (job.status == ProJobStatus.upcoming) {
      Get.toNamed(AppRoutes.pVisitDetail, arguments: {'jobId': job.id});
      return;
    }
    try {
      await _pro.loadJob(job.id);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    JobFlow.openActiveJob(_pro);
  }

  Future<void> refreshList() async {
    try {
      await _pro.loadJobs();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }
}
