import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:dienstplan/data/voice/voice_settings_repository.dart';
import 'package:dienstplan/core/constants/database_constants.dart';

void main() {
  sqfliteFfiInit();
  test('voice reader cannot roll back an open UI transaction', () async {
    final dir = await Directory.systemTemp.createTemp('voice-sqlite');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/dienstplan.db';
    final ui = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: kDatabaseCurrentVersion,
        onCreate: (db, v) async {
          await db.execute(
            'CREATE TABLE settings (active_config_name TEXT, my_duty_group TEXT, partner_config_name TEXT, partner_duty_group TEXT, language TEXT)',
          );
          await db.insert('settings', {
            'active_config_name': 'before',
            'my_duty_group': 'A',
          });
        },
      ),
    );
    addTearDown(ui.close);
    await ui.rawQuery('PRAGMA journal_mode=WAL');
    final reader = VoiceSettingsRepository(
      factory: databaseFactoryFfi,
      databasePath: () async => path,
    );
    await ui.transaction((tx) async {
      await tx.update('settings', {'active_config_name': 'after'});
      final during = await reader.getSettings();
      expect(during.isSuccess, isTrue);
      expect(during.valueIfSuccess!.activeConfigName, 'before');
    });
    expect(
      (await reader.getSettings()).valueIfSuccess!.activeConfigName,
      'after',
    );
    expect((await ui.query('settings')).single['active_config_name'], 'after');
  });
  test('absent database stays absent and requires setup', () async {
    final dir = await Directory.systemTemp.createTemp('voice-empty');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/missing.db';
    final result = await VoiceSettingsRepository(
      factory: databaseFactoryFfi,
      databasePath: () async => path,
    ).getSettings();
    expect(result.isSuccess, isTrue);
    expect(result.valueIfSuccess, isNull);
    expect(File(path).existsSync(), isFalse);
  });
  test('old schema is not migrated by a voice request', () async {
    final dir = await Directory.systemTemp.createTemp('voice-old');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/old.db';
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, v) =>
            db.execute('CREATE TABLE settings (language TEXT)'),
      ),
    );
    addTearDown(db.close);
    final result = await VoiceSettingsRepository(
      factory: databaseFactoryFfi,
      databasePath: () async => path,
    ).getSettings();
    expect(result.isFailure, isTrue);
    expect(await db.getVersion(), 1);
  });
}
