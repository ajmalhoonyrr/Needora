import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/dashboard/dashboard_controller.dart';
import '../requests/widgets/request_card.dart';

/// P-09 Dashboard (Home tab of Needora Pro).
class ProDashboardView extends GetView<ProDashboardController> {
  const ProDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = controller.online.value;
      return NPage(
        title: '${controller.greeting}, ${controller.firstName}',
        subtitle: online ? 'You are online and ready for work' : 'You are offline right now',
        showBack: false,
        leading: _onlineSwitch(online),
        trailing: _avatar(),
        bottom: PrimaryButton(
          label: 'Open requests',
          icon: Icons.notifications_none_rounded,
          onTap: controller.openRequests,
        ),
        body: [
          _earningsCard(),
          const SizedBox(height: 14),
          _kpis(),
          if (online) ..._requestsSection() else ...[
            const SizedBox(height: 16),
            const InfoBanner(
              text: 'You are offline. Go online to receive new job requests.',
              tone: Tone.orange,
              icon: Icons.wifi_off_rounded,
            ),
          ],
        ],
      );
    });
  }

  Widget _onlineSwitch(bool online) {
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(online ? 'Online' : 'Offline', style: AppTextStyles.bodyStrong.copyWith(color: Colors.white)),
          Switch(
            value: online,
            onChanged: controller.toggleOnline,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.sparkGreen,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.3),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    return Tooltip(
      message: 'My profile',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: controller.openProfile,
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.blue,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Text(controller.initials, style: AppTextStyles.bodyStrong.copyWith(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _earningsCard() {
    return HeroCard(
      kicker: "Today's earnings",
      value: Fmt.rs(controller.todayEarnings),
      caption: '${controller.completedCount} ${controller.completedCount == 1 ? 'job' : 'jobs'} completed · ${controller.pendingCount} cash pending',
      child: Column(
        children: [
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: _weekTotal()),
              _barChart(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weekTotal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This week', style: AppTextStyles.small.copyWith(color: Colors.white.withValues(alpha: 0.8))),
        const SizedBox(height: 2),
        Text(Fmt.rs(controller.weekEarnings), style: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 20)),
        if (controller.weekChange != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(20)),
            child: Text(controller.weekChange!,
                style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ],
    );
  }

  Widget _barChart() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final values = controller.daily;
    final highest = values.fold<int>(1, (a, b) => b > a ? b : a);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 8 + 36 * values[i] / highest,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: i == values.length - 1 ? 1 : 0.45),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(days[i], style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.8), fontSize: 10)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _kpis() {
    return Row(
      children: [
        Expanded(
          child: StatBox(
            label: 'New requests',
            value: '${controller.requests.length}',
            caption: '${controller.urgentCount} urgent',
            icon: Icons.notifications_none_rounded,
            onTap: controller.openRequests,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatBox(
            label: 'Active job',
            value: '${controller.activeCount}',
            caption: controller.activeCaption,
            icon: Icons.build_outlined,
            tone: Tone.green,
            onTap: controller.openActiveJob,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatBox(
            label: 'Trust score',
            value: '${controller.trustScore}',
            caption: controller.ratingText,
            icon: Icons.verified_user_outlined,
            tone: Tone.teal,
            onTap: controller.openTrust,
          ),
        ),
      ],
    );
  }

  List<Widget> _requestsSection() {
    final list = controller.topRequests;
    return [
      SectionTitle(
        'New requests (${controller.requests.length})',
        action: 'View all',
        onAction: controller.openRequests,
        top: 18,
      ),
      if (list.isEmpty)
        const EmptyState(
          icon: Icons.notifications_none_rounded,
          title: 'No new requests',
          message: 'New jobs near you will show up here.',
        ),
      for (final r in list) RequestCard(request: r, showTimer: true, onTap: () => controller.openRequest(r)),
    ];
  }
}
