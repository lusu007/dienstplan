import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/core/di/riverpod_providers.dart';
import 'package:dienstplan/domain/entities/duty_schedule_config.dart';
import 'package:dienstplan/domain/entities/duty_group.dart';
import 'package:dienstplan/domain/entities/duty_type.dart';
import 'package:dienstplan/domain/entities/meta.dart';
import 'package:dienstplan/domain/entities/personal_calendar_entry.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/failures/failure.dart';
import 'package:dienstplan/domain/repositories/config_repository.dart';
import 'package:dienstplan/domain/repositories/personal_calendar_repository.dart';
import 'package:dienstplan/domain/repositories/schedule_repository.dart';
import 'package:dienstplan/domain/repositories/settings_repository.dart';
import 'package:dienstplan/domain/use_cases/ensure_month_schedules_use_case.dart';
import 'package:dienstplan/domain/use_cases/generate_schedules_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_configs_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_schedules_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_settings_use_case.dart';
import 'package:dienstplan/domain/use_cases/list_personal_calendar_entries_use_case.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule_data/schedule_data_notifier.dart';

class _FakeScheduleRepository implements ScheduleRepository {
  List<Schedule> schedules = [];
  int rangeReads = 0;
  Future<Result<List<Schedule>>> Function(DateTime start)? onRangeRead;

  @override
  Future<Result<void>> clearSchedules() async => Result.success<void>(null);

  @override
  Future<Result<int>> countSchedulesForMonth({
    required DateTime month,
    String? configName,
  }) async => Result.success<int>(
    schedules
        .where(
          (schedule) =>
              schedule.date.year == month.year &&
              schedule.date.month == month.month &&
              (configName == null || schedule.configName == configName),
        )
        .length,
  );

  @override
  Future<Result<void>> deleteSchedulesByConfigName(String configName) async =>
      Result.success<void>(null);

  @override
  Future<Result<List<DutyType>>> getDutyTypes({
    required String configName,
  }) async => Result.success<List<DutyType>>(const <DutyType>[]);

  @override
  Future<Result<List<Schedule>>> getSchedules() async =>
      Result.success<List<Schedule>>(const <Schedule>[]);

  @override
  Future<Result<List<Schedule>>> getSchedulesForDateRange({
    required DateTime start,
    required DateTime end,
    String? configName,
  }) async {
    rangeReads++;
    if (onRangeRead != null) return onRangeRead!(start);
    return Result.success<List<Schedule>>(
      schedules
          .where(
            (s) =>
                (configName == null || s.configName == configName) &&
                !s.date.isBefore(start) &&
                !s.date.isAfter(end),
          )
          .toList(),
    );
  }

  @override
  Future<Result<void>> saveSchedules(List<Schedule> schedules) async =>
      Result.success<void>(null);
}

class _FakeConfigRepository implements ConfigRepository {
  List<DutyScheduleConfig> configs = [];

  @override
  Future<Result<List<DutyScheduleConfig>>> getConfigs() async =>
      Result.success<List<DutyScheduleConfig>>(List.of(configs));

  @override
  Future<Result<DutyScheduleConfig?>> getDefaultConfig() async =>
      Result.success<DutyScheduleConfig?>(null);

  @override
  Future<Result<void>> saveConfig(DutyScheduleConfig config) async =>
      Result.success<void>(null);

  @override
  Future<Result<void>> setDefaultConfig(DutyScheduleConfig config) async =>
      Result.success<void>(null);
}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<Result<void>> clearSettings() async => Result.success<void>(null);

  @override
  Future<Result<Settings?>> getSettings() async =>
      Result.success<Settings?>(const Settings(activeConfigName: null));

  @override
  Future<Result<void>> saveSettings(Settings settings) async =>
      Result.success<void>(null);
}

class _FakePersonalCalendarRepository implements PersonalCalendarRepository {
  DateTime? lastStartDate;
  DateTime? lastEndDate;
  Future<Result<List<PersonalCalendarEntry>>> Function()? onRead;

  @override
  Future<Result<void>> deleteAll() async => Result.success<void>(null);

  @override
  Future<Result<void>> deleteById(String id) async =>
      Result.success<void>(null);

  @override
  Future<Result<List<PersonalCalendarEntry>>> listBetween({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    lastStartDate = startDate;
    lastEndDate = endDate;
    if (onRead != null) return onRead!();
    final PersonalCalendarEntry futureEntry = PersonalCalendarEntry(
      id: 'pe-future',
      kind: PersonalCalendarEntryKind.appointment,
      title: 'Future appointment',
      notes: null,
      date: DateTime.utc(2032, 8, 15),
      isAllDay: true,
      startMinutesFromMidnight: null,
      endMinutesFromMidnight: null,
      dutyGroupName: 'Private',
      createdAtMs: 1,
      updatedAtMs: 1,
    );
    return Result.success<List<PersonalCalendarEntry>>(<PersonalCalendarEntry>[
      futureEntry,
    ]);
  }

  @override
  Future<Result<void>> upsert(PersonalCalendarEntry entry) async =>
      Result.success<void>(null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('concurrent range loads', () {
    late _FakeScheduleRepository repository;
    late _FakePersonalCalendarRepository personalRepository;
    late _FakeConfigRepository configs;
    late ProviderContainer container;
    const configName = 'concurrent_range_test';

    Schedule entry(int month) => Schedule(
      date: DateTime(2040, month, 1),
      service: 'Test duty',
      dutyGroupId: 'group',
      dutyGroupName: 'Group',
      dutyTypeId: 'duty',
      configName: configName,
      isAllDay: false,
    );

    Future<void> load(int month) => container
        .read(scheduleDataProvider.notifier)
        .loadSchedulesForDateRange(
          startDate: DateTime(2040, month, 1),
          endDate: DateTime(2040, month + 1, 0),
          configName: configName,
        );

    Set<int> loadedMonths() => container
        .read(scheduleDataProvider)
        .value!
        .schedules
        .where((schedule) => schedule.configName == configName)
        .map((schedule) => schedule.date.month)
        .toSet();

    setUp(() async {
      ScheduleDataNotifier.invalidateCacheForConfig(configName);
      repository = _FakeScheduleRepository();
      personalRepository = _FakePersonalCalendarRepository();
      configs = _FakeConfigRepository();
      final generate = GenerateSchedulesUseCase(repository, configs);
      container = ProviderContainer(
        overrides: [
          configRepositoryProvider.overrideWith((ref) async => configs),
          settingsRepositoryProvider.overrideWith(
            (ref) async => _FakeSettingsRepository(),
          ),
          getSchedulesUseCaseProvider.overrideWith(
            (ref) async => GetSchedulesUseCase(repository),
          ),
          generateSchedulesUseCaseProvider.overrideWith(
            (ref) async => generate,
          ),
          ensureMonthSchedulesUseCaseProvider.overrideWith(
            (ref) async =>
                EnsureMonthSchedulesUseCase(repository, configs, generate),
          ),
          getSettingsUseCaseProvider.overrideWith(
            (ref) async => GetSettingsUseCase(_FakeSettingsRepository()),
          ),
          getConfigsUseCaseProvider.overrideWith(
            (ref) async => GetConfigsUseCase(configs),
          ),
          listPersonalCalendarEntriesUseCaseProvider.overrideWith(
            (ref) async =>
                ListPersonalCalendarEntriesUseCase(personalRepository),
          ),
        ],
      );
      await container.read(scheduleDataProvider.future);
    });

    tearDown(() {
      container.dispose();
      ScheduleDataNotifier.invalidateCacheForConfig(configName);
    });

    for (final reverseCompletion in [false, true]) {
      test(
        'retains both months when responses complete '
        '${reverseCompletion ? 'in reverse order' : 'in request order'}',
        () async {
          final responses = [
            Completer<Result<List<Schedule>>>(),
            Completer<Result<List<Schedule>>>(),
          ];
          final started = [Completer<void>(), Completer<void>()];
          repository.onRangeRead = (start) {
            final index = start.month - 1;
            started[index].complete();
            return responses[index].future;
          };
          final first = load(1);
          await started[0].future;
          final second = load(2);
          await started[1].future;
          final firstCompleted = reverseCompletion ? 1 : 0;
          final lastCompleted = reverseCompletion ? 0 : 1;
          final operations = [first, second];
          responses[firstCompleted].complete(
            Result.success([entry(firstCompleted + 1)]),
          );
          await operations[firstCompleted];
          expect(loadedMonths(), {firstCompleted + 1});
          responses[lastCompleted].complete(
            Result.success([entry(lastCompleted + 1)]),
          );
          await operations[lastCompleted];
          expect(loadedMonths(), {1, 2});
        },
      );
    }

    for (final cached in [false, true]) {
      test('retains newer results while a ${cached ? 'cached' : 'database'} '
          'load waits for personal entries', () async {
        repository.schedules = [entry(1), entry(2)];
        if (cached) await load(1);
        final personalStarted = Completer<void>();
        final personalResponse =
            Completer<Result<List<PersonalCalendarEntry>>>();
        personalRepository.onRead = () {
          personalRepository.onRead = null;
          personalStarted.complete();
          return personalResponse.future;
        };
        final first = load(1);
        await personalStarted.future;
        await load(2);
        expect(loadedMonths(), contains(2));
        personalResponse.complete(Result.success([]));
        await first;
        expect(loadedMonths(), {1, 2});
      });
    }

    test('a failed response retains another completed month', () async {
      final failureStarted = Completer<void>();
      final failedResponse = Completer<Result<List<Schedule>>>();
      repository.onRangeRead = (start) {
        if (start.month == 1) {
          failureStarted.complete();
          return failedResponse.future;
        }
        return Future.value(Result.success([entry(2)]));
      };
      final first = load(1);
      await failureStarted.future;
      await load(2);
      failedResponse.complete(
        Result.createFailure<List<Schedule>>(
          const StorageFailure(technicalMessage: 'Test read failed'),
        ),
      );
      await first;
      expect(loadedMonths(), {2});
      expect(container.read(scheduleDataProvider).value!.error, isNotNull);
    });

    for (final scenario in [(true, false), (true, true), (false, true)]) {
      final (cached, inFlight) = scenario;
      test(
        'an ${inFlight ? 'in-flight ' : ''}overlapping ${cached ? 'cache' : 'database'} load '
        'retains a freshly loaded month',
        () async {
          Future<void> broadLoad() => container
              .read(scheduleDataProvider.notifier)
              .loadSchedulesForDateRange(
                startDate: DateTime(2040, 1, 1),
                endDate: DateTime(2040, 3, 31),
                configName: configName,
              );
          if (cached) await broadLoad();
          final personalStarted = Completer<void>();
          final personalResponse =
              Completer<Result<List<PersonalCalendarEntry>>>();
          Future<void>? pending;
          if (inFlight) {
            personalRepository.onRead = () {
              personalRepository.onRead = null;
              personalStarted.complete();
              return personalResponse.future;
            };
            pending = broadLoad();
            await personalStarted.future;
          }
          repository.schedules = [entry(2)];
          await load(2);
          expect(loadedMonths(), {2});
          if (inFlight) {
            personalResponse.complete(Result.success([]));
            await pending;
          } else {
            await broadLoad();
          }
          expect(loadedMonths(), {2});
        },
      );
    }

    test('a fresh range removes deleted duties and preserves other ranges and configs', () async {
      final otherConfig = entry(1).copyWith(configName: 'other_range_test');
      ScheduleDataNotifier.invalidateCacheForConfig(otherConfig.configName);
      addTearDown(
        () => ScheduleDataNotifier.invalidateCacheForConfig(
          otherConfig.configName,
        ),
      );
      repository.schedules = [entry(1), entry(2), otherConfig];
      await load(1);
      await load(2);
      await container
          .read(scheduleDataProvider.notifier)
          .loadSchedulesForDateRange(
            startDate: DateTime(2040, 1, 1),
            endDate: DateTime(2040, 1, 31),
            configName: otherConfig.configName,
          );
      repository.schedules = [entry(2), otherConfig];
      ScheduleDataNotifier.invalidateCacheForConfig(configName);
      await load(1);
      expect(loadedMonths(), {2});
      expect(
        container.read(scheduleDataProvider).value!.schedules,
        contains(otherConfig),
      );
      expect(
        container
            .read(scheduleDataProvider)
            .value!
            .schedules
            .any((schedule) => schedule.isUserDefined),
        isTrue,
      );
    });

    test(
      'coordinator drops an old duty when its loaded range changes',
      () async {
        await container.read(scheduleCoordinatorProvider.future);
        final coordinator = container.read(
          scheduleCoordinatorProvider.notifier,
        );
        repository.schedules = [entry(1)];
        Future<void> reload() => coordinator.loadSchedulesForDateRange(
          startDate: DateTime(2040, 1, 1),
          endDate: DateTime(2040, 1, 31),
          configName: configName,
        );
        await reload();
        expect(
          container.read(scheduleCoordinatorProvider).value!.schedules,
          contains(entry(1)),
        );
        final changed = entry(1).copyWith(service: 'Changed duty');
        repository.schedules = [changed];
        ScheduleDataNotifier.invalidateCacheForConfig(configName);
        await reload();
        expect(
          container
              .read(scheduleCoordinatorProvider)
              .value!
              .schedules
              .where((schedule) => schedule.configName == configName),
          [changed],
        );
        repository.schedules = [];
        ScheduleDataNotifier.invalidateCacheForConfig(configName);
        await reload();
        expect(
          container
              .read(scheduleCoordinatorProvider)
              .value!
              .schedules
              .where((schedule) => schedule.configName == configName),
          isEmpty,
        );
      },
    );

    test(
      'ensuring a complete month reuses its rows and populates the range cache',
      () async {
        configs.configs = [
          DutyScheduleConfig(
            version: '1',
            meta: Meta(
              name: configName,
              description: '',
              startDate: DateTime(2040),
              startWeekDay: 'Monday',
              days: const [],
            ),
            dutyTypes: const {},
            dutyTypeOrder: const [],
            rhythms: const {},
            dutyGroups: const [
              DutyGroup(
                id: 'group',
                name: 'Group',
                rhythm: 'r',
                offsetWeeks: 0,
              ),
            ],
          ),
        ];
        repository.schedules = [
          for (int day = 1; day <= 31; day++)
            entry(1).copyWith(date: DateTime(2040, 1, day)),
        ];
        final readsBefore = repository.rangeReads;
        await container
            .read(scheduleDataProvider.notifier)
            .ensureMonthSchedules(
              month: DateTime(2040, 1, 1),
              configName: configName,
            );
        expect(
          container
              .read(scheduleDataProvider)
              .value!
              .schedules
              .where((schedule) => schedule.configName == configName),
          hasLength(31),
        );
        expect(repository.rangeReads - readsBefore, 1);
        await load(1);
        expect(repository.rangeReads - readsBefore, 1);
      },
    );

    test(
      'a failed coordinator reload preserves visible duties until recovery',
      () async {
        repository.schedules = [entry(1)];
        await load(1);
        await container.read(scheduleCoordinatorProvider.future);
        repository.schedules = [];
        ScheduleDataNotifier.invalidateCacheForConfig(configName);
        await load(1);
        repository.onRangeRead = (_) async =>
            Result.createFailure<List<Schedule>>(
              const StorageFailure(technicalMessage: 'Test read failed'),
            );
        ScheduleDataNotifier.invalidateCacheForConfig(configName);
        final coordinator = container.read(
          scheduleCoordinatorProvider.notifier,
        );
        Future<void> reload() => coordinator.loadSchedulesForDateRange(
          startDate: DateTime(2040, 1, 1),
          endDate: DateTime(2040, 1, 31),
          configName: configName,
        );
        await reload();
        expect(
          container.read(scheduleCoordinatorProvider).value!.schedules,
          contains(entry(1)),
        );
        final changed = entry(1).copyWith(service: 'Recovered duty');
        repository.onRangeRead = null;
        repository.schedules = [changed];
        await reload();
        expect(
          container
              .read(scheduleCoordinatorProvider)
              .value!
              .schedules
              .where((schedule) => schedule.configName == configName),
          [changed],
        );
        expect(
          container.read(scheduleCoordinatorProvider).value!.error,
          isNull,
        );
      },
    );
  });
  test('refreshPersonalCalendarEntries includes focused and selected later-year range', () async {
    final _FakeScheduleRepository scheduleRepository =
        _FakeScheduleRepository();
    final _FakeConfigRepository configRepository = _FakeConfigRepository();
    final _FakeSettingsRepository settingsRepository =
        _FakeSettingsRepository();
    final _FakePersonalCalendarRepository personalRepository =
        _FakePersonalCalendarRepository();
    final GenerateSchedulesUseCase generateSchedulesUseCase =
        GenerateSchedulesUseCase(scheduleRepository, configRepository);
    final EnsureMonthSchedulesUseCase ensureMonthSchedulesUseCase =
        EnsureMonthSchedulesUseCase(
          scheduleRepository,
          configRepository,
          generateSchedulesUseCase,
        );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        getSchedulesUseCaseProvider.overrideWith(
          (Ref ref) async => GetSchedulesUseCase(scheduleRepository),
        ),
        generateSchedulesUseCaseProvider.overrideWith(
          (Ref ref) async => generateSchedulesUseCase,
        ),
        ensureMonthSchedulesUseCaseProvider.overrideWith(
          (Ref ref) async => ensureMonthSchedulesUseCase,
        ),
        getSettingsUseCaseProvider.overrideWith(
          (Ref ref) async => GetSettingsUseCase(settingsRepository),
        ),
        getConfigsUseCaseProvider.overrideWith(
          (Ref ref) async => GetConfigsUseCase(configRepository),
        ),
        listPersonalCalendarEntriesUseCaseProvider.overrideWith(
          (Ref ref) async =>
              ListPersonalCalendarEntriesUseCase(personalRepository),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(calendarProvider.future);
    await container
        .read(calendarProvider.notifier)
        .setFocusedDay(DateTime(2032, 7, 1));
    await container
        .read(calendarProvider.notifier)
        .setSelectedDay(DateTime(2032, 8, 15));
    await container.read(scheduleDataProvider.future);
    await container
        .read(scheduleDataProvider.notifier)
        .refreshPersonalCalendarEntries();
    final DateTime startDate = personalRepository.lastStartDate!;
    final DateTime endDate = personalRepository.lastEndDate!;
    expect(
      startDate.isBefore(DateTime(2032, 7, 1)) ||
          startDate.isAtSameMomentAs(DateTime(2032, 7, 1)),
      isTrue,
    );
    expect(
      endDate.isAfter(DateTime(2032, 8, 15)) ||
          endDate.isAtSameMomentAs(DateTime(2032, 8, 15)),
      isTrue,
    );
    final List<Schedule> schedules = container
        .read(scheduleDataProvider)
        .value!
        .schedules;
    expect(
      schedules.any((Schedule schedule) => schedule.isUserDefined),
      isTrue,
    );
    expect(
      schedules.any((Schedule schedule) => schedule.date.year == 2032),
      isTrue,
    );
  });
  for (final versionChange in [false, true]) {
    test(
      '${versionChange ? 'version change' : 'explicit invalidation'} reloads cached schedule data',
      () async {
        final name = versionChange
            ? 'cache_version_change'
            : 'cache_explicit_invalidation';
        ScheduleDataNotifier.invalidateCacheForConfig(name);
        addTearDown(() => ScheduleDataNotifier.invalidateCacheForConfig(name));
        final start = DateTime(2030, 1, 1);
        final end = DateTime(2030, 1, 31);
        Schedule entry(bool isAllDay) => Schedule(
          date: start,
          service: 'Test duty',
          isAllDay: isAllDay,
          dutyGroupId: 'group',
          dutyTypeId: 'duty',
          dutyGroupName: 'Group',
          configName: name,
        );
        DutyScheduleConfig config(String version) => DutyScheduleConfig(
          version: version,
          meta: Meta(
            name: name,
            description: 'Cache test',
            startDate: start,
            startWeekDay: 'Monday',
            days: const [],
          ),
          dutyTypes: const {},
          dutyTypeOrder: const [],
          rhythms: const {},
          dutyGroups: const [],
        );
        final schedules = _FakeScheduleRepository()..schedules = [entry(false)];
        final configs = _FakeConfigRepository()..configs = [config('1')];
        final generate = GenerateSchedulesUseCase(schedules, configs);
        final container = ProviderContainer(
          overrides: [
            getSchedulesUseCaseProvider.overrideWith(
              (ref) async => GetSchedulesUseCase(schedules),
            ),
            generateSchedulesUseCaseProvider.overrideWith(
              (ref) async => generate,
            ),
            ensureMonthSchedulesUseCaseProvider.overrideWith(
              (ref) async =>
                  EnsureMonthSchedulesUseCase(schedules, configs, generate),
            ),
            getSettingsUseCaseProvider.overrideWith(
              (ref) async => GetSettingsUseCase(_FakeSettingsRepository()),
            ),
            getConfigsUseCaseProvider.overrideWith(
              (ref) async => GetConfigsUseCase(configs),
            ),
            listPersonalCalendarEntriesUseCaseProvider.overrideWith(
              (ref) async => ListPersonalCalendarEntriesUseCase(
                _FakePersonalCalendarRepository(),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(scheduleDataProvider.future);
        Future<void> load() => container
            .read(scheduleDataProvider.notifier)
            .loadSchedulesForDateRange(
              startDate: start,
              endDate: end,
              configName: name,
            );
        bool allDay() => container
            .read(scheduleDataProvider)
            .value!
            .schedules
            .singleWhere((s) => s.configName == name)
            .isAllDay;
        await load();
        expect(allDay(), isFalse);
        final firstReads = schedules.rangeReads;
        schedules.schedules = [entry(true)];
        await load();
        expect(
          schedules.rangeReads,
          firstReads,
          reason: 'The range must actually be cached',
        );
        expect(allDay(), isFalse);
        if (versionChange) {
          configs.configs = [config('2')];
          container.read(scheduleDataProvider.notifier).invalidateCache();
          container.invalidate(scheduleDataProvider);
          await container.read(scheduleDataProvider.future);
        } else {
          ScheduleDataNotifier.invalidateCacheForConfig(name);
        }
        await load();
        expect(allDay(), isTrue);
        expect(schedules.rangeReads, firstReads + 1);
      },
    );
  }
}
