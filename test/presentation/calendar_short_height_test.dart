import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/domain/entities/duty_type.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/calendar_view/calendar_split_pointer_listener.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/calendar_day_rendering_data.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/calendar_day_schedule_lookup.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/table_calendar.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/date_selector/animated_calendar_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_test_builder.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('compact rows fit partner and personal stripes at $scale', (
      tester,
    ) async {
      await _pumpCalendar(
        tester,
        compact: true,
        partner: true,
        personalCount: 12,
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });
  }
  for (final next in [false, true]) {
    testWidgets(
      'partial swipe fits the dense ${next ? 'next' : 'previous'} month',
      (tester) async {
        await _pumpCalendar(
          tester,
          personalCount: 12,
          personalDay: DateTime(2026, next ? 4 : 2, 15),
        );
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(CalendarTable)),
        );
        await gesture.moveBy(Offset(next ? -35 : 35, 0));
        await tester.pump();
        await gesture.moveBy(Offset(next ? -130 : 130, 0));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await gesture.cancel();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'short six-week month keeps dates and all badges inside their rows at $scale',
      (tester) async {
        await _pumpCalendar(tester, scale: scale);
        final day = _day(DateTime(2026, 3, 1));
        final bounds = tester.getRect(day);
        final texts = find.descendant(of: day, matching: find.byType(Text));
        expect(
          find.descendant(of: day, matching: find.text('Früh')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: day, matching: find.text('Termin 3')),
          findsOneWidget,
        );
        for (final element in texts.evaluate()) {
          final rect = tester.getRect(
            find.byElementPredicate(
              (candidate) => identical(candidate, element),
            ),
          );
          expect(rect.top, greaterThanOrEqualTo(bounds.top));
          expect(rect.bottom, lessThanOrEqualTo(bounds.bottom));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'scrolling a short month preserves split gesture, month paging and day selection',
    (tester) async {
      var splitRequests = 0;
      DateTime? selected;
      DateTime? paged;
      await _pumpCalendar(
        tester,
        onSplit: () => splitRequests++,
        onSelected: (day) => selected = day,
        onPage: (day) => paged = day,
      );
      await tester.drag(find.byType(CalendarTable), const Offset(0, -1800));
      await tester.pumpAndSettle();
      expect(
        splitRequests,
        0,
        reason: 'Scrolling rows must not switch to the day list',
      );
      final lastDay = _day(DateTime(2026, 3, 31));
      expect(lastDay.hitTestable(), findsOneWidget);
      await tester.tap(lastDay);
      await tester.pumpAndSettle();
      expect((selected?.year, selected?.month, selected?.day), (2026, 3, 31));
      await tester.drag(find.byType(CalendarTable), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(
        splitRequests,
        1,
        reason: 'The upward edge gesture still opens the day list',
      );
      await tester.drag(find.byType(CalendarTable), const Offset(-650, 0));
      await tester.pumpAndSettle();
      expect(paged?.month, 4);
      expect(
        tester
            .state<ScrollableState>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              ),
            )
            .position
            .pixels,
        0,
        reason: 'A new month starts at its first week',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'compact short month scrolls before exiting split mode at its upper edge',
    (tester) async {
      var exits = 0;
      await _pumpCalendar(tester, compact: true, onSplit: () => exits++);
      await tester.drag(find.byType(CalendarTable), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CalendarTable), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(exits, 0);
      await tester.drag(find.byType(CalendarTable), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(exits, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a tall month keeps the original unscrolled split gesture', (
    tester,
  ) async {
    var requests = 0;
    await _pumpCalendar(tester, height: 760, onSplit: () => requests++);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
      findsNothing,
    );
    await tester.drag(find.byType(CalendarTable), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(tester.takeException(), isNull);
  });
}

Finder _day(DateTime day) => find.byWidgetPredicate(
  (widget) =>
      widget is AnimatedCalendarDay &&
      widget.day.year == day.year &&
      widget.day.month == day.month &&
      widget.day.day == day.day,
);

Future<void> _pumpCalendar(
  WidgetTester tester, {
  double scale = 1,
  double height = 160,
  bool compact = false,
  bool partner = false,
  int personalCount = 3,
  DateTime? personalDay,
  VoidCallback? onSplit,
  ValueChanged<DateTime>? onSelected,
  ValueChanged<DateTime>? onPage,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(800, height > 320 ? height + 80 : 400);
  addTearDown(tester.view.reset);
  final start = DateTime(2026, 2, 23);
  final schedules = [
    for (var i = 0; i < 42; i++)
      Schedule(
        date: start.add(Duration(days: i)),
        service: 'Frühdienst',
        dutyGroupId: 'A',
        dutyTypeId: 'early',
        dutyGroupName: 'A',
        configName: 'main',
      ),
    for (var i = 1; i <= personalCount; i++)
      Schedule(
        date: personalDay ?? DateTime(2026, 3, 1),
        service: 'Termin $i',
        dutyGroupId: '',
        dutyTypeId: '',
        dutyGroupName: '',
        configName: '',
        isUserDefined: true,
        personalEntryId: 'short-height-$i',
      ),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        scheduleCoordinatorProvider.overrideWith(_Schedule.new),
        calendarDayRenderingDataProvider.overrideWithValue(
          CalendarDayRenderingData(
            scheduleLookup: CalendarDayScheduleLookup(schedules),
            activeConfigName: 'main',
            preferredDutyGroup: 'A',
            myDutyGroup: 'A',
            partnerConfigName: partner ? 'main' : null,
            partnerDutyGroup: partner ? 'A' : null,
            isPartnerVisible: partner,
            partnerAccentColorValue: null,
            myAccentColorValue: null,
            holidayAccentColorValue: null,
            activeDutyTypes: const {
              'early': DutyType(label: 'Frühdienst', abbr: 'Früh'),
            },
            configs: const [],
            holidaysState: null,
          ),
        ),
      ],
      child: MaterialApp(
        builder: appTestBuilder(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 700,
              height: height,
              child: CalendarSplitPointerListener(
                isSplitLayout: compact,
                onSwipeUpInFull: onSplit,
                onSwipeDownInSplit: onSplit,
                child: CalendarTable(
                  useCompactDutyStripes: compact,
                  onDaySelected: onSelected ?? (_) {},
                  onPageChanged: onPage ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Schedule extends ScheduleCoordinatorNotifier {
  @override
  Future<ScheduleUiState> build() async => ScheduleUiState.initial().copyWith(
    focusedDay: DateTime(2026, 3, 1),
    selectedDay: DateTime(2026, 3, 1),
    activeConfigName: 'main',
  );
  @override
  Future<void> selectFocusedDay({
    required DateTime selectedDay,
    required DateTime focusedDay,
  }) async {
    state = AsyncData(
      state.requireValue.copyWith(
        selectedDay: selectedDay,
        focusedDay: focusedDay,
      ),
    );
  }

  @override
  Future<void> setFocusedDay(DateTime day) async {
    state = AsyncData(state.requireValue.copyWith(focusedDay: day));
  }
}
