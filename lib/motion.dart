import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// No animation when the system asks for reduced motion.
Duration _animationTime(BuildContext context) {
  final isReduced =
      MediaQuery.of(context).disableAnimations ||
      MediaQuery.of(context).reduceMotion;
  return isReduced ? Duration.zero : motionTime;
}

/// When the text changes, the old text rolls up and the new one follows.
class RollingText extends StatelessWidget {
  const RollingText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: _animationTime(context),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          // New text comes from below. Old text leaves at the top.
          final isNew = child.key == ValueKey(text);
          final outside = Offset(0, isNew ? 1 : -1);
          return SlideTransition(
            position: Tween(
              begin: outside,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
        // The key tells AnimatedSwitcher that the text is a different one.
        child: Text(text, key: ValueKey(text), style: style),
      ),
    );
  }
}

/// Uncovers a checkmark from left to right, as if it were being drawn.
class DrawnCheckmark extends StatelessWidget {
  const DrawnCheckmark({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: iconSize,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: _animationTime(context),
        builder: (context, visiblePart, icon) => Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: visiblePart,
              heightFactor: 1,
              child: icon,
            ),
          ),
        ),
        child: Icon(
          Icons.check_outlined,
          size: iconSize,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Opens a screen without the usual page animation.
class InstantPageRoute<T> extends MaterialPageRoute<T> {
  InstantPageRoute({required super.builder});

  @override
  Duration get transitionDuration => Duration.zero;
}
