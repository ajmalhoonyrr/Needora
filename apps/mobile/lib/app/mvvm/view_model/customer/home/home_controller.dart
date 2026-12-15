import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../model/models.dart';
import '../../shell/customer_shell_controller.dart';
import '../catalogue/catalogue_controller.dart';
import '../catalogue/category_router.dart';

/// C-08 Home tab.
class CustomerHomeController extends GetxController {
  CustomerHomeController({CustomerRepository? repo, SessionRepository? session})
      : repo = repo ?? Get.find<CustomerRepository>(),
        _session = session ?? Get.find<SessionRepository>();

  final CustomerRepository repo;
  final SessionRepository _session;

  /// Category ids shown under "Popular services", with the short Figma names.
  final popular = const [
    ('electrical', 'Electrical'),
    ('plumbing', 'Plumbing'),
    ('ac', 'AC & HVAC'),
    ('cleaning', 'Cleaning'),
  ];

  String get greeting => 'Hi ${_session.firstName}';
  RxString get city => _session.customerCity;
  RxString get name => _session.customerName;

  int get categoryCount => repo.categories.length;

  // Home strip, '-' until the server answers
  String get verifiedPros {
    final n = repo.stats.value?['verified_pros'] as int?;
    return n == null ? '-' : '$n';
  }

  String get avgReply {
    final m = repo.stats.value?['avg_reply_minutes'] as int?;
    if (m == null) return '-';
    if (m < 60) return '${m < 1 ? 1 : m} min';
    return '${(m / 60).round()} hr';
  }

  String get avgRating {
    final r = repo.stats.value?['avg_rating'] as num?;
    return r == null ? '-' : '${r.toStringAsFixed(1)}/5';
  }

  CustomerJob? get activeJob {
    final active = repo.activeJobs;
    return active.isEmpty ? null : active.first;
  }

  Professional proFor(CustomerJob job) => repo.pro(job.proId);

  /// Small line under a popular service, from the real category data.
  String caption(ServiceCategory c) {
    if (c.prosNearby != null) return '${c.prosNearby} pros';
    return c.visitFee > 0 ? 'Rs ${c.visitFee} visit' : 'No visit fee';
  }

  /// How many of the four progress segments are filled on the job card.
  int progressFor(CustomerJob job) {
    switch (job.status) {
      case JobStatus.requested:
        return 0;
      case JobStatus.accepted:
        return 1;
      case JobStatus.onTheWay:
        return 2;
      case JobStatus.quoteReceived:
      case JobStatus.inProgress:
        return 3;
      default:
        return 4;
    }
  }

  CustomerShellController get _shell => Get.find<CustomerShellController>();

  void openAddresses() => Get.toNamed(AppRoutes.cAddresses);
  void openAlerts() => _shell.openTab(3);
  void openProfile() => _shell.openTab(4);
  void openBrowse() => _shell.openTab(1);

  Future<void> openFilter() async {
    final browse = Get.find<CatalogueController>(tag: 'tab');
    final applied = await browse.pickFilter();
    if (applied) _shell.openTab(1);
  }

  void track(CustomerJob job) {
    repo.currentJobId.value = job.id;
    Get.toNamed(AppRoutes.cTracking, arguments: {'jobId': job.id});
  }

  void startReport() => CategoryRouter.startReport();

  void openCategory(String id) => CategoryRouter.open(repo.category(id));
}
