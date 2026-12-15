import '../../../../../custom_widgets/widgets.dart';
import '../../../../model/models.dart';

/// Card on Home for the job that is currently running, with the four
/// progress segments (Accepted, On the way, Arrived, Done).
class ActiveJobCard extends StatelessWidget {
  const ActiveJobCard({super.key, required this.job, required this.pro, required this.progress, required this.onTrack});

  final CustomerJob job;
  final Professional? pro;
  final int progress;
  final VoidCallback onTrack;

  static const _steps = ['Accepted', 'On the way', 'Arrived', 'Done'];

  /// No live ETA from the server yet, so show where the visit stands.
  String get _timeText {
    if (job.status == JobStatus.onTheWay) return job.arrived ? 'Arrived' : 'On the way';
    return job.when;
  }

  @override
  Widget build(BuildContext context) {
    return NCard(
      onTap: onTrack,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (pro != null)
                Avatar(image: pro!.photo, name: pro!.name, size: 50)
              else
                const IconTile(icon: Icons.search_rounded, size: 50),
              const SizedBox(width: 12),
              Expanded(child: _who()),
              _trackPill(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(job.title, style: AppTextStyles.bodyStrong)),
              const Icon(Icons.schedule_rounded, color: AppColors.blue, size: 17),
              const SizedBox(width: 4),
              Text(_timeText, style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _segment(i)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _who() {
    if (pro == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Finding a professional', style: AppTextStyles.bodyStrong),
          Text('Awaiting acceptance', style: AppTextStyles.small),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(child: Text(pro!.name, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyStrong.copyWith(fontSize: 16))),
            const SizedBox(width: 4),
            const Icon(Icons.verified_outlined, color: AppColors.blue, size: 17),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.orange, size: 16),
            const SizedBox(width: 3),
            Flexible(
              child: Text('${pro!.rating} (${pro!.reviews}) · ${pro!.trade}',
                  overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
            ),
          ],
        ),
      ],
    );
  }

  Widget _trackPill() {
    return Material(
      color: AppColors.greenTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTrack,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text('Track', style: AppTextStyles.small.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _segment(int i) {
    final done = i < progress - 1 || (progress == _steps.length && i == _steps.length - 1);
    final current = i == progress - 1 && progress < _steps.length;
    final color = done ? AppColors.green : (current ? AppColors.blue : AppColors.border);
    final textColor = done ? AppColors.green : (current ? AppColors.blue : AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 6),
        Text(
          _steps[i],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(fontSize: 11, color: textColor, fontWeight: done || current ? FontWeight.w500 : FontWeight.w400),
        ),
      ],
    );
  }
}
