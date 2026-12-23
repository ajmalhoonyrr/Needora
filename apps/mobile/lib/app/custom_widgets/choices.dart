import '../config/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'cards.dart';

/// Wrap of pill chips. Pass [selected] as a set of indexes; for single
/// choice just keep one index in it.
class ChipGroup extends StatelessWidget {
  const ChipGroup({super.key, required this.options, required this.selected, required this.onTap});

  final List<String> options;
  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < options.length; i++)
          PillChip(label: options[i], selected: selected.contains(i), onTap: () => onTap(i)),
      ],
    );
  }
}

class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.blue : AppColors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.blue : AppColors.border, width: 1.2)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: AppTextStyles.small.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : AppColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable card with a radio on the right (payment methods, reasons ...).
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tone = Tone.blue,
    this.softIcon = false,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Tone tone;
  final bool softIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected ? const Color(0xFFF1F6FF) : AppColors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: subtitle == null && icon == null ? 16 : 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.blue : AppColors.border, width: selected ? 1.8 : 1.2),
            ),
            child: Row(
              children: [
                if (icon != null) ...[IconTile(icon: icon!, tone: tone, soft: softIcon, size: 44), const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.bodyStrong),
                      if (subtitle != null) Text(subtitle!, style: AppTextStyles.small),
                    ],
                  ),
                ),
                RadioDot(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? AppColors.blue : const Color(0xFFB8C2CF), width: 2),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(width: 12, height: 12, decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle))
          : null,
    );
  }
}

/// Plain radio row used inside bottom sheets (light grey fill, radio on the left).
class SheetOption extends StatelessWidget {
  const SheetOption({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? AppColors.blueTint : AppColors.field,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                RadioDot(selected: selected),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.navy, fontSize: 16))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Title + subtitle with a switch. Customer screens use blue, Pro screens green.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.activeColor = AppColors.blue,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color activeColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          // the text works like the switch, it is the bigger target
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onChanged == null ? null : () => onChanged!(!value),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyStrong),
                  if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: AppTextStyles.small)],
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: activeColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD5DCE5),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

/// Several toggles inside one card with dividers (customer style).
class ToggleCard extends StatelessWidget {
  const ToggleCard({super.key, required this.rows});

  final List<ToggleRow> rows;

  @override
  Widget build(BuildContext context) {
    return NCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFEDF1F6)),
            rows[i],
          ],
        ],
      ),
    );
  }
}

enum StepStatus { done, current, pending }

class TimelineStep {
  const TimelineStep(this.title, this.subtitle, this.state);

  final String title;
  final String subtitle;
  final StepStatus state;
}

/// Vertical status timeline: green tick for done, blue ring for current,
/// grey dot for pending.
class StepTimeline extends StatelessWidget {
  const StepTimeline({super.key, required this.steps, this.card = true});

  final List<TimelineStep> steps;
  final bool card;

  @override
  Widget build(BuildContext context) {
    final list = Column(
      children: [
        for (var i = 0; i < steps.length; i++) _item(steps[i], i == steps.length - 1),
      ],
    );
    if (!card) return list;
    return NCard(padding: const EdgeInsets.fromLTRB(16, 16, 16, 6), child: list);
  }

  Widget _item(TimelineStep step, bool last) {
    final pending = step.state == StepStatus.pending;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _dot(step.state),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: step.state == StepStatus.done ? AppColors.green : const Color(0xFFE2E8F0),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14, top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title,
                      style: AppTextStyles.bodyStrong.copyWith(color: pending ? AppColors.muted : AppColors.navy)),
                  const SizedBox(height: 2),
                  Text(step.subtitle, style: AppTextStyles.small.copyWith(color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(StepStatus state) {
    switch (state) {
      case StepStatus.done:
        return Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
        );
      case StepStatus.current:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.blue, width: 2.2)),
          alignment: Alignment.center,
          child: Container(width: 11, height: 11, decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle)),
        );
      case StepStatus.pending:
        return Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: Color(0xFFEEF1F5), shape: BoxShape.circle),
        );
    }
  }
}
