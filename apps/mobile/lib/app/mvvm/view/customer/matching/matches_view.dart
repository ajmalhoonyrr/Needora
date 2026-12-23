import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/matching/matches_controller.dart';

/// C-16 Matched professionals.
class MatchesView extends GetView<MatchesController> {
  const MatchesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pros = controller.matches.toList();
      final loading = controller.loading.value;
      return NPage(
        title: 'Matched professionals',
        subtitle: loading ? 'Finding professionals near you' : '${pros.length} professionals found near you',
        body: [
          if (loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (pros.isEmpty)
            const EmptyState(
              icon: Icons.person_search_outlined,
              title: 'No professionals free right now',
              message: 'Your request is saved. Our team will assign a professional and notify you.',
            ),
          for (var i = 0; i < pros.length; i++) ...[
            _proCard(pros[i], i),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 4),
          Text('Visit fee and final price are confirmed before you pay.', style: AppTextStyles.small.copyWith(fontSize: 14)),
        ],
      );
    });
  }

  Widget _proCard(Professional pro, int index) {
    return NCard(
      onTap: () => controller.openProfile(index),
      child: Row(
        children: [
          Avatar(name: pro.firstName, size: 56, circle: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pro.name, style: AppTextStyles.bodyStrong.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(children: [
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(Icons.star_rounded, size: 15, color: AppColors.muted),
                    ),
                    TextSpan(text: ' ${pro.ratingText} · ${pro.jobs} jobs · ${pro.distance}'),
                  ]),
                  style: AppTextStyles.small,
                ),
                if (pro.topRated) ...[
                  const SizedBox(height: 6),
                  const StatusPill('Top rated'),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Obx(() => _requestButton(index, controller.requesting.value == index)),
        ],
      ),
    );
  }

  Widget _requestButton(int index, bool busy) {
    return SizedBox(
      height: 40,
      child: FilledButton(
        onPressed: controller.requesting.value == -1 ? () => controller.request(index) : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text('Request', style: AppTextStyles.small.copyWith(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }
}
