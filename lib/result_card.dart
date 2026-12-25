import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'theme.dart';

/// The answer the user came for, with the start time in large text.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.label,
    required this.time,
    this.price,
    this.comparison,
    required this.details,
  });

  final String label;
  final String time;
  final String? price;
  final String? comparison;
  final String details;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final smallStyle = textTheme.bodyLarge!.copyWith(color: colors.onPrimary);
    final timeStyle = textTheme.displayLarge!.copyWith(color: colors.onPrimary);

    return Container(
      constraints: const BoxConstraints(minHeight: resultCardHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.medium,
        vertical: Spacing.large,
      ),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(cornerRadius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: smallStyle),
          // Shrinks the time if the user has set a very large font size.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RollingText(time, style: timeStyle),
          ),
          // If both parts do not fit on one line, the second one moves down.
          Wrap(
            spacing: Spacing.small / 2,
            children: [
              if (price != null) RollingText(price!, style: smallStyle),
              if (comparison != null)
                RollingText(comparison!, style: smallStyle),
            ],
          ),
          RollingText(details, style: smallStyle),
        ],
      ),
    );
  }
}

/// Has the size and shape of the result card while the prices load.
class ResultPlaceholder extends StatelessWidget {
  const ResultPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading prices',
      child: Container(
        height: resultCardHeight,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
      ),
    );
  }
}
