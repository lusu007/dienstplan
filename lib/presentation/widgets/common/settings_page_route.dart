import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_page_transition.dart';

/// Owns the settings route lifecycle and finishes predictive Back from the
/// user's current progress instead of restarting the departing page at 1.
class SettingsPageRoute<T> extends PageRouteBuilder<T> {
  SettingsPageRoute({
    required Widget child,
    required AutoRoutePage<T> page,
    required bool reduceMotion,
    required this.predictiveBack,
  }) : _page = page,
       super(
         settings: page,
         fullscreenDialog: page.fullscreenDialog,
         maintainState: page.maintainState,
         allowSnapshotting: page.allowSnapshotting,
         opaque: page.opaque,
         transitionDuration: reduceMotion
             ? Duration.zero
             : SettingsPageTransition.duration,
         reverseTransitionDuration: reduceMotion
             ? Duration.zero
             : SettingsPageTransition.reverseDuration,
         pageBuilder: (_, _, _) => Semantics(
           scopesRoute: true,
           explicitChildNodes: true,
           child: child,
         ),
         transitionsBuilder: SettingsPageTransition.buildTransition,
       );

  final AutoRoutePage<T> _page;
  final bool predictiveBack;
  late final _SettingsBackObserver _backObserver = _SettingsBackObserver(this);
  NavigatorState? _gestureNavigator;

  static SettingsPageRoute<T> build<T>(
    BuildContext context,
    Widget child,
    AutoRoutePage<T> page,
  ) => SettingsPageRoute<T>(
    child: child,
    page: page,
    reduceMotion:
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.accessibleNavigationOf(context),
    predictiveBack: Theme.of(context).platform == TargetPlatform.android,
  );

  @override
  void install() {
    super.install();
    _page.routeData.setAnimation(animation);
    if (predictiveBack) WidgetsBinding.instance.addObserver(_backObserver);
  }

  @override
  void handleStartBackGesture({double progress = 0}) {
    super.handleStartBackGesture(progress: progress);
    _gestureNavigator = navigator;
  }

  @override
  void handleCommitBackGesture() {
    if (isCurrent) navigator?.pop();
    _stopWhenSettled();
  }

  @override
  void handleCancelBackGesture() {
    if (isCurrent) controller?.forward();
    _stopWhenSettled();
  }

  void _stopWhenSettled() {
    if (controller?.isAnimating ?? false) {
      controller!.addStatusListener(_gestureStatusChanged);
    } else {
      _stopGesture();
    }
  }

  void _gestureStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _stopGesture();
    }
  }

  void _stopGesture() {
    controller?.removeStatusListener(_gestureStatusChanged);
    final owner = _gestureNavigator;
    _gestureNavigator = null;
    owner?.didStopUserGesture();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_backObserver);
    _stopGesture();
    super.dispose();
  }
}

class _SettingsBackObserver with WidgetsBindingObserver {
  _SettingsBackObserver(this.route);
  final SettingsPageRoute<dynamic> route;

  @override
  bool handleStartBackGesture(PredictiveBackEvent event) {
    if (event.isButtonEvent || !route.isCurrent || !route.popGestureEnabled) {
      return false;
    }
    route.handleStartBackGesture(progress: 1 - event.progress);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent event) =>
      route.handleUpdateBackGestureProgress(progress: 1 - event.progress);

  @override
  void handleCancelBackGesture() => route.handleCancelBackGesture();

  @override
  void handleCommitBackGesture() => route.handleCommitBackGesture();
}
