import 'package:dienstplan/presentation/widgets/common/app_glass_sheet.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/sections/school_holidays_section.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:dienstplan/core/utils/logger.dart';
import 'package:dienstplan/data/data_sources/school_holiday_local_data_source.dart';
import 'package:dienstplan/data/data_sources/school_holiday_remote_data_source.dart';
import 'package:dienstplan/data/repositories/school_holiday_repository.dart';
import 'package:dienstplan/data/models/school_holiday.dart' as model;

import 'package:dienstplan/core/cache/settings_cache.dart';
import 'package:dienstplan/core/di/riverpod_providers.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/entities/school_holiday.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/failures/failure.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/use_cases/get_settings_use_case.dart';
import 'package:dienstplan/domain/use_cases/save_settings_use_case.dart';
import 'package:dienstplan/domain/use_cases/get_school_holidays_use_case.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/table_calendar.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/calendar_day_rendering_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/app_test_builder.dart';
import '../../support/startup_test_fakes.dart';

SchoolHoliday _holiday(String code) {
  final now = DateTime.now();
  return SchoolHoliday(
    id: code,
    name: 'Test holiday',
    startDate: DateTime(now.year, now.month, 12),
    endDate: DateTime(now.year, now.month, 12),
    stateCode: code,
    stateName: 'Test state',
  );
}

class _FailOnceGet extends GetSettingsUseCase {
  _FailOnceGet(super.repository);
  bool failNext = false;
  @override
  Future<Result<Settings?>> execute() async {
    if (failNext) {
      failNext = false;
      return Result.createFailure<Settings?>(
        const StorageFailure(
          technicalMessage: 'Selection persistence failed fixture',
        ),
      );
    }
    return super.execute();
  }
}

class _FailOnceSave extends SaveSettingsUseCase {
  _FailOnceSave(super.repository, super.getter);
  bool failNext = false;
  @override
  Future<Result<void>> execute(Settings value) async {
    if (failNext) {
      failNext = false;
      return Result.createFailure<void>(
        const StorageFailure(
          technicalMessage: 'Selection persistence failed fixture',
        ),
      );
    }
    return super.execute(value);
  }
}

class _Calendar extends StartupSchedule {
  @override
  Future<ScheduleUiState> build() async {
    final now = DateTime.now();
    return ScheduleUiState.initial().copyWith(
      activeConfigName: 'test',
      schedules: [
        Schedule(
          date: DateTime(now.year, now.month, 12),
          service: 'Test duty',
          dutyGroupId: 'group',
          dutyTypeId: 'duty',
          dutyGroupName: 'Group',
          configName: 'test',
        ),
      ],
    );
  }
}

class _DeferredSettingsRead extends GetSettingsUseCase {
  final Completer<void> started;
  final Completer<Result<Settings?>> pending;
  int reads = 0;
  final int delayedRead;
  _DeferredSettingsRead(
    super.repository,
    this.started,
    this.pending, {
    this.delayedRead = 2,
  });
  @override
  Future<Result<Settings?>> execute() {
    if (++reads == delayedRead) {
      started.complete();
      return pending.future;
    }
    return super.execute();
  }
}

class _CachedHolidays implements SchoolHolidayLocalDataSource {
  final bool stale;
  _CachedHolidays(this.stale);
  @override
  Future<List<model.SchoolHoliday>?> getCachedHolidays({
    required String stateCode,
    required int year,
  }) async => [
    model.SchoolHoliday(
      id: 'cached',
      name: 'Cached holiday',
      startDate: DateTime(year, 1, 1),
      endDate: DateTime(year, 1, 2),
      stateCode: stateCode,
      stateName: 'Test state',
      year: year,
    ),
  ];
  @override
  Future<DateTime?> getLastUpdateTime({
    required String stateCode,
    required int year,
  }) async => DateTime.now().subtract(Duration(days: stale ? 8 : 0));
  @override
  Future<void> cacheHolidays({
    required String stateCode,
    required int year,
    required List<model.SchoolHoliday> holidays,
  }) async {}
  @override
  Future<void> clearCache() async {}
}

class _OfflineRemote implements SchoolHolidayRemoteDataSource {
  int requests = 0;
  @override
  Future<List<model.SchoolHoliday>> getSchoolHolidays({
    required String stateCode,
    required int year,
  }) async {
    requests++;
    throw StateError('Offline fixture');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final directory = await Directory.systemTemp.createTemp(
      'dienstplan-holiday-startup-test-',
    );
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => directory.path);
    await AppLogger.initialize();
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
    });
  });
  late StartupSettingsRepository settings;
  late StartupHolidayRepository holidays;
  late ProviderContainer container;
  late SaveSettingsUseCase save;
  late GetSettingsUseCase get;
  setUp(() {
    SettingsCache.clearCache();
    SharedPreferences.setMockInitialValues({});
    settings = StartupSettingsRepository(
      const Settings(showSchoolHolidays: true, schoolHolidayStateCode: 'HB'),
    );
    holidays = StartupHolidayRepository();
    get = GetSettingsUseCase(settings);
    save = SaveSettingsUseCase(settings, get);
    container = ProviderContainer(
      overrides: [
        getSettingsUseCaseProvider.overrideWith((ref) async => get),
        saveSettingsUseCaseProvider.overrideWith((ref) async => save),
        getSchoolHolidaysUseCaseProvider.overrideWith(
          (ref) async => GetSchoolHolidaysUseCase(holidays),
        ),
        settingsProvider.overrideWith(StartupSettings.new),
        scheduleCoordinatorProvider.overrideWith(_Calendar.new),
      ],
    );
  });
  tearDown(() {
    container.dispose();
    SettingsCache.clearCache();
  });

  for (final failureKind in ['read', 'save']) {
    testWidgets(
      'selection preserves holiday data on $failureKind failure and retries after section replacement',
      (tester) async {
        final reading = _FailOnceGet(settings);
        get = reading;
        final saving = _FailOnceSave(settings, reading);
        save = saving;
        final bremen = _holiday('HB');
        final hamburg = _holiday('HH');
        holidays.load = (code) async =>
            Result.success([code == 'HB' ? bremen : hamburg]);
        final version = ValueNotifier(0);
        addTearDown(version.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              builder: appTestBuilder(
                builder: (_, child) => AppGlassSheetHost(child: child!),
              ),
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ValueListenableBuilder<int>(
                  valueListenable: version,
                  builder: (_, key, _) => SingleChildScrollView(
                    child: SchoolHolidaysSection(key: ValueKey(key)),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bremen'), findsOneWidget);
        for (final fail in [true, false]) {
          saving.failNext = fail && failureKind == 'save';
          reading.failNext = fail && failureKind == 'read';
          final context = tester.element(find.byType(SchoolHolidaysSection));
          expect(
            await tester.runAsync(() => AppGlassSheetHost.prepare(context)),
            isTrue,
          );
          await tester.tap(find.text('Bundesland'));
          await tester.pumpAndSettle();
          expect(find.byType(RawImage), findsWidgets);
          version.value++;
          await tester.pump();
          expect(context.mounted, isFalse);
          await tester.ensureVisible(find.text('Hamburg'));
          await tester.tap(find.text('Hamburg'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(settings.settings.schoolHolidayStateCode, fail ? 'HB' : 'HH');
          final current = container.read(schoolHolidaysProvider).requireValue;
          final expected = fail ? bremen : hamburg;
          expect(current.selectedStateCode, fail ? 'HB' : 'HH');
          expect(current.allHolidays, [expected]);
          expect(current.holidaysByDate[expected.startDate], [expected]);
          expect(find.text(fail ? 'Bremen' : 'Hamburg'), findsOneWidget);
          expect(
            find.text('Selection persistence failed fixture'),
            fail ? findsOneWidget : findsNothing,
          );
        }
        expect(
          container
              .read(schoolHolidaysProvider)
              .requireValue
              .allHolidays
              .single
              .stateCode,
          'HH',
        );
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('calendar stays interactive until delayed holidays arrive', (
    tester,
  ) async {
    final pending = Completer<Result<List<SchoolHoliday>>>();
    holidays.load = (_) => pending.future;
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(Result.success([]));
    });
    var selections = 0;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: appTestBuilder(),
          theme: ThemeData.dark(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CalendarTable(
              useCompactDutyStripes: false,
              onPageChanged: (_) {},
              onDaySelected: (_) {
                selections++;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(holidays.calls, ['HB']);
    expect(pending.isCompleted, isFalse);
    expect(container.read(schoolHolidaysProvider).isLoading, isTrue);
    await tester.tap(find.text('12').first);
    await tester.pumpAndSettle();
    expect(selections, 1);
    pending.complete(Result.success([_holiday('HB')]));
    await tester.pumpAndSettle();
    expect(
      container
          .read(calendarDayRenderingDataProvider)
          .holidaysState!
          .allHolidays
          .single
          .stateCode,
      'HB',
    );
    expect(
      container
          .read(scheduleCoordinatorProvider)
          .requireValue
          .schedules
          .single
          .service,
      'Test duty',
    );
    expect(selections, 1);
    expect(tester.takeException(), isNull);
  });

  test('disabled holidays do not issue a holiday request', () async {
    settings.settings = settings.settings.copyWith(showSchoolHolidays: false);
    holidays.load = (_) => throw StateError('Disabled holidays must not load');
    final result = await container.read(schoolHolidaysProvider.future);
    expect(result.isEnabled, isFalse);
    expect(holidays.calls, isEmpty);
  });

  test('failed startup request retains the existing refresh path', () async {
    holidays.load = (_) async => Result.createFailure(
      const NetworkFailure(technicalMessage: 'Offline fixture'),
    );
    final first = await container.read(schoolHolidaysProvider.future);
    expect(first.error, isNotNull);
    holidays.load = (_) async => Result.success([_holiday('HB')]);
    await container.read(schoolHolidaysProvider.notifier).refreshHolidays();
    final refreshed = container.read(schoolHolidaysProvider).requireValue;
    expect(refreshed.error, isNull);
    expect(refreshed.allHolidays.single.stateCode, 'HB');
    expect(holidays.calls.length, greaterThan(1));
    expect(holidays.calls, everyElement('HB'));
  });

  for (final disabled in [true, false]) {
    test(
      'obsolete startup completion cannot overwrite ${disabled ? 'disabled' : 'changed state'} settings',
      () async {
        final pending = Completer<Result<List<SchoolHoliday>>>();
        final started = Completer<void>();
        holidays.load = (code) {
          if (code == 'HB') {
            started.complete();
            return pending.future;
          }
          return Future.value(Result.success([_holiday(code)]));
        };
        addTearDown(() {
          if (!pending.isCompleted) pending.complete(Result.success([]));
        });
        final old = container.read(schoolHolidaysProvider.future);
        await started.future;
        await save.execute(
          settings.settings.copyWith(
            showSchoolHolidays: !disabled,
            schoolHolidayStateCode: 'BY',
            lastSchoolHolidayRefresh: null,
          ),
        );
        container.invalidate(schoolHolidaysProvider);
        final current = await container.read(schoolHolidaysProvider.future);
        final timestamp = settings.settings.lastSchoolHolidayRefresh;
        expect(current.selectedStateCode, 'BY');
        expect(current.isEnabled, !disabled);
        pending.complete(Result.success([_holiday('HB')]));
        await old;
        await Future<void>.delayed(Duration.zero);
        final latest = container.read(schoolHolidaysProvider).requireValue;
        expect(latest.selectedStateCode, 'BY');
        expect(latest.isEnabled, !disabled);
        expect(latest.allHolidays.any((h) => h.stateCode == 'HB'), isFalse);
        expect(settings.settings.lastSchoolHolidayRefresh, timestamp);
      },
    );
  }
  for (final stale in [false, true]) {
    test(
      'startup uses ${stale ? 'stale offline fallback' : 'fresh cache'} holidays',
      () async {
        final remote = _OfflineRemote();
        final repository = SchoolHolidayRepositoryImpl(
          remoteDataSource: remote,
          localDataSource: _CachedHolidays(stale),
        );
        get = GetSettingsUseCase(settings);
        final cachedContainer = ProviderContainer(
          overrides: [
            getSettingsUseCaseProvider.overrideWith((ref) async => get),
            saveSettingsUseCaseProvider.overrideWith(
              (ref) async => SaveSettingsUseCase(settings, get),
            ),
            getSchoolHolidaysUseCaseProvider.overrideWith(
              (ref) async => GetSchoolHolidaysUseCase(repository),
            ),
          ],
        );
        addTearDown(cachedContainer.dispose);
        final value = await cachedContainer.read(schoolHolidaysProvider.future);
        expect(value.allHolidays.single.id, 'cached');
        expect(value.error, isNull);
        expect(remote.requests, stale ? 1 : 0);
      },
    );
  }
  test(
    'invalidation during the final settings read cannot restore old settings',
    () async {
      final pending = Completer<Result<Settings?>>();
      final started = Completer<void>();
      final getter = _DeferredSettingsRead(settings, started, pending);
      holidays.load = (_) async => Result.success([_holiday('HB')]);
      final scoped = ProviderContainer(
        overrides: [
          getSettingsUseCaseProvider.overrideWith((ref) async => getter),
          saveSettingsUseCaseProvider.overrideWith(
            (ref) async => SaveSettingsUseCase(settings, getter),
          ),
          getSchoolHolidaysUseCaseProvider.overrideWith(
            (ref) async => GetSchoolHolidaysUseCase(holidays),
          ),
        ],
      );
      addTearDown(scoped.dispose);
      final oldSettings = settings.settings;
      addTearDown(() {
        if (!pending.isCompleted) pending.complete(Result.success(oldSettings));
      });
      final old = scoped.read(schoolHolidaysProvider.future);
      await started.future;
      await save.execute(
        oldSettings.copyWith(
          showSchoolHolidays: false,
          schoolHolidayStateCode: 'BY',
        ),
      );
      scoped.invalidate(schoolHolidaysProvider);
      expect(
        (await scoped.read(schoolHolidaysProvider.future)).isEnabled,
        isFalse,
      );
      pending.complete(Result.success(oldSettings));
      await old;
      await Future<void>.delayed(Duration.zero);
      expect(settings.settings.showSchoolHolidays, isFalse);
      expect(settings.settings.schoolHolidayStateCode, 'BY');
      expect(settings.settings.lastSchoolHolidayRefresh, isNull);
    },
  );
  test('latest requested year is loaded when startup finishes', () async {
    final now = DateTime.now();
    final pending = Completer<Result<List<SchoolHoliday>>>();
    final started = Completer<void>();
    SchoolHoliday yearHoliday(int year) => _holiday('HB').copyWith(
      id: '$year',
      startDate: DateTime(year, 1, 1),
      endDate: DateTime(year, 1, 2),
    );
    holidays.loadYear = (code, year) {
      if (year == now.year) {
        started.complete();
        return pending.future;
      }
      return Future.value(Result.success([yearHoliday(year)]));
    };
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(Result.success([]));
    });
    final initial = container.read(schoolHolidaysProvider.future);
    await started.future;
    final earlier = container
        .read(schoolHolidaysProvider.notifier)
        .loadHolidaysForYear(now.year + 1);
    final wanted = container
        .read(schoolHolidaysProvider.notifier)
        .loadHolidaysForYear(now.year + 2);
    pending.complete(Result.success([yearHoliday(now.year)]));
    await initial;
    await Future.wait([earlier, wanted]);
    expect(holidays.requestedYears, [now.year, now.year + 2]);
    expect(
      container
          .read(schoolHolidaysProvider)
          .requireValue
          .allHolidays
          .map((h) => h.startDate.year),
      containsAll([now.year, now.year + 2]),
    );
  });

  test('invalidation during the first settings read cannot start an obsolete request', () async {
    final pending = Completer<Result<Settings?>>();
    final started = Completer<void>();
    final getter = _DeferredSettingsRead(
      settings,
      started,
      pending,
      delayedRead: 1,
    );
    holidays.load = (_) async => Result.success([_holiday('HB')]);
    final scoped = ProviderContainer(
      overrides: [
        getSettingsUseCaseProvider.overrideWith((ref) async => getter),
        saveSettingsUseCaseProvider.overrideWith(
          (ref) async => SaveSettingsUseCase(settings, getter),
        ),
        getSchoolHolidaysUseCaseProvider.overrideWith(
          (ref) async => GetSchoolHolidaysUseCase(holidays),
        ),
      ],
    );
    addTearDown(scoped.dispose);
    final oldSettings = settings.settings;
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(Result.success(oldSettings));
    });
    final old = scoped.read(schoolHolidaysProvider.future);
    await started.future;
    await save.execute(
      oldSettings.copyWith(
        showSchoolHolidays: false,
        schoolHolidayStateCode: 'BY',
      ),
    );
    scoped.invalidate(schoolHolidaysProvider);
    expect(
      (await scoped.read(schoolHolidaysProvider.future)).isEnabled,
      isFalse,
    );
    pending.complete(Result.success(oldSettings));
    await old;
    await Future<void>.delayed(Duration.zero);
    expect(holidays.calls, isEmpty);
    expect(settings.settings.lastSchoolHolidayRefresh, isNull);
    expect(
      scoped.read(schoolHolidaysProvider).requireValue.selectedStateCode,
      'BY',
    );
  });
  test('out of order year responses retain all loaded years', () async {
    final year = DateTime.now().year;
    final first = Completer<Result<List<SchoolHoliday>>>();
    final second = Completer<Result<List<SchoolHoliday>>>();
    SchoolHoliday value(int y) => _holiday('HB').copyWith(
      id: '$y',
      startDate: DateTime(y, 1, 1),
      endDate: DateTime(y, 1, 2),
    );
    holidays.loadYear = (_, y) => y == year
        ? Future.value(Result.success([value(y)]))
        : y == year + 1
        ? first.future
        : second.future;
    addTearDown(() {
      if (!first.isCompleted) first.complete(Result.success([]));
      if (!second.isCompleted) second.complete(Result.success([]));
    });
    await container.read(schoolHolidaysProvider.future);
    final oldYear = container
        .read(schoolHolidaysProvider.notifier)
        .loadHolidaysForYear(year + 1);
    final newestYear = container
        .read(schoolHolidaysProvider.notifier)
        .loadHolidaysForYear(year + 2);
    second.complete(Result.success([value(year + 2)]));
    await newestYear;
    first.complete(Result.success([value(year + 1)]));
    await oldYear;
    expect(
      container
          .read(schoolHolidaysProvider)
          .requireValue
          .allHolidays
          .map((h) => h.startDate.year),
      containsAll([year, year + 1, year + 2]),
    );
  });
}
