import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../catalogue/category_router.dart';

/// C-11 AI Processing. The AI module on the backend is still pending, so
/// this runs the backend safety check (gas, fire, shock) and then makes
/// sure the customer has picked the service category.
class AiProcessingController extends GetxController {
  AiProcessingController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const _titles = ['Reading your description', 'Reviewing your photos', 'Checking for safety risks', 'Preparing questions'];

  /// Index of the step being worked on. Equal to the step count when finished.
  final current = 0.obs;
  Timer? _timer;
  Future<void>? _safety;

  List<TimelineStep> get steps {
    final noPhotos = _repo.draft.photos.isEmpty;
    return [
      for (var i = 0; i < _titles.length; i++)
        TimelineStep(
          _titles[i],
          i < current.value
              ? (i == 1 && noPhotos ? 'No photos added' : 'Done')
              : i == current.value
                  ? 'In progress'
                  : 'Next',
          i < current.value
              ? StepStatus.done
              : i == current.value
                  ? StepStatus.current
                  : StepStatus.pending,
        ),
    ];
  }

  @override
  void onReady() {
    super.onReady();
    _safety = _repo.checkSafety();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    current.value++;
    if (current.value >= _titles.length) {
      _timer?.cancel();
      _finish();
    }
  }

  Future<void> _finish() async {
    await _safety;
    final draft = _repo.draft;
    if (draft.categoryId == null) _guessCategory();
    if (draft.categoryId == null && !await _pickCategory()) {
      Get.back();
      return;
    }
    if (draft.emergency) {
      draft.risky = true;
      draft.severity = 'Emergency';
    }
    Get.offNamed(AppRoutes.cQuestions);
  }

  /// Small keyword check so the customer only has to confirm the service.
  void _guessCategory() {
    final text = _repo.draft.description.toLowerCase();
    String? id;
    if (RegExp(r'spark|switch|wire|wiring|socket|breaker|bijli').hasMatch(text)) {
      id = 'electrical';
    } else if (RegExp(r'leak|tap|pipe|drain|nalka').hasMatch(text)) {
      id = 'plumbing';
    } else if (RegExp(r'\bac\b|cooling|air condition').hasMatch(text)) {
      id = 'ac';
    } else if (RegExp(r'geyser|heater').hasMatch(text)) {
      id = 'geyser';
    }
    if (id == null || !_repo.categories.any((c) => c.id == id)) return;
    CategoryRouter.useCategory(_repo.draft, _repo.category(id));
  }

  Future<bool> _pickCategory() async {
    if (_repo.categories.isEmpty) await _repo.loadCategories().catchError((_) {});
    if (_repo.categories.isEmpty) {
      AppToast.show('Could not load the services. Please try again.', error: true);
      return false;
    }
    final picked = await AppSheets.choose(
      title: 'Which service do you need?',
      subtitle: 'Pick the closest service for your problem.',
      options: [for (final c in _repo.categories) c.name],
      actionText: 'Continue',
    );
    if (picked == null) return false;
    CategoryRouter.useCategory(_repo.draft, _repo.categories[picked]);
    return true;
  }

  Future<void> cancel() async {
    _timer?.cancel();
    final ok = await AppDialogs.confirm(
      title: 'Cancel the analysis?',
      message: 'Your description and photos stay saved. You can edit them and try again.',
      confirmText: 'Yes, cancel',
      cancelText: 'Keep analysing',
      kind: DialogKind.warning,
    );
    if (ok) {
      Get.back();
    } else if (current.value < _titles.length) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
