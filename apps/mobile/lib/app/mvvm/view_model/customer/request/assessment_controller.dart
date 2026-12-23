import 'package:get/get.dart';

import '../../../../config/app_images.dart';
import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-13 Assessment: the service the customer confirmed and what they told us.
class AssessmentController extends GetxController {
  AssessmentController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  RequestDraft get draft => _repo.draft;

  String get photo => draft.photos.isEmpty ? AppImages.pipes : draft.photos.first;

  String get photoChip {
    final count = draft.photos.length;
    if (count == 0) return 'Based on your description';
    return '$count photo${count == 1 ? '' : 's'} added';
  }

  String get safety {
    if (draft.emergency) return 'Emergency, act now';
    return draft.risky ? 'Take care' : 'No risk found';
  }

  List<(String, String)> get rows {
    final fee = draft.categoryId == null ? 0 : _repo.category(draft.categoryId!).visitFee;
    return [
      ('Category', draft.category),
      ('Photos', '${draft.photos.length}'),
      ('Voice notes', '${draft.voiceNotes.length}'),
      ('Safety', safety),
      ('Visit fee', fee == 0 ? 'No visit fee' : Fmt.rs(fee)),
    ];
  }

  void looksRight() => Get.toNamed(draft.risky || draft.emergency ? AppRoutes.cSafetyAlert : AppRoutes.cBrief);

  void editDetails() => Get.back();
}
