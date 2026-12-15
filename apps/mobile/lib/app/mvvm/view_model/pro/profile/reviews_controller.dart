import 'package:get/get.dart';

import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';

/// P-21 Reviews Received.
class ReviewsController extends GetxController {
  ReviewsController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  RxList<ProReview> get reviews => _repo.reviews;

  String get average => '${_repo.rating.value} / 5';

  String get summary {
    final count = _repo.ratingCount.value;
    if (reviews.isEmpty) return '$count reviews';
    final good = reviews.where((r) => r.stars >= 4).length;
    return '$count reviews · ${(good * 100 / reviews.length).round()}% positive';
  }

  bool get topRated => _repo.ratingCount.value >= 5 && _repo.rating.value >= 4.7;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      await _repo.loadReviews();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> reply(ProReview review) async {
    final text = await PromptDialog.show(
      title: 'Reply to ${review.name}',
      message: 'Your reply is shown under the review on your public profile.',
      label: 'Your reply',
      hint: 'Thank you for choosing me...',
      confirmText: 'Post reply',
      maxLines: 3,
      validator: (v) => Validators.required(v, 'Reply'),
    );
    if (text == null) return;
    try {
      await _repo.replyReview(review, text);
      AppToast.show('Reply posted');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> report(ProReview review) async {
    final ok = await AppDialogs.confirm(
      title: 'Report this review?',
      message: 'Needora will check if the review breaks the review rules. It stays visible until the check is done.',
      confirmText: 'Report review',
      cancelText: 'Not now',
      kind: DialogKind.warning,
    );
    if (!ok) return;
    try {
      await _repo.reportReview(review, 'Reported by professional');
      AppToast.show('Review reported. We will update you within 48 hours.');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }
}
