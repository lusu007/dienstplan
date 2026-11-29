import '../support/app_test_builder.dart';

import 'package:dienstplan/presentation/widgets/common/settings_page_transition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _foreground = ValueKey('foreground');

Widget _page(String title, {Widget? content}) => Scaffold(
  body: Builder(
    builder: (context) => SettingsPageMotionScope.wrap(
      context,
      SizedBox.expand(
        key: ValueKey(title),
        child: Column(children: [Text(title), ?content]),
      ),
    ),
  ),
);

PageRoute<void> _route(Widget child) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 240),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (_, _, _) => child,
  transitionsBuilder: SettingsPageTransition.buildTransition,
);

void main() {
  testWidgets('a completed route has no delayed entrance animation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: appTestBuilder(),
        home: SettingsPageTransition(
          animation: kAlwaysCompleteAnimation,
          secondaryAnimation: kAlwaysDismissedAnimation,
          child: _page('Ready'),
        ),
      ),
    );
    expect(tester.getTopLeft(find.byKey(const ValueKey('Ready'))).dx, 0);
    expect(tester.binding.transientCallbackCount, 0);
  });

  for (final direction in TextDirection.values) {
    testWidgets('foreground motion is bounded in pixels in $direction', (
      tester,
    ) async {
      final progress = ValueNotifier<double>(0);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: appTestBuilder(
            builder: (_, child) =>
                Directionality(textDirection: direction, child: child!),
          ),
          home: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (_, value, _) => SettingsPageTransition(
              animation: AlwaysStoppedAnimation(value),
              secondaryAnimation: kAlwaysDismissedAnimation,
              child: Builder(
                builder: (context) => SettingsPageMotionScope.wrap(
                  context,
                  const SizedBox.expand(key: _foreground),
                ),
              ),
            ),
          ),
        ),
      );
      final sign = direction == TextDirection.rtl ? -1 : 1;
      expect(tester.getTopLeft(find.byKey(_foreground)).dx, sign * 24);
      progress.value = .5;
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(_foreground)).dx.abs(),
        inExclusiveRange(0, 24),
      );
      progress.value = 1;
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(_foreground)).dx, 0);
    });
  }

  testWidgets(
    'push and pop keep the destination painted and retain form state',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          builder: appTestBuilder(),
          home: const Scaffold(body: Text('Calendar')),
        ),
      );
      navigator.currentState!.push(
        _route(_page('Overview', content: const TextField())),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Retained');
      final field = tester.state(find.byType(TextField));
      navigator.currentState!.push(_route(_page('Category')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Retained'), findsOneWidget);
      final fades = tester.widgetList<FadeTransition>(
        find.byType(FadeTransition),
      );
      expect(
        fades.any((fade) => fade.opacity.value > 0 && fade.opacity.value < 1),
        isTrue,
      );
      // A painted preview must not accept input or contribute duplicate semantics.
      final preview = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(IgnorePointer),
      );
      expect(
        tester.widgetList<IgnorePointer>(preview).any((w) => w.ignoring),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('Retained'), findsNothing);
      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('Retained'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(identical(tester.state(find.byType(TextField)), field), isTrue);
      expect(find.text('Retained'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('back during entrance reverses from the visible position', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        builder: appTestBuilder(),
        home: const SizedBox(),
      ),
    );
    navigator.currentState!.push(_route(_page('Category')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final before = tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx;
    navigator.currentState!.pop();
    await tester.pump();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx,
      closeTo(before, .01),
    );
    await tester.pump(const Duration(milliseconds: 40));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx,
      greaterThan(before),
    );
    await tester.pumpAndSettle();
    expect(find.text('Category'), findsNothing);
  });

  testWidgets('iOS edge back can be cancelled and then committed', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: ThemeData(platform: TargetPlatform.iOS),
        builder: appTestBuilder(),
        home: const Scaffold(body: Text('Calendar')),
      ),
    );
    navigator.currentState!.push(_route(_page('Overview')));
    await tester.pumpAndSettle();
    navigator.currentState!.push(_route(_page('Category')));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(const Offset(1, 200));
    await gesture.moveBy(const Offset(150, 0));
    await tester.pump();
    expect(navigator.currentState!.userGestureInProgress, isTrue);
    expect(find.text('Overview'), findsOneWidget);
    final during = tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx;
    expect(during, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pump();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx,
      closeTo(during, .01),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const ValueKey('Category'))).dx, 0);
    await tester.dragFrom(const Offset(1, 200), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(find.text('Category'), findsNothing);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('reduced motion reveals the previous page immediately on Back', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        builder: appTestBuilder(
          builder: (_, child) => MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
        home: const Scaffold(body: Text('Calendar')),
      ),
    );
    navigator.currentState!.push(_route(_page('Overview')));
    await tester.pumpAndSettle();
    navigator.currentState!.push(_route(_page('Category')));
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pump();
    expect(find.text('Category'), findsNothing);
    expect(find.text('Overview'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  for (final data in [
    const MediaQueryData(disableAnimations: true),
    const MediaQueryData(reduceMotion: true),
    const MediaQueryData(accessibleNavigation: true),
  ]) {
    testWidgets(
      'accessibility motion setting keeps live content stationary: $data',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: appTestBuilder(
              builder: (_, child) => MediaQuery(data: data, child: child!),
            ),
            home: SettingsPageTransition(
              animation: const AlwaysStoppedAnimation(.5),
              secondaryAnimation: kAlwaysDismissedAnimation,
              child: _page('Accessible'),
            ),
          ),
        );
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('Accessible'))).dx,
          0,
        );
        expect(
          find.descendant(
            of: find.byType(SettingsPageTransition),
            matching: find.byType(FadeTransition),
          ),
          findsNothing,
        );
        expect(tester.binding.transientCallbackCount, 0);
      },
    );
  }
}
