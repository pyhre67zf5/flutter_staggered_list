/// Staggered entrance animations for Flutter lists.
library;

import 'package:flutter/widgets.dart';

import 'src/stagger_controller.dart';
import 'src/staggered_item.dart';

export 'src/stagger_controller.dart';
export 'src/staggered_item.dart';

/// Slides and fades every row in once, one row after another.
///
/// A single controller drives all rows, so the cost of the animation does not
/// grow with [itemCount] the way one controller per row would. Rows that are
/// scrolled into view after the animation finished appear directly.
///
/// ```dart
/// StaggeredList(
///   itemCount: items.length,
///   itemBuilder: (context, index) => ListTile(title: Text(items[index])),
/// )
/// ```
///
/// [StaggeredList] owns its scroll view: give it a bounded height by placing
/// it in a `Scaffold` body, `Expanded`, or a `SizedBox`.
class StaggeredList extends StatefulWidget {
  /// Creates a staggered list.
  ///
  /// [stagger] is the gap between the start of consecutive rows; keep it
  /// between 40ms and 90ms for feeds. [duration] is the length of a single
  /// row's entrance.
  const StaggeredList({
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.stagger = const Duration(milliseconds: 60),
    this.duration = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
    this.offset = const Offset(0, 0.08),
    this.padding,
    this.physics,
    this.scrollDirection = Axis.vertical,
    this.onReplay,
    super.key,
  });

  /// Number of rows to build.
  final int itemCount;

  /// Builds the content of row [index] without any animation applied.
  final NullableIndexedWidgetBuilder itemBuilder;

  /// Optional handle used to [StaggeredListController.replay] the entrance.
  final StaggeredListController? controller;

  /// Delay between the start of consecutive rows.
  final Duration stagger;

  /// Length of one row's fade and slide.
  final Duration duration;

  /// Curve applied to each row.
  final Curve curve;

  /// Direction and distance, in fractions of the row size, that a row slides
  /// from. Defaults to a subtle rise from below.
  final Offset offset;

  /// Padding forwarded to the underlying [ListView].
  final EdgeInsetsGeometry? padding;

  /// Scroll physics forwarded to the underlying [ListView].
  final ScrollPhysics? physics;

  /// Scroll axis; [Axis.horizontal] flips the default slide direction only
  /// when [offset] is left at its default.
  final Axis scrollDirection;

  /// Called whenever a replay starts, including the automatic one in
  /// [initState]. Useful for analytics or haptics.
  final VoidCallback? onReplay;

  @override
  State<StaggeredList> createState() => _StaggeredListState();
}

class _StaggeredListState extends State<StaggeredList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _totalDuration);
    widget.controller?.attach(_replay);
    _controller.forward();
    widget.onReplay?.call();
  }

  @override
  void didUpdateWidget(covariant StaggeredList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(_replay);
      widget.controller?.attach(_replay);
    }
    _controller.duration = _totalDuration;
    final rowsChanged = oldWidget.itemCount != widget.itemCount;
    if (rowsChanged && !_controller.isAnimating) {
      _replay();
    }
  }

  @override
  void dispose() {
    widget.controller?.detach(_replay);
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    if (!mounted) {
      return;
    }
    widget.onReplay?.call();
    _controller.forward(from: 0);
  }

  Duration get _totalDuration {
    final gaps = widget.itemCount < 2 ? 0 : widget.itemCount - 1;
    return widget.duration + widget.stagger * gaps;
  }

  Animation<double> _animationFor(int index) {
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0 || index >= widget.itemCount) {
      return kAlwaysCompleteAnimation;
    }
    final begin = (widget.stagger.inMilliseconds * index) / totalMs;
    final end = begin + widget.duration.inMilliseconds / totalMs;
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(
        begin.clamp(0.0, 1.0),
        end.clamp(0.0, 1.0),
        curve: widget.curve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final offset = widget.offset;

    return ListView.builder(
      padding: widget.padding,
      physics: widget.physics,
      scrollDirection: widget.scrollDirection,
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        final child = widget.itemBuilder(context, index);
        if (child == null || reduceMotion) {
          return child;
        }
        return StaggeredItem(
          animation: _animationFor(index),
          offset: offset,
          child: child,
        );
      },
    );
  }
}
