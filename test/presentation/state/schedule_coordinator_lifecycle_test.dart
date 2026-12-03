import 'dart:async';

import 'package:dienstplan/core/cache/settings_cache.dart';
import 'package:dienstplan/core/di/riverpod_providers.dart';
import 'package:dienstplan/domain/entities/duty_group.dart';
import 'package:dienstplan/domain/entities/duty_schedule_config.dart';
import 'package:dienstplan/domain/entities/duty_type.dart';
import 'package:dienstplan/domain/entities/meta.dart';
import 'package:dienstplan/domain/entities/rhythm.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/repositories/config_repository.dart';
import 'package:dienstplan/domain/repositories/settings_repository.dart';
import 'package:dienstplan/domain/use_cases/ensure_month_schedules_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_configs_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_schedules_use_case.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_notifier.dart';
import 'package:dienstplan/presentation/state/config/config_notifier.dart';
import 'package:dienstplan/presentation/state/partner/partner_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule_data/schedule_data_notifier.dart';
import 'package:dienstplan/presentation/state/schedule_data/schedule_data_ui_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SettingsStore implements SettingsRepository {
  Settings value = const Settings(activeConfigName: 'Plan A', myDutyGroup: '1');
  Completer<void>? saving;

  @override
  Future<Result<Settings?>> getSettings() async => Result.success(value);

  @override
  Future<Result<void>> saveSettings(Settings settings) async {
    await saving?.future;
    value = settings;
    return Result.success(null);
  }

  @override
  Future<Result<void>> clearSettings() async => Result.success(null);
}

class _Configs implements ConfigRepository {
  final configs = [
    for (final name in ['Plan A', 'Plan B'])
      DutyScheduleConfig(
        version: '1',
        meta: Meta(
          name: name,
          description: '',
          startDate: DateTime(2026),
          startWeekDay: 'Monday',
          days: const [],
        ),
        dutyTypes: const {'F': DutyType(label: 'Frühdienst')},
        dutyTypeOrder: const ['F'],
        rhythms: const {
          'r': Rhythm(
            lengthWeeks: 1,
            pattern: [
              ['F'],
            ],
          ),
        },
        dutyGroups: const [
          DutyGroup(id: '1', name: '1', rhythm: 'r', offsetWeeks: 0),
        ],
      ),
  ];

  @override
  Future<Result<List<DutyScheduleConfig>>> getConfigs() async =>
      Result.success(configs);
  @override
  Future<Result<DutyScheduleConfig?>> getDefaultConfig() async =>
      Result.success(configs.first);
  @override
  Future<Result<void>> saveConfig(DutyScheduleConfig config) async =>
      Result.success(null);
  @override
  Future<Result<void>> setDefaultConfig(DutyScheduleConfig config) async =>
      Result.success(null);
}

// Data loading is independent here; keep the coordinator and its auto-dispose
// calendar, config and partner notifiers real, as in the calendar/settings UI.
class _Data extends ScheduleDataNotifier {
  static bool failNext = false;
  static int builds = 0;
  static List<Schedule>? initialSchedules;
  @override
  Future<ScheduleDataUiState> build() async {
    builds++;
    if (failNext) {
      failNext = false;
      return ScheduleDataUiState.initial().copyWith(error: 'Unavailable');
    }
    return ScheduleDataUiState.initial().copyWith(
      schedules:
          initialSchedules ??
          [
            Schedule(
              date: DateTime.now(),
              service: 'Frühdienst',
              dutyGroupId: '1',
              dutyTypeId: 'F',
              dutyGroupName: '1',
              configName: 'Plan A',
            ),
          ],
    );
  }
}

class _Schedules implements GetSchedulesUseCase {
  static final requests = <(DateTime, DateTime)>[];
  static String? failingConfig;
  static Completer<void>? loading;
  static Completer<void>? requestStarted;
  static List<Schedule>? rows;
  @override
  Future<Result<List<Schedule>>> executeForDateRange({
    required DateTime startDate,
    required DateTime endDate,
    String? configName,
  }) async {
    requests.add((startDate, endDate));
    if (requestStarted != null && !requestStarted!.isCompleted) {
      requestStarted!.complete();
    }
    await loading?.future;
    if (configName == failingConfig) throw StateError('offline');
    if (rows != null) {
      final start = DateTime.utc(
        startDate.year,
        startDate.month,
        startDate.day,
      );
      final end = DateTime.utc(endDate.year, endDate.month, endDate.day);
      return Result.success(
        rows!
            .where(
              (schedule) =>
                  schedule.configName == configName &&
                  !schedule.date.isBefore(start) &&
                  !schedule.date.isAfter(end),
            )
            .toList(),
      );
    }
    return Result.success(<Schedule>[
      if (configName == 'Plan A')
        Schedule(
          date: DateTime.now(),
          service: 'Frühdienst',
          dutyGroupId: '1',
          dutyTypeId: 'F',
          dutyGroupName: '1',
          configName: 'Plan A',
        ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Ensure implements EnsureMonthSchedulesUseCase {
  static final requests = <(String, int, int)>[];
  @override
  Future<Result<List<Schedule>>> execute({
    required String configName,
    required DateTime monthStart,
  }) async {
    requests.add((configName, monthStart.year, monthStart.month));
    if (_Schedules.rows == null) return Result.success(<Schedule>[]);
    final generated = <Schedule>[
      for (
        int day = 1;
        day <= DateTime(monthStart.year, monthStart.month + 1, 0).day;
        day++
      )
        Schedule(
          date: DateTime.utc(monthStart.year, monthStart.month, day),
          service: 'Frühdienst',
          dutyGroupId: '1',
          dutyTypeId: 'F',
          dutyGroupName: '1',
          configName: configName,
        ),
    ];
    _Schedules.rows!.addAll(generated);
    return Result.success(generated);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _SettingsStore store;
  late _Configs configs;
  late Completer<GetConfigsUseCase> configsReady;
  late Completer<void> configStarted;

  setUp(() {
    SettingsCache.clearCache();
    _Schedules.requests.clear();
    _Schedules.failingConfig = null;
    _Schedules.loading = null;
    _Schedules.requestStarted = null;
    _Data.builds = 0;
    _Data.failNext = false;
    _Data.initialSchedules = null;
    _Schedules.rows = null;
    _Ensure.requests.clear();
    store = _SettingsStore();
    configs = _Configs();
    configsReady = Completer<GetConfigsUseCase>();
    configStarted = Completer<void>();
    container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWith((ref) async => store),
        configRepositoryProvider.overrideWith((ref) async => configs),
        getConfigsUseCaseProvider.overrideWith((ref) {
          if (!configStarted.isCompleted) configStarted.complete();
          return configsReady.future;
        }),
        getSchedulesUseCaseProvider.overrideWith((ref) async => _Schedules()),
        ensureMonthSchedulesUseCaseProvider.overrideWith(
          (ref) async => _Ensure(),
        ),
        scheduleDataProvider.overrideWith(_Data.new),
      ],
    );
    addTearDown(() {
      container.dispose();
      SettingsCache.clearCache();
    });
    // The UI subscribes only to the coordinator, not to its sub-notifiers.
    container.listen(scheduleCoordinatorProvider, (_, _) {});
  });

  test('range retry exposes loading until requested duties return', () async {
    configsReady.complete(GetConfigsUseCase(configs));
    await container.read(scheduleCoordinatorProvider.future);
    _Schedules.loading = Completer<void>();
    _Schedules.requestStarted = Completer<void>();
    final retry = container
        .read(scheduleCoordinatorProvider.notifier)
        .retryFailedLoad();
    await _Schedules.requestStarted!.future;
    expect(
      container.read(scheduleCoordinatorProvider).value!.isLoading,
      isTrue,
    );
    _Schedules.loading!.complete();
    await retry;
    expect(
      container.read(scheduleCoordinatorProvider).value!.isLoading,
      isFalse,
    );
  });

  for (final partner in [false, true]) {
    test('${partner ? 'partner' : 'own'} plan fills an unvisited month '
        'between loaded calendar ranges', () async {
      final name = partner ? 'Plan B' : 'Plan A';
      store.value = partner
          ? const Settings(partnerConfigName: 'Plan B', partnerDutyGroup: '1')
          : const Settings(activeConfigName: 'Plan A', myDutyGroup: '1');
      final initial = <Schedule>[
        for (int month = 11; month <= 13; month++)
          for (int day = 1; day <= DateTime(2026, month + 1, 0).day; day++)
            Schedule(
              date: DateTime.utc(2026, month, day),
              service: 'Frühdienst',
              dutyGroupId: '1',
              dutyTypeId: 'F',
              dutyGroupName: '1',
              configName: name,
            ),
      ];
      _Data.initialSchedules = initial;
      _Schedules.rows = List.of(initial);
      await container.read(calendarProvider.future);
      await container
          .read(calendarProvider.notifier)
          .setFocusedDay(DateTime(2026, 12, 1));
      configsReady.complete(GetConfigsUseCase(configs));
      await container.read(scheduleCoordinatorProvider.future);
      final coordinator = container.read(scheduleCoordinatorProvider.notifier);
      await coordinator.setSelectedDay(DateTime(2026, 12, 3));
      Future<void> focusAndWait(DateTime month) async {
        final covered = Completer<void>();
        final subscription = partner
            ? container.listen(scheduleCoordinatorProvider, (_, next) {
                final value = next.value;
                if (!covered.isCompleted &&
                    value != null &&
                    value.focusedDay == month &&
                    value.hasDataForRange(
                      name,
                      month,
                      DateTime(month.year, month.month + 1, 0),
                    )) {
                  covered.complete();
                }
              })
            : null;
        try {
          await coordinator.setFocusedDay(month);
          if (partner) await covered.future.timeout(const Duration(seconds: 5));
        } finally {
          subscription?.close();
        }
      }

      await focusAndWait(DateTime(2029, 6, 1));
      expect(
        container
            .read(scheduleCoordinatorProvider)
            .value!
            .schedules
            .any(
              (s) =>
                  s.configName == name && s.date == DateTime.utc(2029, 6, 15),
            ),
        isTrue,
      );
      await focusAndWait(DateTime(2028, 6, 1));
      final state = container.read(scheduleCoordinatorProvider).value!;
      expect(
        state.schedules.any(
          (s) => s.configName == name && s.date == DateTime.utc(2028, 6, 15),
        ),
        isTrue,
      );
      expect(
        state.hasDataForRange(
          name,
          DateTime(2028, 5, 1),
          DateTime(2028, 7, 31),
        ),
        isTrue,
      );
      expect(
        _Ensure.requests,
        containsAll([(name, 2028, 5), (name, 2028, 6), (name, 2028, 7)]),
      );
      final count = _Ensure.requests.length;
      await coordinator.retryFailedLoad();
      expect(
        _Ensure.requests.length,
        count,
        reason: 'Complete months must not be ensured again',
      );
    });
  }

  test('retry requests the retained distant focus', () async {
    configsReady.complete(GetConfigsUseCase(configs));
    await container.read(scheduleCoordinatorProvider.future);
    await container
        .read(calendarProvider.notifier)
        .setFocusedDay(DateTime(2032, 7));
    _Schedules.requests.clear();
    await container
        .read(scheduleCoordinatorProvider.notifier)
        .retryFailedLoad();
    expect(_Schedules.requests.any((range) => range.$2.year == 2032), isTrue);
  });

  test(
    'partner repository error retains own duties and clears on retry',
    () async {
      store.value = store.value.copyWith(
        partnerConfigName: 'Plan B',
        partnerDutyGroup: '1',
      );
      _Schedules.failingConfig = 'Plan B';
      configsReady.complete(GetConfigsUseCase(configs));
      await container.read(scheduleCoordinatorProvider.future);
      await container.pump();
      expect(
        container.read(scheduleCoordinatorProvider).value!.partnerError,
        isNotNull,
      );
      expect(
        container
            .read(scheduleCoordinatorProvider)
            .value!
            .schedules
            .single
            .configName,
        'Plan A',
      );
      _Schedules.failingConfig = null;
      await container
          .read(scheduleCoordinatorProvider.notifier)
          .retryFailedLoad();
      expect(
        container.read(scheduleCoordinatorProvider).value!.partnerError,
        isNull,
      );
    },
  );

  test('retry rebuilds failed source and recovers duties', () async {
    _Data.failNext = true;
    configsReady.complete(GetConfigsUseCase(configs));
    final failed = await container.read(scheduleCoordinatorProvider.future);
    expect(failed.error, isNotNull);
    await container
        .read(scheduleCoordinatorProvider.notifier)
        .retryFailedLoad();
    final recovered = await container.read(scheduleCoordinatorProvider.future);
    expect(recovered.error, isNull);
    expect(recovered.schedules.single.service, 'Frühdienst');
    expect(_Data.builds, 2);
  });

  test(
    'slow startup retains sub-notifiers and exposes loaded duties',
    () async {
      final loading = container.read(scheduleCoordinatorProvider.future);
      // Let coordinator initialization reach the delayed config dependency.
      await configStarted.future;
      await container.pump();
      configsReady.complete(GetConfigsUseCase(configs));
      final loaded = await loading;
      expect(loaded.error, isNull);
      expect(loaded.activeConfigName, 'Plan A');
      expect(loaded.schedules.single.service, 'Frühdienst');
      final configNotifier = container.read(configProvider.notifier);
      final partnerNotifier = container.read(partnerProvider.notifier);
      final calendarNotifier = container.read(calendarProvider.notifier);
      await container.pump();
      expect(container.read(configProvider.notifier), same(configNotifier));
      expect(container.read(partnerProvider.notifier), same(partnerNotifier));
      expect(container.read(calendarProvider.notifier), same(calendarNotifier));
    },
  );

  test(
    'switching plans survives async persistence and preserves selected day',
    () async {
      configsReady.complete(GetConfigsUseCase(configs));
      await container.read(scheduleCoordinatorProvider.future);
      final coordinator = container.read(scheduleCoordinatorProvider.notifier);
      final selected = DateTime(2026, 10, 19);
      await coordinator.setSelectedDay(selected);
      store.saving = Completer<void>();
      final switching = coordinator.setActiveConfig('Plan B');
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      store.saving!.complete();
      await switching;
      await container.pump();
      final state = await container.read(scheduleCoordinatorProvider.future);
      expect(state.error, isNull);
      expect(state.isLoading, isFalse);
      expect(state.activeConfigName, 'Plan B');
      expect(state.activeConfig?.name, 'Plan B');
      expect(state.selectedDay, selected);
      expect(store.value.activeConfigName, 'Plan B');
      expect(
        (await container.read(configProvider.future)).activeConfigName,
        'Plan B',
      );
      await coordinator.setActiveConfig('Plan A');
      expect(store.value.activeConfigName, 'Plan A');
      expect(
        container.read(scheduleCoordinatorProvider).value!.activeConfigName,
        'Plan A',
      );
    },
  );
}
