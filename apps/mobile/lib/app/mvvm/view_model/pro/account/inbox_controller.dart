import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../config/app_routes.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-36 Professional Notification Inbox.
class InboxController extends GetxController {
  InboxController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  static const filters = ['All', 'Jobs', 'Payments', 'System'];

  final filter = 0.obs;

  List<AppNotice> get visible {
    if (filter.value == 0) return _repo.notices.toList();
    final kind = filters[filter.value].toLowerCase();
    return _repo.notices.where((n) => n.kind == kind).toList();
  }

  bool get hasUnread => _repo.notices.any((n) => n.unread);

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadNotices();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// Marks it read on the server and opens what it is about.
  Future<void> open(AppNotice n) async {
    final data = _repo.noticeData[n] ?? const {};
    if (n.unread) {
      try {
        await _repo.readNotice(n);
      } on ApiException catch (_) {}
    }
    final jobId = (data['data'] as Map?)?['job_id'] as String?;
    final kind = data['kind'];
    final ticketId = (data['data'] as Map?)?['ticket_id'];
    if (ticketId != null) {
      Get.toNamed(AppRoutes.cTicket, arguments: {'ticketId': ticketId});
    } else if (n.route != null) {
      Get.toNamed(n.route!, arguments: {'jobId': jobId});
    } else if (kind == 'lead') {
      Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 1});
    } else if (kind == 'payment' || kind == 'payout') {
      Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 3});
    } else if (kind == 'review') {
      Get.toNamed(AppRoutes.pReviews);
    } else if (jobId != null) {
      Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 2});
    }
  }

  Future<void> markAllRead() async {
    if (!hasUnread) {
      AppToast.show('You are all caught up');
      return;
    }
    try {
      await _repo.markAllRead();
      AppToast.show('All notifications marked as read');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }
}
