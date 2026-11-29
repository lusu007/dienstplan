import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Settings motion is owned entirely by the route, including interrupted pops
/// and cancelled gestures. The backdrop stays stationary while the foreground
/// moves a short, screen-size-independent distance.
class SettingsPageTransition extends StatelessWidget {
  const SettingsPageTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  static const duration = Duration(milliseconds: 240);
  static const reverseDuration = Duration(milliseconds: 200);
  static const double travel = 24;

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  static Widget buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final transition = SettingsPageTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
    final route = ModalRoute.of(context);
    if (Theme.of(context).platform == TargetPlatform.iOS &&
        route is PageRoute) {
      // Retain Flutter's native edge-swipe detection and cancellation. Keep its
      // outer visual transition at rest: the real route drives our motion below.
      return const CupertinoPageTransitionsBuilder().buildTransitions(
        route,
        context,
        kAlwaysCompleteAnimation,
        kAlwaysDismissedAnimation,
        transition,
      );
    }
    return transition;
  }

  static bool _reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.reduceMotionOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  // Use the same mapping in both directions and during gestures. Switching
  // curves at gesture release or during an interrupted push causes jumps.
  static double _progress(double value) => Curves.easeOutCubic.transform(value);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = _reduceMotion(context);
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: SettingsPageMotionScope(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      ),
      builder: (context, child) {
        final covered =
            secondaryAnimation.value >= 1 &&
            !(reduceMotion &&
                secondaryAnimation.status == AnimationStatus.reverse);
        final preview =
            secondaryAnimation.value > 0 ||
            secondaryAnimation.status == AnimationStatus.forward;
        final visible = Visibility(
          visible:
              !covered &&
              (animation.value > 0 ||
                  animation.status == AnimationStatus.forward) &&
              !(reduceMotion && animation.status == AnimationStatus.reverse),
          maintainState: true,
          child: IgnorePointer(
            ignoring: preview,
            child: ExcludeSemantics(excluding: preview, child: child!),
          ),
        );
        // Fading the stationary page exposes the previous page during push/pop.
        // Translation alone cannot reveal it through an opaque backdrop.
        return reduceMotion
            ? visible
            : FadeTransition(
                opacity: animation.drive(
                  CurveTween(curve: Curves.easeOutCubic),
                ),
                child: visible,
              );
      },
    );
  }
}

class SettingsPageMotionScope extends InheritedWidget {
  const SettingsPageMotionScope({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required super.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;

  static Widget wrap(BuildContext context, Widget child) {
    final motion = context
        .dependOnInheritedWidgetOfExactType<SettingsPageMotionScope>();
    if (motion == null || SettingsPageTransition._reduceMotion(context)) {
      return child;
    }
    return AnimatedBuilder(
      animation: Listenable.merge([
        motion.animation,
        motion.secondaryAnimation,
      ]),
      child: child,
      builder: (context, child) {
        final forward = SettingsPageTransition._progress(
          motion.animation.value,
        );
        final backward = SettingsPageTransition._progress(
          motion.secondaryAnimation.value,
        );
        final direction = Directionality.of(context) == TextDirection.rtl
            ? -1.0
            : 1.0;
        return Transform.translate(
          offset: Offset(
            direction *
                SettingsPageTransition.travel *
                (1 - forward - .5 * backward),
            0,
          ),
          child: child,
        );
      },
    );
  }

  @override
  bool updateShouldNotify(SettingsPageMotionScope oldWidget) =>
      animation != oldWidget.animation ||
      secondaryAnimation != oldWidget.secondaryAnimation;
}
