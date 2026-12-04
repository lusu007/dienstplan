import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/database_constants.dart';
import '../../domain/entities/settings.dart';
import '../../domain/failures/result.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/voice/voice_answer.dart';
import '../../domain/voice/voice_query_context.dart';

/// Private read-only connection: never recovers or rolls back the UI connection,
/// initializes a database, runs migrations, or participates in log rotation.
class VoiceSettingsRepository implements SettingsRepository {
  VoiceSettingsRepository({
    DatabaseFactory? factory,
    Future<String> Function()? databasePath,
  }) : _factory = factory ?? databaseFactorySqflitePlugin,
       _path = databasePath;
  final DatabaseFactory _factory;
  final Future<String> Function()? _path;
  @override
  Future<Result<Settings?>> getSettings() async {
    Database? db;
    try {
      final name =
          await (_path?.call() ??
              _factory.getDatabasesPath().then(
                (dir) => path.join(dir, 'dienstplan.db'),
              ));
      if (!await _factory.databaseExists(name)) return Result.success(null);
      db = await _factory.openDatabase(
        name,
        options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
      );
      if (await db.getVersion() != kDatabaseCurrentVersion) {
        return Result.createFailure(
          const VoiceQueryFailure(
            VoiceStatus.incompleteData,
            'settingsMigrationRequired',
          ),
        );
      }
      final rows = await db.query('settings', limit: 1);
      if (rows.isEmpty) return Result.success(null);
      final row = rows.single;
      String? text(String key) =>
          row[key] is String ? row[key] as String : null;
      return Result.success(
        Settings(
          language: text('language'),
          activeConfigName: text('active_config_name'),
          myDutyGroup: text('my_duty_group'),
          partnerConfigName: text('partner_config_name'),
          partnerDutyGroup: text('partner_duty_group'),
        ),
      );
    } catch (_) {
      return Result.createFailure(
        const VoiceQueryFailure(
          VoiceStatus.incompleteData,
          'settingsUnavailable',
        ),
      );
    } finally {
      await db?.close();
    }
  }

  @override
  Future<Result<void>> saveSettings(Settings settings) =>
      throw UnsupportedError('Voice settings are read-only');
  @override
  Future<Result<void>> clearSettings() =>
      throw UnsupportedError('Voice settings are read-only');
}
