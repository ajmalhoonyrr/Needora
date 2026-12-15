import '../../../../../custom_widgets/widgets.dart';
import '../../../../model/models.dart';

/// Job request row used on the dashboard (with a minutes-left pill) and on
/// the Job Requests tab (payout or "Urgent" on the right).
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, required this.onTap, this.showTimer = false});

  final JobRequest request;
  final VoidCallback onTap;
  final bool showTimer;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final soon = r.minutesLeft <= 10;
    var subtitle = '${r.area} · ${r.km} km';
    if (!showTimer && soon) subtitle += ' · ${r.minutesLeft} min left';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(
        title: r.title,
        subtitle: subtitle,
        icon: r.icon,
        tone: r.tone,
        softIcon: true,
        onTap: onTap,
        trailing: showTimer ? _payoutWithTimer(soon) : _payoutOnly(),
      ),
    );
  }

  Widget _payoutOnly() {
    if (request.urgent) {
      return Text('Urgent', style: AppTextStyles.bodyStrong.copyWith(color: AppColors.error));
    }
    return Text(Fmt.rs(request.payout), style: AppTextStyles.bodyStrong.copyWith(color: AppColors.success));
  }

  Widget _payoutWithTimer(bool soon) {
    final color = soon ? AppColors.warning : AppColors.slate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(Fmt.rs(request.payout), style: AppTextStyles.bodyStrong.copyWith(color: AppColors.success)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: soon ? AppColors.warningTint : AppColors.slateTint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule_rounded, size: 13, color: color),
              const SizedBox(width: 4),
              Text('${request.minutesLeft} min left',
                  style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
