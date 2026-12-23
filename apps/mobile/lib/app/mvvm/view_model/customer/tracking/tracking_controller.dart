import 'package:get/get.dart';

import '../../../../config/app_contacts.dart';
import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// C-19 Live tracking of the current job. The job is refreshed by the
/// job.updated and pro.location live events in the repository.
class TrackingController extends GetxController {
  TrackingController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String jobId;
  final status = JobStatus.requested.obs;
  Worker? _worker;

  CustomerJob get job => _repo.job(jobId);
  Professional get pro => _repo.pro(job.proId);
  String get first => job.proId == null ? 'the professional' : pro.firstName;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
    _repo.currentJobId.value = jobId;
    status.value = job.status;
    _worker = ever(_repo.jobs, (_) => status.value = job.status);
    refreshJob();
  }

  Future<void> refreshJob() async {
    if (jobId.isEmpty) return;
    try {
      await _repo.loadJob(jobId);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// Quote approved but the pro has not pressed start yet.
  bool get quoteApproved => job.apiStatus == 'QUOTE_ACCEPTED' && status.value == JobStatus.onTheWay;

  /// Visit fee until there is a quote, then the quoted total.
  int get price => job.quote.isEmpty ? job.visitFee : job.quoteTotal;

  String get title {
    if (job.isDisputed) return 'Dispute open';
    if (quoteApproved) return 'Quote approved';
    switch (status.value) {
      case JobStatus.requested:
        return 'Request sent';
      case JobStatus.accepted:
        return 'Visit confirmed';
      case JobStatus.onTheWay:
        return job.arrived ? 'Professional arrived' : 'On the way';
      case JobStatus.quoteReceived:
        return 'Quote received';
      case JobStatus.inProgress:
        return 'Work in progress';
      case JobStatus.workDone:
        return 'Work complete';
      case JobStatus.completed:
        return 'Job completed';
      case JobStatus.cancelled:
        return 'Request cancelled';
    }
  }

  String get subtitle {
    if (job.isDisputed) return 'Needora support is reviewing ${job.disputeCode ?? 'the dispute'}';
    if (quoteApproved) return '$first will start the work shortly';
    switch (status.value) {
      case JobStatus.requested:
        return 'Waiting for $first to accept';
      case JobStatus.accepted:
        return '$first will come ${job.when}';
      case JobStatus.onTheWay:
        return job.arrived ? '$first is at your address' : '$first is heading to your address';
      case JobStatus.quoteReceived:
        return '$first sent a quote for the work';
      case JobStatus.inProgress:
        return '$first is working on it';
      case JobStatus.workDone:
        return '$first marked the job as complete';
      case JobStatus.completed:
        return job.paid != null ? 'Paid and closed' : 'Waiting for the cash payment';
      case JobStatus.cancelled:
        return 'This request was cancelled';
    }
  }

  String get mapChip {
    final s = status.value;
    if (s == JobStatus.requested) return 'Waiting for $first to accept';
    if (s == JobStatus.accepted) return 'Visit ${job.when}';
    if (s == JobStatus.onTheWay && !job.arrived) {
      return job.proLat != null ? 'Live location shared' : 'On the way';
    }
    return 'Arrived · ${job.address}';
  }

  String _at(String event, String fallback) {
    final at = job.eventTimes[event];
    return at == null ? fallback : Fmt.time(at);
  }

  /// Early statuses show the three arrival steps from Figma; once the pro
  /// has arrived the quote and completion steps are added.
  List<TimelineStep> get steps {
    final titles = ['Accepted', 'On the way', 'Arrived', 'Quote approved', 'Work complete'];
    final moving = status.value == JobStatus.onTheWay && !job.arrived;
    final subs = [
      _at('pro_accepted', 'Waiting for $first to reply'),
      moving && job.proLat != null ? 'Live location shared' : _at('pro_on_the_way', 'Starts on the visit day'),
      _at('pro_arrived', 'Share your code on arrival'),
      _at('quote_approved', 'Review and approve the price'),
      _at('completion_requested', 'Confirm and pay'),
    ];
    final stage = switch (status.value) {
      JobStatus.requested => 0,
      JobStatus.accepted => 1,
      JobStatus.onTheWay => quoteApproved ? 4 : (job.arrived ? 3 : 2),
      JobStatus.quoteReceived => 3,
      JobStatus.inProgress => 4,
      _ => 5,
    };
    final count = stage < 3 ? 3 : 5;
    return [
      for (var i = 0; i < count; i++)
        TimelineStep(titles[i], subs[i], i < stage ? StepStatus.done : (i == stage ? StepStatus.current : StepStatus.pending)),
    ];
  }

  void openQuote() => Get.toNamed(AppRoutes.cQuote, arguments: {'jobId': jobId});

  void reviewWork() => Get.toNamed(AppRoutes.cCompletion, arguments: {'jobId': jobId});

  void chat() {
    if (job.proId == null || status.value == JobStatus.requested) {
      AppToast.show('Chat opens once $first accepts your request');
      return;
    }
    Get.toNamed(AppRoutes.chat, arguments: {'jobId': jobId, 'name': pro.name, 'subtitle': pro.trade});
  }

  Future<void> call() async {
    if (!AppContacts.canCall) {
      AppToast.show('Calling is not available yet. Send a message instead.');
      if (job.proId != null && status.value != JobStatus.requested) chat();
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Call $first?',
      message: 'Calls go through a Needora relay number so your personal number stays private.',
      confirmText: 'Call now',
      kind: DialogKind.info,
      icon: Icons.call_outlined,
    );
    if (ok) await DeviceService.call(AppContacts.callRelay);
  }

  Future<void> openOptions() async {
    final picked = await AppSheets.choose(
      title: 'Options',
      options: const ['Reschedule visit', 'Cancel request', 'Emergency help', 'Share arrival code'],
      actionText: 'Continue',
    );
    switch (picked) {
      case 0:
        Get.toNamed(AppRoutes.cReschedule, arguments: {'jobId': jobId});
      case 1:
        if (!job.can('cancel')) {
          AppToast.show('This job can no longer be cancelled. Use Report an issue instead.', error: true);
          return;
        }
        Get.toNamed(AppRoutes.cCancel, arguments: {'jobId': jobId});
      case 2:
        Get.toNamed(AppRoutes.cEmergency, arguments: {'jobId': jobId});
      case 3:
        await _shareCode();
    }
  }

  Future<void> _shareCode() async {
    final code = job.arrivalCode;
    if (code == null) {
      AppToast.show('Your arrival code is ready once $first accepts');
      return;
    }
    final share = await AppDialogs.confirm(
      title: 'Your arrival code: $code',
      message: 'Share this code with $first only at the door, after you have checked the profile photo.',
      confirmText: 'Share code',
      cancelText: 'Close',
      kind: DialogKind.info,
      icon: Icons.pin_outlined,
    );
    if (share) {
      await DeviceService.shareText(
        'Needora arrival code for job ${job.code}: $code. Give it to $first only at the door.',
        subject: 'Needora arrival code',
      );
    }
  }

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
