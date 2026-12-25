import 'package:material_ui/material_ui.dart';

import 'appliance.dart';
import 'motion.dart';
import 'theme.dart';

/// One appliance on the home screen, with its own best start time and price.
class ApplianceRow extends StatelessWidget {
  const ApplianceRow({
    super.key,
    required this.appliance,
    required this.runMinutes,
    required this.day,
    required this.time,
    required this.price,
    required this.isSelected,
    required this.onTap,
  });

  final Appliance appliance;
  final int runMinutes;
  final String? day;
  final String? time;
  final String? price;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cornerRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.medium,
            vertical: Spacing.small,
          ),
          child: Row(
            children: [
              Icon(
                appliance.icon,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: Spacing.medium),
              Expanded(child: _buildTexts(context)),
              const SizedBox(width: Spacing.small),
              // Always takes up space, so the prices stay in line.
              SizedBox(
                width: iconSize,
                child: isSelected ? const DrawnCheckmark() : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTexts(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final mainColor = isSelected ? colors.primary : colors.onSurface;
    final smallStyle = textTheme.bodyMedium!.copyWith(
      color: isSelected ? colors.primary : colors.onSurfaceVariant,
    );

    // Large text needs as much space as a narrower screen.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width / textScale < narrowScreenWidth;

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appliance.label,
          style: textTheme.bodyLarge!.copyWith(color: mainColor),
        ),
        Text(formatRunTime(runMinutes), style: smallStyle),
      ],
    );
    final result = Column(
      crossAxisAlignment: isNarrow
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        if (day != null) Text(day!, style: smallStyle),
        if (time != null)
          Text(time!, style: textTheme.titleMedium!.copyWith(color: mainColor)),
        if (price != null) Text(price!, style: smallStyle),
      ],
    );

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [name, result],
      );
    }
    return Row(
      children: [
        Expanded(child: name),
        const SizedBox(width: Spacing.small),
        result,
      ],
    );
  }
}
