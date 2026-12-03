import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_index.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Schedule duty(DateTime date, {String config = 'main', String group = 'a'}) =>
      Schedule(
        date: date,
        service: 'Frueh',
        dutyGroupId: group,
        dutyTypeId: 'F',
        dutyGroupName: group,
        configName: config,
      );

  for (final month in [3, 10]) {
    for (final utc in [false, true]) {
      test('complete month $month with ${utc ? 'UTC' : 'local'} dates '
          'is covered across a clock change', () {
        final index = ScheduleIndex.withSchedules([
          for (int day = 1; day <= 31; day++)
            for (final group in ['a', 'b'])
              duty(
                utc
                    ? DateTime.utc(2026, month, day)
                    : DateTime(2026, month, day),
                group: group,
              ),
        ]);
        expect(
          index.hasDataForRange(
            'main',
            DateTime(2026, month, 1),
            DateTime(2026, month, 31),
          ),
          isTrue,
        );
      });
    }
  }

  test('two loaded month islands do not cover the month between them', () {
    final index = ScheduleIndex.withSchedules([
      for (final month in [5, 7])
        for (int day = 1; day <= DateTime(2028, month + 1, 0).day; day++)
          duty(DateTime.utc(2028, month, day)),
      for (int day = 1; day <= 30; day++)
        duty(DateTime.utc(2028, 6, day), config: 'partner'),
    ]);
    expect(
      index.hasDataForRange(
        'main',
        DateTime(2028, 6, 1),
        DateTime(2028, 6, 30),
      ),
      isFalse,
    );
    expect(
      index.hasDataForRange(
        'partner',
        DateTime(2028, 6, 1),
        DateTime(2028, 6, 30),
      ),
      isTrue,
    );
  });

  test('a missing calendar date is not hidden by multiple groups', () {
    final index = ScheduleIndex.withSchedules([
      duty(DateTime.utc(2028, 6, 1)),
      duty(DateTime.utc(2028, 6, 1), group: 'b'),
      duty(DateTime(2028, 6, 3)),
      duty(DateTime(2028, 6, 3), group: 'b'),
    ]);
    expect(
      index.hasDataForRange('main', DateTime(2028, 6, 1), DateTime(2028, 6, 3)),
      isFalse,
    );
  });

  group('ScheduleIndex', () {
    test('hasDataForRange is false after clear and for unknown config', () {
      final ScheduleIndex index = ScheduleIndex.withSchedules(<Schedule>[
        Schedule(
          date: DateTime(2026, 5, 4),
          service: 'Frueh',
          dutyGroupId: 'a',
          dutyTypeId: 'F',
          dutyGroupName: 'A',
          configName: 'main',
        ),
      ]);

      expect(
        index.hasDataForRange(
          'other',
          DateTime(2026, 5, 4),
          DateTime(2026, 5, 4),
        ),
        isFalse,
      );

      index.clear();

      expect(
        index.hasDataForRange(
          'main',
          DateTime(2026, 5, 4),
          DateTime(2026, 5, 4),
        ),
        isFalse,
      );
    });
  });
}
