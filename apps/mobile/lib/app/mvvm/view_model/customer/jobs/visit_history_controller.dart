import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-42 Visit history (completed and cancelled jobs).
class VisitHistoryController extends GetxController {
  VisitHistoryController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const filters = ['All', 'Completed', 'Cancelled'];

  final filter = 0.obs;

  List<CustomerJob> get visits {
    return _repo.jobs.where((j) {
      switch (filter.value) {
        case 1:
          return j.status == JobStatus.completed;
        case 2:
          return j.status == JobStatus.cancelled;
        default:
          return !j.isActive;
      }
    }).toList();
  }

  ServiceCategory category(CustomerJob job) => _repo.category(job.categoryId);

  String line(CustomerJob job) => '${_repo.pro(job.proId).name} · ${job.completedOn ?? job.when}';

  void open(CustomerJob job) => Get.toNamed(AppRoutes.cJobRecord, arguments: {'jobId': job.id});
}
