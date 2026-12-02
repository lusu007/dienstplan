import 'dart:async';
import 'dart:io';

import 'package:dienstplan/core/cache/settings_cache.dart';
import 'package:dienstplan/core/constants/prefs_keys.dart';
import 'package:dienstplan/core/di/riverpod_providers.dart';
import 'package:dienstplan/core/initialization/app_initializer.dart';
import 'package:dienstplan/data/services/language_service.dart';
import 'package:dienstplan/data/services/sentry_service.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/use_cases/get_settings_use_case.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_split_layout_notifier.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_notifier.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_ui_state.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_ui_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/startup_test_fakes.dart';

class _PendingHolidays extends SchoolHolidaysNotifier {
  final Completer<SchoolHolidaysUiState> pending;
  _PendingHolidays(this.pending);
  @override
  Future<SchoolHolidaysUiState> build() => pending.future;
}

class _PendingSettings extends SettingsNotifier {
  final Completer<SettingsUiState> pending;
  _PendingSettings(this.pending);
  @override
  Future<SettingsUiState> build() => pending.future;
}

class _BootstrapBinding extends AutomatedTestWidgetsFlutterBinding {
  final capturedCallbacks = <FrameCallback>[];
  @override
  void addPostFrameCallback(
    FrameCallback callback, {
    String debugLabel = 'callback',
  }) {
    capturedCallbacks.add(callback);
  }
}

void main() {
  final binding = _BootstrapBinding();
  setUp(() => binding.capturedCallbacks.clear());
  tearDown(() => binding.capturedCallbacks.clear());
  setUp(() async {
    SettingsCache.clearCache();
    SharedPreferences.setMockInitialValues({
      kPrefsKeyCalendarSplitLayout: true,
    });
    final directory = await Directory.systemTemp.createTemp(
      'dienstplan-startup-test-',
    );
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => directory.path);
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
      SettingsCache.clearCache();
    });
  });

  test(
    'bootstrap completes while an enabled holiday request is unresolved',
    () async {
      final pending = Completer<SchoolHolidaysUiState>();
      final settings = StartupSettingsRepository(
        const Settings(
          showSchoolHolidays: true,
          schoolHolidayStateCode: 'HB',
          themePreference: ThemePreference.dark,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sentryServiceProvider.overrideWith((ref) async => SentryService()),
          languageServiceProvider.overrideWith(
            (ref) async => LanguageService(),
          ),
          settingsProvider.overrideWith(StartupSettings.new),
          getSettingsUseCaseProvider.overrideWith(
            (ref) async => GetSettingsUseCase(settings),
          ),
          schoolHolidaysProvider.overrideWith(() => _PendingHolidays(pending)),
        ],
      );
      // Start the request explicitly: it must really be pending, not merely absent.
      final holiday = container.read(schoolHolidaysProvider.future);
      final bootstrap = AppInitializer.initialize(container: container);
      addTearDown(() async {
        if (!pending.isCompleted) {
          pending.complete(SchoolHolidaysUiState.initial());
        }
        await holiday;
        await bootstrap;
        binding.capturedCallbacks.clear();
        container.dispose();
      });
      expect(
        await bootstrap.timeout(const Duration(seconds: 1)),
        same(container),
      );
      expect(pending.isCompleted, isFalse);
      expect(container.read(schoolHolidaysProvider).isLoading, isTrue);
      expect(
        container.read(settingsProvider).requireValue.themePreference,
        ThemePreference.dark,
      );
      expect(
        container
            .read(languageServiceProvider)
            .requireValue
            .currentLocale
            .languageCode,
        'de',
      );
      expect(container.read(calendarSplitLayoutProvider), isTrue);
      expect(binding.capturedCallbacks, hasLength(1));
    },
  );

  test(
    'bootstrap still waits for settings and retains the selected theme',
    () async {
      final pending = Completer<SettingsUiState>();
      final settingsStarted = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          sentryServiceProvider.overrideWith((ref) async => SentryService()),
          languageServiceProvider.overrideWith(
            (ref) async => LanguageService(),
          ),
          settingsProvider.overrideWith(() {
            settingsStarted.complete();
            return _PendingSettings(pending);
          }),
          getSettingsUseCaseProvider.overrideWith(
            (ref) async => GetSettingsUseCase(
              StartupSettingsRepository(
                const Settings(showSchoolHolidays: false),
              ),
            ),
          ),
        ],
      );
      var completed = false;
      final bootstrap = AppInitializer.initialize(container: container)
          .then((value) {
            completed = true;
            return value;
          });
      addTearDown(() async {
        if (!pending.isCompleted) pending.complete(SettingsUiState.initial());
        await bootstrap;
        binding.capturedCallbacks.clear();
        container.dispose();
      });
      await settingsStarted.future;
      expect(completed, isFalse);
      expect(binding.capturedCallbacks, isEmpty);
      pending.complete(
        SettingsUiState.initial().copyWith(
          themePreference: ThemePreference.dark,
        ),
      );
      expect(await bootstrap, same(container));
      expect(
        container.read(settingsProvider).requireValue.themePreference,
        ThemePreference.dark,
      );
    },
  );
}
