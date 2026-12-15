import 'package:get/get.dart';

import '../../../../config/app_contacts.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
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

  Future<void> alertSupport() async {
    final ok = await _ask(
      title: 'Call Needora support?',
      message: 'Our safety team will see your job $jobId and help you right away.',
      confirmText: 'Call support',
      icon: Icons.support_agent_rounded,
    );
    if (ok) await DeviceService.call(AppContacts.support);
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
      'My current location (Needora job $jobId): $link',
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
    final link = await _mapsLink();
    if (link == null) return;
    await DeviceService.shareText(
      'SOS - I need help. Needora job $jobId. My location: $link',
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
