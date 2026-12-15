import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/home/home_controller.dart';
import 'widgets/active_job_card.dart';

/// C-08 Home tab.
class CustomerHomeView extends GetView<CustomerHomeController> {
  const CustomerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _header(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(() {
                  final job = controller.activeJob;
                  if (job == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: ActiveJobCard(
                      job: job,
                      pro: job.proId == null ? null : controller.proFor(job),
                      progress: controller.progressFor(job),
                      onTrack: () => controller.track(job),
                    ),
                  );
                }),
                _aiCard(),
                Obx(() => SectionTitle(
                      'Popular services',
                      action: 'View all ${controller.categoryCount}',
                      onAction: controller.openBrowse,
                    )),
                Obx(_services),
                const SizedBox(height: 14),
                _stats(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            child: Stack(
              children: [
                const Positioned.fill(child: HeaderBackground()),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 50),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _locationChip()),
                            _bell(),
                            const SizedBox(width: 12),
                            _avatar(),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Obx(() => Text(controller.greeting,
                            style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 28))),
                        const SizedBox(height: 4),
                        Text('What needs fixing today?',
                            style:
                                AppTextStyles.body.copyWith(color: Colors.white.withValues(alpha: 0.8), fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(left: 20, right: 20, bottom: 0, child: _searchBar()),
      ],
    );
  }

  Widget _locationChip() {
    return InkWell(
      onTap: controller.openAddresses,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your location', style: AppTextStyles.small.copyWith(color: Colors.white.withValues(alpha: 0.72))),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Obx(
                  () => Text(
                    controller.city.value,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong.copyWith(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 22),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bell() {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: controller.openAlerts,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.notifications_none_rounded, color: AppColors.navy, size: 24),
              Obx(
                () => controller.repo.unreadCount == 0
                    ? const SizedBox.shrink()
                    : Positioned(
                        top: 11,
                        right: 13,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar() {
    return GestureDetector(
      onTap: controller.openProfile,
      child: Container(
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
        child: Obx(() => Avatar(name: controller.name.value, size: 48, circle: true)),
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.only(left: 18, right: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: controller.openBrowse,
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: AppColors.slate, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search a service or problem',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Material(
            color: AppColors.blue,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: controller.openFilter,
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(Icons.filter_alt_outlined, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiCard() {
    return GestureDetector(
      onTap: controller.startReport,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 176),
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: AppColors.navyDeep)),
              // photo sits on the right side like Figma, text side stays navy
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerRight,
                  widthFactor: 0.62,
                  child: Image.asset(
                    'assets/images/photo_electrician_card.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.3),
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.navyDeep,
                        AppColors.navyDeep.withValues(alpha: 0.85),
                        AppColors.navy.withValues(alpha: 0.1),
                      ],
                      stops: const [0.38, 0.5, 0.85],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_rounded, color: AppColors.sparkGreen, size: 15),
                          const SizedBox(width: 4),
                          Text('AI assisted', style: AppTextStyles.caption.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Report a problem in\n60 seconds',
                        style: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 21)),
                    const SizedBox(height: 18),
                    _startButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _startButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Start a report', style: AppTextStyles.bodyStrong.copyWith(color: AppColors.blue)),
          const SizedBox(width: 10),
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _services() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (id, label) in controller.popular)
          Expanded(child: _serviceTile(controller.repo.category(id), label)),
        Expanded(
          child: _tile(
            icon: Icons.grid_view_rounded,
            tone: Tone.slate,
            title: 'All ${controller.categoryCount}',
            caption: 'Browse',
            onTap: controller.openBrowse,
          ),
        ),
      ],
    );
  }

  Widget _serviceTile(ServiceCategory category, String label) {
    return _tile(
      icon: category.icon,
      tone: category.tone,
      title: label,
      caption: controller.caption(category),
      onTap: () => controller.openCategory(category.id),
    );
  }

  Widget _tile({
    required IconData icon,
    required Tone tone,
    required String title,
    required String caption,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: tone.tint, borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, color: tone == Tone.slate ? AppColors.navy : tone.color, size: 28),
            ),
            const SizedBox(height: 8),
            // scale down long names (AC & HVAC) instead of cutting them
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(title,
                  maxLines: 1,
                  style: AppTextStyles.small.copyWith(color: AppColors.navy, fontWeight: FontWeight.w500, fontSize: 13)),
            ),
            Text(caption, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _stats() {
    return NCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Obx(
        () => Row(
          children: [
            _stat(Icons.verified_user_outlined, AppColors.blue, controller.verifiedPros, 'Verified pros'),
            _stat(Icons.schedule_rounded, AppColors.green, controller.avgReply, 'Avg. reply'),
            _stat(Icons.star_outline_rounded, AppColors.orange, controller.avgRating, 'Avg. rating'),
          ],
        ),
      ),
    );
  }

  Widget _stat(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: AppTextStyles.bodyStrong)),
                FittedBox(
                    fit: BoxFit.scaleDown, child: Text(label, style: AppTextStyles.caption.copyWith(fontSize: 11))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
