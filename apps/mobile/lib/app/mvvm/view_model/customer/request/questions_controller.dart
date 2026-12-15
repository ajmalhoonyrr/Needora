import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

class AiQuestion {
  const AiQuestion(this.text, this.options);

  final String text;
  final List<String> options;
}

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
    questions = _questionsFor(draft.category);
    answers.assignAll(List.filled(questions.length, -1));
    // Coming back from the assessment keeps earlier answers.
    for (var i = 0; i < questions.length; i++) {
      final saved = draft.answers[questions[i].text];
      if (saved != null) answers[i] = questions[i].options.indexOf(saved);
    }
    noteController.text = draft.note;
  }

  List<AiQuestion> _questionsFor(String category) {
    const howLong = AiQuestion('How long has it been happening?', ['Today', 'A few days', 'Over a week']);
    switch (category) {
      case 'Plumbing':
        return const [
          AiQuestion('Where is the leak?', ['Under the sink', 'Bathroom', 'Wall or ceiling', 'Outside pipe']),
          howLong,
        ];
      case 'Electrical':
        return const [
          AiQuestion('Where is the problem?', ['Switchboard', 'Wiring', 'Main breaker', 'An appliance']),
          howLong,
        ];
      default:
        return const [
          AiQuestion('Where is the problem?', ['Kitchen', 'Bathroom', 'Bedroom', 'Outside']),
          howLong,
        ];
    }
  }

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
