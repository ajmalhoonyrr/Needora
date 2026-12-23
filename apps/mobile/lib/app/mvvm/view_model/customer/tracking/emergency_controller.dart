import 'package:get/get.dart';

import '../../../../config/app_contacts.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// C-52 Emergency help. Calls open the real dialer, location and SOS are
/// shared through the phone share sheet (WhatsApp, SMS...).
class EmergencyController extends GetxController {
  EmergencyController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  String jobId = '';
  final sending = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    jobId = args['jobId'] as String? ?? _repo.currentJobId.value;
  }

  Future<void> callRescue() async {
    final ok = await _ask(
      title: 'Call Rescue 1122?',
      message: 'This opens your phone dialler with 1122, the national emergency service.',
      confirmText: 'Call 1122',
      icon: Icons.call_outlined,
    );
    if (ok) await DeviceService.call(AppContacts.rescue);
  }

  Future<void> callPolice() async {
    final ok = await _ask(
      title: 'Call Police 15?',
      message: 'Use this if you feel threatened. Your job details stay saved for the report.',
      confirmText: 'Call 15',
      icon: Icons.local_police_outlined,
    );
    if (ok) await DeviceService.call(AppContacts.police);
  }

  String get _jobCode => jobId.isEmpty ? '' : _repo.job(jobId).code;

  /// Safety ticket on this job, operations see it in the admin panel.
  Future<bool> _tellNeedora(String text) async {
    try {
      await _repo.createTicket(
        category: 'Safety',
        subject: 'Emergency help needed',
        description: text,
        jobId: jobId.isEmpty ? null : jobId,
      );
      return true;
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return false;
    }
  }

  Future<void> alertSupport() async {
    final ok = await _ask(
      title: 'Alert Needora support?',
      message: 'Our safety team gets an alert with your job. In danger, call 1122 or 15 first.',
      confirmText: 'Send alert',
      icon: Icons.support_agent_rounded,
    );
    if (!ok) return;
    if (await _tellNeedora('The customer asked for safety help from the emergency screen.')) {
      AppToast.show('Needora support has been alerted');
    }
  }

  Future<void> shareLocation() async {
    final ok = await _ask(
      title: 'Share live location?',
      message: 'We will read your current location and you can send it to a trusted contact.',
      confirmText: 'Share location',
      icon: Icons.location_on_outlined,
    );
    if (!ok) return;
    final link = await _mapsLink();
    if (link == null) return;
    await DeviceService.shareText(
      'My current location (Needora job $_jobCode): $link',
      subject: 'My location',
    );
  }

  Future<void> sendSos() async {
    final ok = await AppDialogs.confirm(
      title: 'Send SOS alert?',
      message: 'We will add your location and job details to an SOS message. Pick WhatsApp or SMS to send it.',
      confirmText: 'Send SOS',
      kind: DialogKind.danger,
    );
    if (!ok) return;
    // no GPS must not stop the SOS, the job already has the address
    final link = await _mapsLink();
    final where = link == null ? '' : ' My location: $link';
    await _tellNeedora('SOS sent by the customer.$where');
    await DeviceService.shareText(
      'SOS - I need help. Needora job $_jobCode.$where',
      subject: 'SOS from Needora',
    );
  }

  /// Google Maps link to where the phone is now, null if location failed.
  Future<String?> _mapsLink() async {
    sending.value = true;
    final pos = await DeviceService.currentPosition();
    sending.value = false;
    if (pos == null) return null;
    return 'https://maps.google.com/?q=${pos.latitude},${pos.longitude}';
  }

  Future<bool> _ask({
    required String title,
    required String message,
    required String confirmText,
    required IconData icon,
  }) {
    return AppDialogs.confirm(
      title: title,
      message: message,
      confirmText: confirmText,
      kind: DialogKind.danger,
      icon: icon,
    );
  }
}
