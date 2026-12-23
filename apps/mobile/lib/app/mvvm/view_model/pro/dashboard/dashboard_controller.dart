import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import '../../shell/pro_shell_controller.dart';
import '../active_job/job_flow.dart';

/// P-09 Dashboard (Home tab of Needora Pro).
class ProDashboardController extends GetxController {
  ProDashboardController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  RxBool get online => _pro.online;
  RxList<JobRequest> get requests => _pro.requests;
  RxList<ProJob> get jobs => _pro.jobs;

  String get firstName => _pro.name.value.split(' ').first;

  String get initials {
    final parts = _pro.name.value.trim().split(' ');
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join().toUpperCase();
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  int get todayEarnings => _pro.todayEarnings;
  int get weekEarnings => _pro.weekEarnings;
  List<int> get daily => _pro.daily;
  int get trustScore => _pro.trustScore.value;

  /// "+12% vs last week", null when there is nothing to compare with.
  String? get weekChange {
    final change = _pro.weekChange;
    if (change == null) return null;
    return '${change >= 0 ? '+' : ''}$change% vs last week';
  }

  Map<String, dynamic> get _dash => _pro.dash.value ?? const {};

  int get urgentCount => (_dash['urgent_requests'] ?? requests.where((r) => r.urgent).length) as int;
  int get completedCount => (_dash['jobs_completed_today'] ?? 0) as int;
  int get pendingCount => (_dash['pending_payments'] ?? 0) as int;
  int get activeCount => (_dash['active_jobs'] ?? 0) as int;
  bool get hasActiveJob => activeCount > 0;
  String get ratingText {
    final rating = (_dash['rating'] ?? 0) as num;
    return rating == 0 ? 'No ratings yet' : 'Rating ${rating.toStringAsFixed(1)}';
  }

  /// Small line under the Active job count, follows the job stage.
  String get activeCaption {
    if (!hasActiveJob) return 'None now';
    final job = _pro.activeJob;
    return job?.when ?? 'Booked';
  }

  List<JobRequest> get topRequests => requests.take(2).toList();

  final switching = false.obs;

  /// PATCH /pro/me {is_online}. The server refuses until the pro is approved.
  Future<void> toggleOnline(bool value) async {
    if (switching.value) return;
    switching.value = true;
    try {
      await _pro.setOnline(value);
      AppToast.show(value ? 'You are online. New requests will reach you.' : 'You are offline. You will not get new requests.');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    } finally {
      switching.value = false;
    }
  }

  Future<void> refreshData() async {
    try {
      await _pro.loadDashboard();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void _openTab(int i) => Get.find<ProShellController>().openTab(i);

  void openProfile() => _openTab(4);

  void openRequests() => _openTab(1);

  Future<void> openActiveJob() async {
    try {
      if (!await _pro.loadActive()) {
        AppToast.show('No active job right now. Accept a request to start one.');
        return;
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    JobFlow.openActiveJob(_pro);
  }

  void openTrust() => Get.toNamed(AppRoutes.pTrust);

  void openRequest(JobRequest r) => Get.toNamed(AppRoutes.pRequestDetail, arguments: {'requestId': r.id});
}
