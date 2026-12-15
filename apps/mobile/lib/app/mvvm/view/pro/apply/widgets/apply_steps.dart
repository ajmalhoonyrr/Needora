import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

/// "1 Profile  2 Skills ... 6 Payout" chips at the top of P-02 to P-07.
/// Tapping an earlier step goes back to it.
class ApplySteps extends StatelessWidget {
  const ApplySteps({super.key, required this.current});

  final int current;

  static const _labels = ['1 Profile', '2 Skills', '3 Docs', '4 Area', '5 Pricing', '6 Payout'];
  static const _routes = [
    AppRoutes.pPersonal,
    AppRoutes.pSkills,
    AppRoutes.pDocuments,
    AppRoutes.pArea,
    AppRoutes.pPricing,
    AppRoutes.pPayout,
  ];

  void _open(int i) {
    if (i >= current) return;
    final target = _routes[i];
    var found = false;
    Get.until((route) {
      if (route.settings.name == target) found = true;
      return found || route.isFirst;
    });
    // Opened straight on this step (no earlier steps in the stack).
    if (!found) Get.toNamed(target);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ChipGroup(options: _labels, selected: {current}, onTap: _open),
    );
  }
}
