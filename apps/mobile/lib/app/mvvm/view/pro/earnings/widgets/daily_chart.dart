import '../../../../../custom_widgets/widgets.dart';

/// Seven bars for Monday to Sunday. The best day is drawn in blue.
class DailyChart extends StatelessWidget {
  const DailyChart({super.key, required this.values});

  final List<int> values;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _barArea = 96.0;

  @override
  Widget build(BuildContext context) {
    final top = values.fold<int>(1, (a, b) => b > a ? b : a);
    return NCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily earnings', style: AppTextStyles.h3.copyWith(fontSize: 16)),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length && i < 7; i++)
                Expanded(child: _bar(values[i], top, i)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(int value, int top, int i) {
    final best = value == top;
    final height = (value / top * _barArea).clamp(30.0, _barArea);
    return Tooltip(
      message: Fmt.rs(value),
      child: Column(
        children: [
          Container(
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: best ? AppColors.blue : const Color(0xFFDCE8FC),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(_days[i], style: AppTextStyles.caption.copyWith(color: AppColors.slate)),
        ],
      ),
    );
  }
}
