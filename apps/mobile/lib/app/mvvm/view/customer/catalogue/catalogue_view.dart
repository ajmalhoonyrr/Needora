import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/catalogue/catalogue_controller.dart';

/// C-32 Service Catalogue & Search.
class CatalogueView extends GetView<CatalogueController> {
  const CatalogueView({super.key, this.asTab = false});

  final bool asTab;

  @override
  String? get tag => asTab ? 'tab' : null;

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'All services',
      subtitle: 'Book directly or describe your problem',
      showBack: !asTab,
      bottom: PrimaryButton(
        label: 'Describe my problem to AI',
        icon: Icons.auto_awesome,
        onTap: controller.describeToAi,
      ),
      body: [
        SearchBox(
          hint: 'Search plumbing, electrician, AC...',
          controller: controller.searchController,
          onChanged: (v) => controller.query.value = v,
          onFilter: controller.pickFilter,
        ),
        Obx(() {
          final filter = controller.filter.value;
          if (filter == 0) return const SizedBox(height: 16);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Text('Showing: ', style: AppTextStyles.small),
                StatusPill(CatalogueController.filters[filter], tone: Tone.blue),
                const Spacer(),
                LinkText('Clear', onTap: () => controller.filter.value = 0),
              ],
            ),
          );
        }),
        Obx(() {
          final list = controller.visible;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No services found',
              message: 'Try another word, or describe your problem to our AI.',
            );
          }
          // Rows of two cards; each row grows with its text so large
          // system font sizes never cut the card.
          return Column(
            children: [
              for (var i = 0; i < list.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _card(list[i])),
                        const SizedBox(width: 12),
                        Expanded(child: i + 1 < list.length ? _card(list[i + 1]) : const SizedBox()),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _card(ServiceCategory c) {
    return NCard(
      onTap: () => controller.open(c),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: c.icon, tone: c.available ? c.tone : Tone.slate, size: 48),
          const SizedBox(height: 22),
          Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyStrong),
          const SizedBox(height: 2),
          Text(
            controller.subtitleFor(c),
            style: AppTextStyles.caption.copyWith(color: c.available ? AppColors.muted : AppColors.warning),
          ),
        ],
      ),
    );
  }
}
