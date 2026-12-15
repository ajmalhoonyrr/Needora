import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-26 My jobs tab.
class MyJobsController extends GetxController {
  MyJobsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const filters = ['Active', 'Completed', 'Cancelled'];

  final filter = 0.obs;

  /// Jobs for the selected chip. Reads repo.jobs so Obx rebuilds on changes.
  List<CustomerJob> get visibleJobs {
    final all = _repo.jobs;
    switch (filter.value) {
      case 1:
        return all.where((j) => j.status == JobStatus.completed).toList();
      case 2:
        return all.where((j) => j.status == JobStatus.cancelled).toList();
      default:
        return all.where((j) => j.isActive).toList();
    }
  }

  ServiceCategory category(CustomerJob job) => _repo.category(job.categoryId);

  String statusLine(CustomerJob job) => job.statusLine(job.proId == null ? null : _repo.pro(job.proId).name);

  bool _unpaid(CustomerJob job) => job.status == JobStatus.completed && job.paid == null && job.paymentId != null;

  bool needsAction(CustomerJob job) =>
      job.status == JobStatus.onTheWay ||
      job.status == JobStatus.quoteReceived ||
      job.status == JobStatus.workDone ||
      _unpaid(job);

  Future<void> refreshJobs() async {
    try {
      await _repo.loadJobs();
    } catch (e) {
      AppToast.show('$e', error: true);
    }
  }

  void open(CustomerJob job) {
    _repo.currentJobId.value = job.id;
    final args = {'jobId': job.id};
    if (_unpaid(job)) {
      Get.toNamed(AppRoutes.cPayment, arguments: {...args, 'method': 2});
      return;
    }
    switch (job.status) {
      case JobStatus.quoteReceived:
        Get.toNamed(AppRoutes.cQuote, arguments: args);
      case JobStatus.workDone:
        Get.toNamed(AppRoutes.cCompletion, arguments: args);
      case JobStatus.completed:
      case JobStatus.cancelled:
        Get.toNamed(AppRoutes.cJobRecord, arguments: args);
      default:
        Get.toNamed(AppRoutes.cTracking, arguments: args);
    }
  }

  void openHistory() => Get.toNamed(AppRoutes.cVisitHistory);
}
