import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/date_selector/calendar_date_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_test_builder.dart';

Future<void> openPicker(
  WidgetTester tester, {
  ValueNotifier<MediaQueryData>? accessibility,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: appTestBuilder(
          builder: (context, child) => accessibility == null
              ? child!
              : ValueListenableBuilder<MediaQueryData>(
                  valueListenable: accessibility,
                  builder: (context, preferences, _) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      disableAnimations: preferences.disableAnimations,
                      reduceMotion: preferences.reduceMotion,
                      accessibleNavigation: preferences.accessibleNavigation,
                    ),
                    child: child!,
                  ),
                ),
        ),
        home: Scaffold(
          body: Center(
            child: CalendarDateSelector(
              currentDate: DateTime(2026, 12, 3),
              locale: const Locale('de'),
              onDateSelected: (_) => fail('Paging must not select a date'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Dezember 2026'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  testWidgets('year arrow tooltips describe paging within the open picker', (
    tester,
  ) async {
    await openPicker(tester);
    expect(find.byTooltip('Vorheriges Jahr'), findsOneWidget);
    expect(find.byTooltip('Nächstes Jahr'), findsOneWidget);

    await tester.tap(find.byTooltip('Nächstes Jahr'));
    await tester.pumpAndSettle();
    expect(find.text('2027'), findsOneWidget);
    expect(find.byType(CalendarDateSelector), findsOneWidget);

    await tester.tap(find.byTooltip('Vorheriges Jahr'));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('year range arrow tooltips describe twelve-year paging', (
    tester,
  ) async {
    await openPicker(tester);
    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    expect(find.text('2018 – 2029'), findsOneWidget);
    expect(find.byTooltip('Vorheriger Jahresbereich'), findsOneWidget);
    expect(find.byTooltip('Nächster Jahresbereich'), findsOneWidget);

    await tester.tap(find.byTooltip('Nächster Jahresbereich'));
    await tester.pumpAndSettle();
    expect(find.text('2030 – 2041'), findsOneWidget);

    await tester.tap(find.byTooltip('Vorheriger Jahresbereich'));
    await tester.pumpAndSettle();
    expect(find.text('2018 – 2029'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final preference in {
    'normal motion': const MediaQueryData(),
    'disabled animations': const MediaQueryData(disableAnimations: true),
    'reduced motion': const MediaQueryData(reduceMotion: true),
    'accessible navigation': const MediaQueryData(accessibleNavigation: true),
  }.entries) {
    for (final yearRange in [false, true]) {
      testWidgets(
        '${yearRange ? 'year range' : 'year'} paging respects ${preference.key} changed while open',
        (tester) async {
          final preferences = ValueNotifier(const MediaQueryData());
          await openPicker(tester, accessibility: preferences);
          if (yearRange) {
            await tester.tap(find.text('2026'));
            await tester.pumpAndSettle();
          }
          preferences.value = preference.value;
          await tester.pump();

          final reduceMotion = preference.key != 'normal motion';
          final directions = yearRange
              ? ['Nächster Jahresbereich', 'Vorheriger Jahresbereich']
              : ['Nächstes Jahr', 'Vorheriges Jahr'];
          final destinations = yearRange
              ? ['2030 – 2041', '2018 – 2029']
              : ['2027', '2026'];
          for (var index = 0; index < directions.length; index++) {
            await tester.tap(find.byTooltip(directions[index]));
            await tester.pump();
            final pager = tester.widget<PageView>(find.byType(PageView));
            expect(
              pager.controller!.position.isScrollingNotifier.value,
              !reduceMotion,
              reason: 'Reduced motion must not start a sliding page animation',
            );
            if (reduceMotion) {
              expect(find.text(destinations[index]), findsOneWidget);
            }
            await tester.pumpAndSettle();
            expect(find.text(destinations[index]), findsOneWidget);
          }
          await tester.pumpWidget(const SizedBox.shrink());
          preferences.dispose();
        },
      );
    }
  }
}
