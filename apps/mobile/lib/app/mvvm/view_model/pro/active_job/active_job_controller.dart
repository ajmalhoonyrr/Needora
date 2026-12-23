import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../config/app_contacts.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/device_service.dart';
import '../../../../services/api_client.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';
import 'job_flow.dart';

/// P-12 Active Job (heading to the customer).
class ActiveJobController extends GetxController {
  ActiveJobController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final navigating = false.obs;

  String get title => JobFlow.title(_pro);
  String get area => JobFlow.area(_pro);

  Map<String, dynamic> get _booking => _pro.booking ?? const {};

  /// Visit time the customer asked for.
  String get visitTime {
    final from = _pro.current.value?['preferred_from'];
    return from == null ? 'As soon as possible' : ProRepository.when(from);
  }

  String get distance => JobFlow.address(_pro);

  String _at(String key) {
    final d = ProRepository.date(_booking[key]);
    return d == null ? 'Pending' : Fmt.time(d);
  }

  /// True once the pro has set off (POST depart), then the main button
  /// becomes "I have arrived".
  bool get departed => _booking['departed_at'] != null;

  List<TimelineStep> get steps {
    final accepted = (_pro.current.value?['events'] as List? ?? const [])
        .firstWhereOrNull((e) => e['event_type'] == 'pro_accepted');
    final acceptedAt = ProRepository.date(accepted?['created_at']);
    return [
      TimelineStep('Job accepted', acceptedAt == null ? 'Done' : Fmt.time(acceptedAt), StepStatus.done),
      TimelineStep('Trip started', _at('departed_at'), departed ? StepStatus.done : StepStatus.current),
      TimelineStep(
        'Arrived at site',
        departed ? 'Tap "I have arrived" when you reach' : 'Pending',
        departed ? StepStatus.current : StepStatus.pending,
      ),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    if (_pro.current.value == null) _load();
  }

  Future<void> _load() async {
    try {
      if (!await _pro.loadActive()) {
        AppToast.show('No active job right now.');
        Get.back();
      }
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// POST depart (tells the customer the pro is on the way), then opens maps.
  Future<void> navigate() async {
    navigating.value = true;
    try {
      await _pro.depart();
    } on ApiException catch (e) {
      navigating.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    await DeviceService.directions(JobFlow.address(_pro));
    navigating.value = false;
  }

  /// POST arrive. Asks for the customer's 4 digit code when the server needs it.
  Future<void> arrived({String? code}) async {
    navigating.value = true;
    try {
      await _pro.arrive(code: code);
    } on ApiException catch (e) {
      navigating.value = false;
      if (e.code == 'ARRIVAL_CODE_REQUIRED' || e.code == 'WRONG_ARRIVAL_CODE') {
        final typed = await PromptDialog.show(
          title: 'Arrival code',
          message: e.message,
          label: 'Code from the customer app',
          hint: '1234',
          confirmText: 'Confirm arrival',
          digits: 4,
          validator: (v) => v.length == 4 ? null : 'Enter the 4 digit code',
        );
        if (typed != null) await arrived(code: typed);
        return;
      }
      AppToast.show(e.message, error: true);
      return;
    }
    navigating.value = false;
    AppToast.show('Arrival confirmed at $area');
    Get.offNamed(AppRoutes.pArrival);
  }

  Future<void> contactCustomer() async {
    final picked = await AppSheets.choose(
      title: 'Contact customer',
      options: const ['Call customer', 'Chat with customer'],
      actionText: 'Continue',
    );
    if (picked == 0) {
      await callCustomer();
    } else if (picked == 1) {
      openChat();
    }
  }

  Future<void> callCustomer() async {
    if (!AppContacts.canCall) {
      AppToast.show('Calling is not available yet. Send a message instead.');
      openChat();
      return;
    }
    final ok = await AppDialogs.confirm(
      title: 'Call customer?',
      message: 'Calls go through a Needora relay number so both numbers stay private.',
      confirmText: 'Call now',
      kind: DialogKind.info,
      icon: Icons.phone_outlined,
    );
    if (ok) await DeviceService.call(AppContacts.callRelay);
  }

  void openChat() => JobFlow.openChat(_pro);

  Future<void> openMore() async {
    final picked = await AppSheets.choose(
      title: 'More options',
      options: const ['Customer not available', 'Safety report', 'Cancel job'],
      actionText: 'Open',
    );
    switch (picked) {
      case 0:
        Get.toNamed(AppRoutes.pSiteIssue);
      case 1:
        Get.toNamed(AppRoutes.pSafety);
      case 2:
        Get.toNamed(AppRoutes.pCancelJob);
    }
  }
}
