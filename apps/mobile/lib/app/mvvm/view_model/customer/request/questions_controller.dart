import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-12 AI Follow-up Questions.
class QuestionsController extends GetxController {
  QuestionsController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final List<AiQuestion> questions;

  /// Chosen option per question, -1 while unanswered.
  final answers = <int>[].obs;
  final noteController = TextEditingController();

  RequestDraft get draft => _repo.draft;

  @override
  void onInit() {
    super.onInit();
    questions = draft.questions.isEmpty ? _basic : draft.questions;
    answers.assignAll(List.filled(questions.length, -1));
    // Coming back from the assessment keeps earlier answers.
    for (var i = 0; i < questions.length; i++) {
      final saved = draft.answers[questions[i].text];
      if (saved != null) answers[i] = questions[i].options.indexOf(saved);
    }
    noteController.text = draft.note;
  }

  /// Used when the server could not send its questions.
  static const _basic = [
    AiQuestion('What type of place is it?', ['House', 'Flat', 'Shop or office']),
    AiQuestion('How long has it been happening?', ['Today', 'A few days', 'Over a week']),
  ];

  bool get allAnswered => !answers.contains(-1);

  void choose(int question, int option) => answers[question] = option;

  void explainDisabled() {
    if (allAnswered) return;
    AppToast.show('Pick one answer for each question');
  }

  void submit() {
    if (!allAnswered) return;
    draft.answers.clear();
    for (var i = 0; i < questions.length; i++) {
      draft.answers[questions[i].text] = questions[i].options[answers[i]];
    }
    draft.note = noteController.text.trim();
    Get.toNamed(AppRoutes.cAssessment);
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}
