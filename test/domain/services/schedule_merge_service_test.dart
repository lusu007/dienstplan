import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/services/schedule_merge_service.dart';
import 'package:dienstplan/domain/value_objects/date_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final empty in [false, true]) {
    test('range replacement ${empty ? 'with no rows ' : ''}'
        'preserves neighboring calendar dates', () {
      Schedule entry(DateTime date, {String config = 'own'}) => Schedule(
        date: date,
        service: 'Duty',
        dutyGroupId: 'group',
        dutyGroupName: 'Group',
        dutyTypeId: 'duty',
        configName: config,
      );
      final before = entry(DateTime.utc(2040, 12, 31, 12));
      final first = entry(DateTime.utc(2041, 1, 1));
      final last = entry(DateTime.utc(2041, 1, 31, 23));
      final after = entry(DateTime.utc(2041, 2, 1));
      final partner = entry(DateTime.utc(2041, 1, 1), config: 'partner');
      final replacement = last.copyWith(service: 'Changed duty');
      final actual = ScheduleMergeService().mergeReplacingConfigInRange(
        existing: [before, first, last, after, partner],
        incoming: empty ? [] : [replacement],
        range: DateRange(
          start: DateTime(2041, 1, 1),
          end: DateTime(2041, 1, 31),
        ),
        replaceConfigName: 'own',
      );
      expect(
        actual,
        unorderedEquals([before, after, partner, if (!empty) replacement]),
      );
    });
  }
}
