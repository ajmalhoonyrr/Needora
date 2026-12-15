import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/pro_models.dart';

/// P-14 Quote Builder. POST /pro/jobs/{id}/quotes
class QuoteBuilderController extends GetxController {
  QuoteBuilderController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  static const kinds = ['Labour', 'Parts'];

  final itemCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final itemError = RxnString();
  final amountError = RxnString();
  final sending = false.obs;
  final kind = 0.obs;

  RxList<ProQuoteItem> get lines => _pro.quoteLines;

  /// Visit fee is added by the server, so it is shown first and cannot be removed.
  List<(String, String)> get rows => [
        ('Visit fee', Fmt.rs(_pro.currentVisitFee)),
        for (final l in lines) ('${l.label} (${l.kind})', Fmt.rs(l.amount)),
        ('Total quote', Fmt.rs(_pro.draftTotal)),
      ];

  bool get _hasTypedLine => itemCtrl.text.trim().isNotEmpty || amountCtrl.text.trim().isNotEmpty;

  void setKind(int i) => kind.value = i;

  bool addLine() {
    itemError.value = Validators.required(itemCtrl.text, 'Description');
    amountError.value = Validators.amount(amountCtrl.text);
    if (itemError.value != null || amountError.value != null) return false;
    lines.add(ProQuoteItem(itemCtrl.text.trim(), Validators.parseAmount(amountCtrl.text),
        kind: kind.value == 0 ? 'labour' : 'parts'));
    itemCtrl.clear();
    amountCtrl.clear();
    return true;
  }

  Future<void> send() async {
    // A line typed but not added yet is added first.
    if (_hasTypedLine && !addLine()) return;
    if (lines.isEmpty) {
      AppToast.show('Add at least one line to the quote', error: true);
      return;
    }
    sending.value = true;
    try {
      await _pro.sendQuote();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      sending.value = false;
    }
    AppToast.show('Quote of ${Fmt.rs(_pro.draftTotal)} sent to customer');
    lines.clear();
    Get.offNamed(AppRoutes.pQuoteHistory);
  }

  /// Lines stay in the app until the quote is sent.
  void saveDraft() {
    if (_hasTypedLine && !addLine()) return;
    AppToast.show('Quote draft saved');
  }

  @override
  void onClose() {
    itemCtrl.dispose();
    amountCtrl.dispose();
    super.onClose();
  }
}
