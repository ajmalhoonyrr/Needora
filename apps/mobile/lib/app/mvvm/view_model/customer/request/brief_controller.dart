import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import '../catalogue/category_router.dart';

/// C-15 Review Request (job brief). Find professionals creates the job.
class BriefController extends GetxController {
  BriefController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  final quickSlots = CategoryRouter.upcoming(['Today, 4 PM', 'Tomorrow, 10 AM', 'Tomorrow, 2 PM']);
  // other times than the three chips, otherwise the sheet just repeats them
  final moreSlots = CategoryRouter.upcoming(['Today, 6 PM', 'Tomorrow, 5 PM', 'Day after, 11 AM', 'Day after, 3 PM']);

  final slot = 0.obs;
  final creating = false.obs;

  /// Slot picked from the "Pick another" sheet, shown on the last chip.
  final otherSlot = RxnString();

  RequestDraft get draft => _repo.draft;

  int get visitFee => draft.categoryId == null ? 0 : _repo.category(draft.categoryId!).visitFee;

  @override
  void onInit() {
    super.onInit();
    final i = quickSlots.indexOf(draft.slot);
    if (i != -1) slot.value = i;
  }

  String get service => '${draft.category}, ${visitFee > 0 ? 'inspection visit' : 'service visit'}';

  List<(String, String)> get rows => [
        ('Service', service),
        ('Address', _repo.defaultAddressOrNull?.full ?? 'Add an address first'),
        ('Visit fee', visitFee == 0 ? 'No visit fee' : Fmt.rs(visitFee)),
      ];

  List<String> get chipLabels => [...quickSlots, otherSlot.value ?? 'Pick another'];

  String get selectedSlot => slot.value < quickSlots.length ? quickSlots[slot.value] : otherSlot.value!;

  Future<void> onChip(int i) async {
    if (i < quickSlots.length) {
      slot.value = i;
      return;
    }
    final picked = await AppSheets.choose(
      title: 'Choose a time slot',
      subtitle: 'The professional confirms the time when accepting.',
      options: moreSlots,
      initial: otherSlot.value == null ? null : moreSlots.indexOf(otherSlot.value!),
      actionText: 'Confirm slot',
    );
    if (picked == null) return;
    otherSlot.value = moreSlots[picked];
    slot.value = quickSlots.length;
  }

  /// Short job title from what the customer typed.
  String get _title {
    final text = draft.description.trim().split('\n').first;
    if (text.isEmpty) return '${draft.category} visit';
    return text.length > 60 ? '${text.substring(0, 57)}...' : text;
  }

  Future<void> findProfessionals() async {
    if (creating.value) return;
    draft.slot = selectedSlot;
    if (draft.categoryId == null) {
      AppToast.show('Choose the service first', error: true);
      return;
    }
    if (draft.jobId == null) {
      creating.value = true;
      try {
        final job = await _repo.createJob(
          categoryId: draft.categoryId!,
          title: _title,
          description: [draft.description.trim(), draft.note].where((t) => t.isNotEmpty).join('\n'),
          when: CategoryRouter.timeFor(draft.slot),
          urgent: draft.urgent,
          emergency: draft.emergency,
          answers: draft.answers,
          photos: draft.photos,
          voiceNotes: draft.voiceNotes,
          video: draft.video,
          language: draft.language,
          aiResultId: draft.aiResultId,
        );
        draft.jobId = job.id;
        _repo.forgetDraft();
      } on ApiException catch (e) {
        creating.value = false;
        AppToast.show(e.message, error: true);
        return;
      }
      creating.value = false;
    }
    Get.toNamed(AppRoutes.cMatches, arguments: {'jobId': draft.jobId});
  }

  Future<void> saveDraft() async {
    draft.slot = selectedSlot;
    await _repo.saveDraft();
    AppToast.show('Draft saved. Tap Start a report to continue it.');
    Get.offAllNamed(AppRoutes.cShell);
  }
}
