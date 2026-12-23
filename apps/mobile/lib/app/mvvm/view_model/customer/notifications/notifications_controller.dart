import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-29 Notifications tab. New ones arrive by the notification.new live event.
class NotificationsController extends GetxController {
  NotificationsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  RxList<AppNotice> get notices => _repo.notices;

  Future<void> markAllRead() async {
    try {
      await _repo.markAllRead();
    } catch (e) {
      AppToast.show('$e', error: true);
    }
  }

  /// Marks the notice read and opens the screen of the job it is about.
  void open(AppNotice notice) {
    _repo.markRead(notice).catchError((_) {});

    var route = notice.route;
    if (route == null) return;
    final jobId = notice.jobId;
    if (route == AppRoutes.cTicket) {
      final id = notice.ticketId;
      Get.toNamed(id == null ? AppRoutes.cHelp : route, arguments: {'ticketId': id});
      return;
    }
    if (route == AppRoutes.cPayments) {
      Get.toNamed(route);
      return;
    }
    if (jobId == null) return;
    final job = _repo.job(jobId);
    if (route == AppRoutes.chat) {
      Get.toNamed(route, arguments: {'jobId': jobId, 'name': _repo.pro(job.proId).name});
      return;
    }
    // an old alert about a job that is finished now opens the record
    if (!job.isActive && route != AppRoutes.cJobRecord) route = AppRoutes.cJobRecord;
    Get.toNamed(route, arguments: {'jobId': jobId});
  }
}
