import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-10 Job Requests tab.
class JobRequestsController extends GetxController {
  JobRequestsController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  /// All, the pro's own categories, Urgent.
  List<String> get filters => ['All', ..._pro.categories.take(3), 'Urgent'];
  static const sorts = ['Nearest first', 'Highest payout', 'Expiring soon'];

  final filter = 0.obs;

  /// Null keeps the order the requests came in.
  final sort = RxnInt();

  List<JobRequest> get visible {
    final names = filters;
    final picked = filter.value < names.length ? names[filter.value] : 'All';
    final list = _pro.requests.where((r) {
      if (picked == 'All') return true;
      if (picked == 'Urgent') return r.urgent;
      return r.category == picked;
    }).toList();

    switch (sort.value) {
      case 0:
        list.sort((a, b) => a.km.compareTo(b.km));
      case 1:
        list.sort((a, b) => b.payout.compareTo(a.payout));
      case 2:
        list.sort((a, b) => a.minutesLeft.compareTo(b.minutesLeft));
    }
    return list;
  }

  int get total => _pro.requests.length;

  void setFilter(int i) => filter.value = i;

  Future<void> openSort() async {
    final picked = await AppSheets.choose(
      title: 'Sort requests',
      options: sorts,
      initial: sort.value,
      actionText: 'Apply',
      secondaryText: 'Clear',
      secondaryResult: -1,
    );
    if (picked == null) return;
    sort.value = picked < 0 ? null : picked;
  }

  Future<void> refreshList() async {
    try {
      await _pro.refreshRequests();
      filter.value = 0;
      AppToast.show('Requests refreshed');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void open(JobRequest r) => Get.toNamed(AppRoutes.pRequestDetail, arguments: {'requestId': r.id});
}
