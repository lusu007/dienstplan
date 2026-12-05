import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pub_semver/pub_semver.dart';

import '../models/duty_schedule_config.dart' as data;
import '../models/mappers/config_mapper.dart';
import '../../domain/entities/duty_schedule_config.dart';

/// Loads immutable snapshots without syncing, deleting or rewriting user files.
class VoiceConfigCatalog {
  const VoiceConfigCatalog({this.directory});
  final Directory? directory;
  static const assets = [
    'assets/schedules/2-schicht-5-tage.json',
    'assets/schedules/bepo_zuege_polizei_bremen.json',
    'assets/schedules/esd_polizei_bremen.json',
    'assets/schedules/lehe_opb_bremenhaven.json',
    'assets/schedules/leherheide_opb_bremenhaven.json',
  ];
  Future<List<DutyScheduleConfig>> load() async {
    final configs = <String, DutyScheduleConfig>{};
    void add(String json, {required bool bundled}) {
      final c = toDomainConfig(
        data.DutyScheduleConfig.fromMap(
          jsonDecode(json) as Map<String, dynamic>,
        ),
      );
      final old = configs[c.name];
      if (old == null ||
          _version(c.version) > _version(old.version) ||
          (bundled && _version(c.version) == _version(old.version))) {
        configs[c.name] = c;
      }
    }

    final dir =
        directory ??
        Directory('${(await getApplicationDocumentsDirectory()).path}/configs');
    if (dir.existsSync()) {
      final files = await dir.list().toList();
      files.sort((a, b) => a.path.compareTo(b.path));
      for (final f in files.whereType<File>().where(
        (f) => f.path.endsWith('.json'),
      )) {
        try {
          add(await f.readAsString(), bundled: false);
        } on FormatException {
          // Keep the file intact. A selected custom plan missing from the
          // resulting catalog is explicitly reported unavailable by the source.
        } on TypeError {
          // Invalid stored schema must not hide independent bundled plans.
        } on FileSystemException {
          // A disappearing or unreadable snapshot is unavailable, not free.
        }
      }
    }
    for (final asset in assets) {
      add(await rootBundle.loadString(asset), bundled: true);
    }
    return List.unmodifiable(configs.values);
  }

  static Version _version(String text) {
    final parts = text.split('-').first.split('.');
    while (parts.length < 3) {
      parts.add('0');
    }
    return Version.parse(
      '${parts.join('.')}${text.contains('-') ? '-${text.split('-').skip(1).join('-')}' : ''}',
    );
  }
}
