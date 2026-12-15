import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// C-50 Contact support (new ticket). Also opened from the Pro app.
class NewTicketController extends GetxController {
  NewTicketController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const categories = ['Booking', 'Payment', 'Safety', 'Professional', 'Other'];
  static const maxFiles = 3;

  final category = 0.obs;
  final subject = TextEditingController();
  final details = TextEditingController();
  final subjectError = RxnString();
  final detailsError = RxnString();
  final screenshots = <String>[].obs;
  final submitting = false.obs;
  String? jobId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final i = categories.indexOf(args['category'] as String? ?? '');
    if (i >= 0) category.value = i;
    jobId = args['jobId'] as String?;
  }

  Future<void> attach() async {
    if (screenshots.length >= maxFiles) {
      AppToast.show('You can attach up to $maxFiles files', error: true);
      return;
    }
    final path = await DeviceService.pickPhoto();
    if (path == null) return;
    screenshots.add(path);
    AppToast.show('Screenshot attached');
  }

  void removeScreenshot(int i) => screenshots.removeAt(i);

  Future<void> submit() async {
    subjectError.value = Validators.required(subject.text, 'Subject');
    detailsError.value = details.text.trim().length < 10 ? 'Please describe the issue in a few words' : null;
    if (subjectError.value != null || detailsError.value != null) return;

    submitting.value = true;
    SupportTicket ticket;
    try {
      ticket = await _repo.createTicket(
        category: categories[category.value],
        subject: subject.text.trim(),
        description: details.text.trim(),
        screenshots: screenshots,
        jobId: jobId,
      );
    } on ApiException catch (e) {
      submitting.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    submitting.value = false;
    // the screenshots are uploaded with the ticket, the local copies are
    // passed on so the ticket screen can show them straight away
    Get.offNamed(AppRoutes.cTicket, arguments: {'ticketId': ticket.id, 'screenshots': screenshots.toList()});
  }

  @override
  void onClose() {
    subject.dispose();
    details.dispose();
    super.onClose();
  }
}
