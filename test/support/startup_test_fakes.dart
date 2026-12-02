import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/entities/school_holiday.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/repositories/settings_repository.dart';
import 'package:dienstplan/domain/repositories/school_holiday_repository.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_ui_state.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StartupSettingsRepository implements SettingsRepository {
  Settings settings;
  StartupSettingsRepository(this.settings);
  @override
  Future<Result<Settings?>> getSettings() async => Result.success(settings);
  @override
  Future<Result<void>> saveSettings(Settings value) async {
    settings = value;
    return Result.success(null);
  }

  @override
  Future<Result<void>> clearSettings() async => Result.success(null);
}

class StartupHolidayRepository implements SchoolHolidayRepository {
  final calls = <String>[];
  final requestedYears = <int>[];
  Future<Result<List<SchoolHoliday>>> Function(String, int)? loadYear;
  late Future<Result<List<SchoolHoliday>>> Function(String) load;
  @override
  Future<Result<List<SchoolHoliday>>> getSchoolHolidaysForRange({
    required String stateCode,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    calls.add(stateCode);
    requestedYears.add(startDate.year);
    return loadYear?.call(stateCode, startDate.year) ?? load(stateCode);
  }

  @override
  Future<Result<List<SchoolHoliday>>> getSchoolHolidays({
    required String stateCode,
    required int year,
  }) => getSchoolHolidaysForRange(
    stateCode: stateCode,
    startDate: DateTime(year),
    endDate: DateTime(year, 12, 31),
  );
  @override
  Future<Result<List<SchoolHoliday>>> refreshHolidays({
    required String stateCode,
    required int year,
  }) => getSchoolHolidays(stateCode: stateCode, year: year);
  @override
  Future<Result<List<SchoolHoliday>>> getCachedHolidays({
    required String stateCode,
    required int year,
  }) async => Result.success([]);
  @override
  Future<Result<void>> clearCache() async => Result.success(null);
}

class StartupSettings extends SettingsNotifier {
  @override
  Future<SettingsUiState> build() async => SettingsUiState.initial().copyWith(
    language: 'de',
    themePreference: ThemePreference.dark,
  );
}

class StartupSchedule extends ScheduleCoordinatorNotifier {
  @override
  Future<ScheduleUiState> build() async => ScheduleUiState.initial();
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
}
