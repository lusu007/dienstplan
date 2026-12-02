import 'package:material_ui/material_ui.dart';

/// Detects a dominant vertical pan on the calendar. In full month mode, a
/// clear upward motion asks for [onSwipeUpInFull]. In split mode, a downward
/// motion asks for [onSwipeDownInSplit]. A drag that scrolls calendar rows
/// takes priority; the split gesture remains available at the scroll edge.
class CalendarSplitPointerListener extends StatefulWidget {
  const CalendarSplitPointerListener({
    super.key,
    required this.isSplitLayout,
    this.onSwipeUpInFull,
    this.onSwipeDownInSplit,
    required this.child,
  });

  final bool isSplitLayout;
  final VoidCallback? onSwipeUpInFull;
  final VoidCallback? onSwipeDownInSplit;
  final Widget child;

  @override
  State<CalendarSplitPointerListener> createState() =>
      _CalendarSplitPointerListenerState();
}

class _CalendarSplitPointerListenerState
    extends State<CalendarSplitPointerListener> {
  static const double _distanceThreshold = 64.0;
  double _dx = 0;
  double _dy = 0;
  bool _childScrolled = false;

  void _reset() {
    _dx = 0;
    _dy = 0;
    _childScrolled = false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _reset();
      },
      onPointerMove: (PointerMoveEvent e) {
        _dx += e.delta.dx;
        _dy += e.delta.dy;
      },
      onPointerUp: (_) {
        _onPointerEnd();
      },
      onPointerCancel: (_) {
        _onPointerEnd();
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification &&
              notification.metrics.axis == Axis.vertical &&
              notification.dragDetails != null &&
              notification.scrollDelta != 0) {
            _childScrolled = true;
          }
          return false;
        },
        child: widget.child,
      ),
    );
  }

  void _onPointerEnd() {
    if (_childScrolled) {
      _reset();
      return;
    }
    final bool verticalDominant = _dy.abs() >= _dx.abs() * 1.15;
    if (!verticalDominant) {
      _reset();
      return;
    }
    if (!widget.isSplitLayout) {
      if (_dy < -_distanceThreshold) {
        widget.onSwipeUpInFull?.call();
      }
    } else {
      if (_dy > _distanceThreshold) {
        widget.onSwipeDownInSplit?.call();
      }
    }
    _reset();
  }
}
