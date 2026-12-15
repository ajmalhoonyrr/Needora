import '../../../../../custom_widgets/widgets.dart';
import '../../../../view_model/customer/request/safety_alert_controller.dart';

/// Precaution steps in the same style as StepTimeline, but each step can
/// be tapped to mark it done.
class PrecautionList extends StatelessWidget {
  const PrecautionList({super.key, required this.steps, required this.done, required this.current, required this.onTap});

  final List<Precaution> steps;
  final Set<int> done;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        children: [for (var i = 0; i < steps.length; i++) _item(i)],
      ),
    );
  }

  Widget _item(int i) {
    final isDone = done.contains(i);
    final isCurrent = i == current;
    final last = i == steps.length - 1;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onTap(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  _dot(isDone, isCurrent),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: isDone ? AppColors.green : AppColors.border,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16, top: 1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].title,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: isDone || isCurrent ? AppColors.navy : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(steps[i].detail, style: AppTextStyles.small.copyWith(color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(bool isDone, bool isCurrent) {
    if (isDone) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
      );
    }
    if (isCurrent) {
      return Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.blue, width: 2.2)),
        child: Container(width: 11, height: 11, decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle)),
      );
    }
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(color: Color(0xFFEEF1F5), shape: BoxShape.circle),
    );
  }
}
