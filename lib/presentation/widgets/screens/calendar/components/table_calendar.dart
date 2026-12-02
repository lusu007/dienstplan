import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart' as tc;
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/builders/calendar_day_builders.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/calendar_day_rendering_data.dart';
import 'package:dienstplan/core/constants/calendar_config.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/utils/calendar_layout_utils.dart';

/// Month-only table calendar that fills the available height and scrolls
/// vertically when its content needs more room.
///
/// [onDaySelected] is fired after the coordinator has been updated so the
/// parent can trigger UI reactions (e.g. opening the schedules dialog).
class CalendarTable extends ConsumerWidget {
  static const double _minimumFullRowHeight = 70.0;
  static const double _minimumCompactRowHeight = 48.0;
  static const double _maxRowHeight = 140.0;

  final ValueChanged<DateTime> onPageChanged;
  final ValueChanged<DateTime> onDaySelected;
  final bool useCompactDutyStripes;

  const CalendarTable({
    super.key,
    required this.onPageChanged,
    required this.onDaySelected,
    required this.useCompactDutyStripes,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CalendarTableRenderingData tableData = ref.watch(
      calendarTableRenderingDataProvider,
    );
    final CalendarDayRenderingData dayData = ref.watch(
      calendarDayRenderingDataProvider,
    );
    final DateTime focusedDay = tableData.focusedDay;
    final int weekRows = getWeekRowsForMonth(
      focusedDay,
      starting: CalendarConfig.startingDayOfWeek,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double available = constraints.maxHeight;
        final double minimumRowHeight = _minimumRowHeight(
          context,
          dayData,
          focusedDay,
        );
        final double rowHeight = _resolveRowHeight(
          available,
          weekRows,
          minimumRowHeight,
        );
        final double cellHeight = rowHeight - 4.0; // account for 2px margins

        final String stableCalendarKey = _calendarTableKey(
          focusedDay: focusedDay,
          activeConfigName: tableData.activeConfigName,
          localeLanguageCode: Localizations.localeOf(context).languageCode,
          rowHeight: rowHeight,
        );

        final calendar = RepaintBoundary(
          child: tc.TableCalendar(
            key: ValueKey<String>(stableCalendarKey),
            firstDay: CalendarConfig.firstDay,
            lastDay: CalendarConfig.lastDay,
            focusedDay: focusedDay,
            calendarFormat: tc.CalendarFormat.month,
            availableCalendarFormats: const {tc.CalendarFormat.month: ''},
            availableGestures: tc.AvailableGestures.horizontalSwipe,
            startingDayOfWeek: CalendarConfig.startingDayOfWeek,
            headerVisible: false,
            daysOfWeekHeight: CalendarConfig.kDaysOfWeekRowHeight,
            rowHeight: rowHeight,
            selectedDayPredicate: (day) {
              return tc.isSameDay(tableData.selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) async {
              await ref
                  .read(scheduleCoordinatorProvider.notifier)
                  .selectFocusedDay(
                    selectedDay: selectedDay,
                    focusedDay: focusedDay,
                  );
              onDaySelected(selectedDay);
            },
            onPageChanged: (focusedDay) {
              ref
                  .read(scheduleCoordinatorProvider.notifier)
                  .setFocusedDay(focusedDay);
              onPageChanged(focusedDay);
            },
            calendarBuilders: CalendarDayBuilders.create(
              cellHeight: cellHeight,
              renderingData: dayData,
              useCompactDutyStripes: useCompactDutyStripes,
            ),
            calendarStyle: CalendarConfig.createCalendarStyle(context),
            headerStyle: CalendarConfig.createHeaderStyle(),
            locale: Localizations.localeOf(context).languageCode,
          ),
        );
        final double contentHeight =
            CalendarConfig.kDaysOfWeekRowHeight + weekRows * rowHeight;
        if (available.isFinite && contentHeight > available) {
          return SingleChildScrollView(
            key: ValueKey(
              'calendar-scroll_${focusedDay.year}_${focusedDay.month}',
            ),
            physics: const ClampingScrollPhysics(),
            child: SizedBox(height: contentHeight, child: calendar),
          );
        }
        return calendar;
      },
    );
  }

  double _minimumRowHeight(
    BuildContext context,
    CalendarDayRenderingData data,
    DateTime focusedDay,
  ) {
    final double scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(16) / 16,
    );
    if (useCompactDutyStripes) {
      return _minimumCompactRowHeight * scale;
    }
    var maxPersonalEntries = 0;
    // Adjacent pages are laid out during a horizontal drag, before focus changes.
    for (final offset in [-1, 0, 1]) {
      final first = DateTime(focusedDay.year, focusedDay.month + offset, 1);
      final int leading =
          (first.weekday -
              (CalendarConfig.startingDayOfWeek.index + DateTime.monday)) %
          7;
      final int rows = getWeekRowsForMonth(
        first,
        starting: CalendarConfig.startingDayOfWeek,
      );
      for (var i = 0; i < rows * 7; i++) {
        final day = DateTime(first.year, first.month, first.day - leading + i);
        maxPersonalEntries = math.max(
          maxPersonalEntries,
          data.scheduleLookup?.personalSchedulesForDay(day).length ?? 0,
        );
      }
    }
    return (_minimumFullRowHeight + maxPersonalEntries * 14) * scale;
  }

  double _resolveRowHeight(
    double availableHeight,
    int weekRows,
    double minimumRowHeight,
  ) {
    if (!availableHeight.isFinite || availableHeight <= 0 || weekRows <= 0) {
      return minimumRowHeight;
    }
    final double rawRowHeight =
        (availableHeight - CalendarConfig.kDaysOfWeekRowHeight) / weekRows;
    if (rawRowHeight <= 0) {
      return minimumRowHeight;
    }
    return rawRowHeight.clamp(
      minimumRowHeight,
      math.max(_maxRowHeight, minimumRowHeight),
    );
  }
}

@visibleForTesting
String calendarTableKeyForTesting({
  required DateTime focusedDay,
  required String? activeConfigName,
  required String localeLanguageCode,
  required double rowHeight,
}) {
  return _calendarTableKey(
    focusedDay: focusedDay,
    activeConfigName: activeConfigName,
    localeLanguageCode: localeLanguageCode,
    rowHeight: rowHeight,
  );
}

String _calendarTableKey({
  required DateTime focusedDay,
  required String? activeConfigName,
  required String localeLanguageCode,
  required double rowHeight,
}) {
  return 'cal_${focusedDay.year}_${focusedDay.month}_'
      '${activeConfigName ?? ''}_'
      '${localeLanguageCode}_'
      'rh${rowHeight.toStringAsFixed(1)}';
}
