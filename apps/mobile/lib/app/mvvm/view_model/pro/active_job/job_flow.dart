import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/device_service.dart';
import '../../../model/models.dart';

/// Small helpers shared by the professional job screens.
class JobFlow {
  JobFlow._();

  /// Real camera or gallery photo for the job grids. Null when cancelled
  /// (DeviceService already shows a toast if something went wrong).
  static Future<String?> addPhoto({String title = 'Add a photo'}) =>
      DeviceService.photoFromCameraOrGallery(title: title);

  static String title(ProRepository repo) => (repo.current.value?['title'] ?? 'Job') as String;

  static String area(ProRepository repo) {
    final job = repo.current.value;
    return (job?['area'] ?? job?['address']?['area'] ?? 'Sahiwal') as String;
  }

  /// Full address once the job is booked (the pro only sees the area before).
  static String address(ProRepository repo) {
    final a = repo.current.value?['address'] as Map?;
    final text = a?['address_text'] as String?;
    if (text == null || text.isEmpty) return '${area(repo)}, Sahiwal';
    return text;
  }

  static String customerName(ProRepository repo) => (repo.current.value?['customer']?['name'] ?? 'Customer') as String;

  /// Chat for the current job. The chat screen loads the messages by jobId.
  static void openChat(ProRepository repo) => Get.toNamed(AppRoutes.chat, arguments: {
        'side': 'pro',
        'jobId': repo.currentJobId,
        'name': customerName(repo),
        'subtitle': 'Customer · ${area(repo)}',
      });

  /// Opens the screen that matches how far the current job has got.
  static void openActiveJob(ProRepository repo) {
    switch (repo.stage.value) {
      case ProStage.arrived:
        Get.toNamed(AppRoutes.pArrival);
      case ProStage.quoteSent:
        Get.toNamed(AppRoutes.pQuoteHistory);
      case ProStage.working:
        Get.toNamed(AppRoutes.pWorkProgress);
      case ProStage.completed:
        Get.toNamed(AppRoutes.pCompletion);
      case ProStage.enRoute:
        Get.toNamed(AppRoutes.pActiveJob);
    }
  }
}
