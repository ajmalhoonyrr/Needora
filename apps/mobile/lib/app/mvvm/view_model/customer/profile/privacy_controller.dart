import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/password_sheet.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// C-48 Privacy and data. Toggles write straight into the session.
class PrivacyController extends GetxController {
  PrivacyController({SessionRepository? session, CustomerRepository? repo})
      : _session = session ?? Get.find<SessionRepository>(),
        _repo = repo ?? Get.find<CustomerRepository>();

  final SessionRepository _session;
  final CustomerRepository _repo;
  final exporting = false.obs;

  bool get hasPassword => _session.user.value?['has_password'] == true;

  Future<void> setPassword() =>
      changePassword((password, current) => _session.setPassword(password, current: current), hasPassword);

  RxBool get locationAccess => _session.locationAccess;
  RxBool get aiPhotos => _session.shareAiPhotos;
  RxBool get marketing => _session.marketing;

  void setLocation(bool v) {
    _session.locationAccess.value = v;
    _saveConsents();
    if (!v) AppToast.show('Without location you will need to type your address for each request');
  }

  void setAiPhotos(bool v) {
    _session.shareAiPhotos.value = v;
    _saveConsents();
  }

  void setMarketing(bool v) {
    _session.marketing.value = v;
    _saveConsents();
  }

  Future<void> _saveConsents() async {
    try {
      await _session.saveConsents();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> downloadData() async {
    final ok = await AppDialogs.confirm(
      title: 'Download my data?',
      message: 'We will make a PDF with your profile, addresses, jobs and payments and open it on your phone.',
      confirmText: 'Download PDF',
      kind: DialogKind.info,
      icon: Icons.file_download_outlined,
    );
    if (!ok) return;
    exporting.value = true;
    Map data;
    try {
      data = await _repo.exportData();
    } on ApiException catch (e) {
      exporting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    final path = await DeviceService.openPdf(
      fileName: 'needora_my_data',
      title: 'My Needora data',
      subtitle: 'Copy of the information stored in your account',
      rows: _dataRows(data),
      footer: 'Needora, Sahiwal. Ask support if anything here is wrong.',
    );
    exporting.value = false;
    if (path != null) AppToast.show('Your data was saved as a PDF');
  }

  /// Rows for the PDF from GET /me/export.
  List<(String, String)> _dataRows(Map data) {
    final profile = (data['profile'] as Map?) ?? const {};
    return [
      ('Name', '${profile['full_name'] ?? '-'}'),
      ('Mobile', '${profile['phone'] ?? '-'}'),
      ('Email', '${profile['email'] ?? '-'}'),
      ('City', '${profile['city'] ?? '-'}'),
      for (final a in (data['addresses'] as List? ?? const [])) ('Address: ${(a as Map)['label']}', '${a['address_text']}'),
      for (final j in (data['jobs'] as List? ?? const [])) ('Job ${(j as Map)['code']}', '${j['title']} · ${j['status']}'),
      for (final p in (data['payments'] as List? ?? const []))
        ('Payment ${(p as Map)['code']}', '${Fmt.rs((p['amount'] as num?) ?? 0)} · ${p['status']}'),
    ];
  }

  void deleteData() => Get.toNamed(AppRoutes.cLeave);
}
