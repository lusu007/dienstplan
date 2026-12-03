import 'package:dienstplan/core/constants/schedule_constants.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

Schedule _schedule(String config, DateTime date) => Schedule(
  date: date,
  service: 'Test duty',
  dutyGroupId: 'group',
  dutyTypeId: 'duty',
  dutyGroupName: 'Group',
  configName: config,
);

void main() {
  late ScheduleCacheManager cache;
  final start = DateTime(2030, 1, 1);
  final end = DateTime(2030, 1, 31);
  final nextStart = DateTime(2030, 2, 1);
  final nextEnd = DateTime(2030, 2, 28);
  const configs = ['A', 'A_B', 'A_B_C', 'Config with spaces'];

  setUp(() => cache = ScheduleCacheManager());
  tearDown(() => cache.dispose());

  for (final config in configs) {
    test(
      'invalidating $config removes every range and retains other configs',
      () {
        for (final name in configs) {
          cache.setSchedules(start, end, name, [_schedule(name, start)]);
          cache.mergeSchedules(nextStart, nextEnd, name, [
            _schedule(name, nextStart),
          ]);
        }
        expect(cache.getSchedules(start, end, config), isNotNull);
        cache.clearCacheForConfig(config);
        for (final name in configs) {
          final removed = name == config;
          expect(cache.isCached(start, end, name), !removed, reason: name);
          expect(
            cache.isCached(nextStart, nextEnd, name),
            !removed,
            reason: name,
          );
          expect(
            cache.getSchedules(start, end, name),
            removed ? isNull : isNotNull,
            reason: name,
          );
          expect(
            cache.getSchedules(nextStart, nextEnd, name),
            removed ? isNull : isNotNull,
            reason: name,
          );
        }
        expect(cache.getCacheStats()['totalEntries'], (configs.length - 1) * 2);
      },
    );
  }

  test('invalidating an unknown suffix does not remove another config', () {
    cache.setSchedules(start, end, 'A_B', [_schedule('A_B', start)]);
    cache.clearCacheForConfig('B');
    expect(cache.getSchedules(start, end, 'A_B'), isNotNull);
    expect(cache.isCached(start, end, 'A_B'), isTrue);
  });

  test(
    'new snapshots invalidate only overlapping ranges of the same config',
    () {
      final wideEnd = DateTime(2030, 3, 31);
      cache.setSchedules(start, wideEnd, 'A', []);
      cache.setSchedules(start, wideEnd, 'A_B', []);
      cache.setSchedules(DateTime(2030, 4, 1), DateTime(2030, 4, 30), 'A', []);
      final updated = _schedule('A', nextStart);
      cache.setSchedules(nextStart, nextEnd, 'A', [updated]);
      expect(cache.getSchedules(start, wideEnd, 'A'), isNull);
      expect(cache.getSchedules(start, wideEnd, 'A_B'), isEmpty);
      expect(
        cache.getSchedules(DateTime(2030, 4, 1), DateTime(2030, 4, 30), 'A'),
        isEmpty,
      );
      expect(cache.getSchedules(nextStart, nextEnd, 'A'), [updated]);
    },
  );

  test('clearAll removes set and merged entries and cache statistics', () {
    cache.setSchedules(start, end, 'A', [_schedule('A', start)]);
    cache.mergeSchedules(nextStart, nextEnd, 'A_B', [
      _schedule('A_B', nextStart),
    ]);
    cache.clearAll();
    expect(cache.getSchedules(start, end, 'A'), isNull);
    expect(cache.getSchedules(nextStart, nextEnd, 'A_B'), isNull);
    expect(cache.getCacheStats()['totalEntries'], 0);
    expect(cache.getCacheStats()['oldestEntry'], isNull);
    expect(cache.getCacheStats()['newestEntry'], isNull);
  });

  test('invalidating then refilling retains the existing LRU capacity', () {
    for (var i = 0; i < kMaxCacheEntries; i++) {
      cache.setSchedules(start, end, 'config_$i', []);
    }
    cache.clearCacheForConfig('config_0');
    cache.setSchedules(start, end, 'new_config', []);
    expect(cache.getCacheStats()['totalEntries'], kMaxCacheEntries);
    // Touch config_1, so config_2 must be evicted next.
    expect(cache.getSchedules(start, end, 'config_1'), isNotNull);
    cache.setSchedules(start, end, 'overflow_config', []);
    expect(cache.getSchedules(start, end, 'config_1'), isNotNull);
    expect(cache.getSchedules(start, end, 'config_2'), isNull);
    expect(cache.getCacheStats()['totalEntries'], kMaxCacheEntries);
  });

  test('stored and returned lists remain defensive copies', () {
    final schedules = [_schedule('A', start)];
    cache.setSchedules(start, end, 'A', schedules);
    schedules.clear();
    final first = cache.getSchedules(start, end, 'A')!;
    expect(first, hasLength(1));
    first.clear();
    expect(cache.getSchedules(start, end, 'A'), hasLength(1));
  });
}
