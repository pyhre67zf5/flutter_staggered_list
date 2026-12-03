import 'package:flutter/widgets.dart';

/// Applies one row's fade and slide.
///
/// Exposed so callers can reproduce the same motion outside [StaggeredList].
class StaggeredItem extends StatelessWidget {
  /// Creates a row wrapper driven by [animation].
  const StaggeredItem({
    required this.animation,
    required this.offset,
    required this.child,
    super.key,
  });

  /// Progress of this row, from 0 (hidden) to 1 (settled).
  final Animation<double> animation;

  /// Slide start, in fractions of the row size.
  final Offset offset;

  /// Row content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offset,
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
