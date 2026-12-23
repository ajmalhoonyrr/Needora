import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/choices.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../catalogue/category_router.dart';

/// C-11 AI Processing. The backend checks for danger words, suggests a
/// service and sends the follow-up questions. The customer always confirms
/// the service before going on.
class AiProcessingController extends GetxController {
  AiProcessingController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const _titles = ['Reading your description', 'Checking for safety risks', 'Finding the right service', 'Preparing questions'];

  /// Index of the step being worked on. Equal to the step count when finished.
  final current = 0.obs;
  Timer? _timer;
  Future<void>? _intake;

  List<TimelineStep> get steps {
    return [
      for (var i = 0; i < _titles.length; i++)
        TimelineStep(
          _titles[i],
          i < current.value
              ? 'Done'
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
    _intake = _repo.runIntake();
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
    await _intake;
    if (isClosed) return;
    final draft = _repo.draft;
    if (draft.categoryId == null && !await _confirmGuess() && !await _pickCategory()) {
      Get.back();
      return;
    }
    if (draft.questionsFor != draft.categoryId) await _repo.loadQuestions(draft.categoryId!);
    if (draft.emergency) {
      draft.risky = true;
      draft.severity = 'Emergency';
    }
    Get.offNamed(AppRoutes.cQuestions);
  }

  /// Shows the one or two services the AI thinks fit. False when it had no
  /// good guess or the customer wants to pick from the full list.
  Future<bool> _confirmGuess() async {
    if (_repo.categories.isEmpty) await _repo.loadCategories().catchError((_) {});
    final guesses = [
      for (final slug in _repo.draft.aiGuesses)
        for (final c in _repo.categories)
          if (c.id == slug) c,
    ];
    if (guesses.isEmpty) return false;
    final picked = await AppSheets.choose(
      title: guesses.length == 1 ? 'Is this the right service?' : 'Which one fits better?',
      subtitle: 'Suggested by AI from your description. You decide.',
      options: [for (final c in guesses) c.name, 'Another service'],
      initial: guesses.length == 1 ? 0 : null,
      actionText: 'Continue',
    );
    if (picked == null || picked >= guesses.length) return false;
    CategoryRouter.useCategory(_repo.draft, guesses[picked]);
    return true;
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
