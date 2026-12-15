import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/profile/saved_pros_controller.dart';
import 'widgets/light_page.dart';

/// C-28 Saved professionals.
class SavedProsView extends GetView<SavedProsController> {
  const SavedProsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pros = controller.saved;
      return LightPage(
        title: 'Saved professionals',
        subtitle: 'Quick access to people you trust',
        children: [
          if (pros.isEmpty)
            const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved professionals',
              message: 'Professionals you save will show here for quick booking.',
            ),
          for (final p in pros) _card(p),
        ],
      );
    });
  }

  Widget _card(Professional p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        onTap: () => controller.open(p),
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          children: [
            Avatar(image: p.photo, name: p.name, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: AppTextStyles.bodyStrong.copyWith(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text('${p.trade} · ${p.km} km', style: AppTextStyles.small),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star_outline_rounded, size: 16, color: AppColors.orange),
                      const SizedBox(width: 4),
                      Text('${p.rating}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove from saved',
              onPressed: () => controller.unsave(p),
              icon: const Icon(Icons.favorite_border_rounded, color: AppColors.error),
            ),
          ],
        ),
      ),
    );
  }
}
