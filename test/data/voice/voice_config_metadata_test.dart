import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/data/models/duty_schedule_config.dart';
import 'package:dienstplan/data/models/mappers/config_mapper.dart';
import 'package:dienstplan/domain/voice/voice_schedule_metadata.dart';

void main() {
  Map<String, dynamic> asset() => jsonDecode(
    File('assets/schedules/bepo_zuege_polizei_bremen.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  test('old configs remain readable without metadata', () {
    final map = asset()..remove('voice_queries');
    expect(DutyScheduleConfig.fromMap(map).voiceMetadata, isNull);
  });
  test('metadata survives config round trip and training is duty', () {
    final c = DutyScheduleConfig.fromMap(asset());
    expect(c.voiceMetadata!.dayKinds['A-Tag'], VoiceDayKind.duty);
    expect(c.voiceMetadata!.dayKinds['-'], VoiceDayKind.free);
    expect(c.voiceMetadata!.dayKinds['unknown'], isNull);
    expect(
      toDataConfig(toDomainConfig(c)).toMap()['voice_queries'],
      c.toMap()['voice_queries'],
    );
    expect(c.voiceMetadata!.shiftCycle, ['F', 'S', 'N']);
  });
  test('invalid cycle and classification are rejected', () {
    for (final metadata in [
      {
        'day_kinds': {'F': 'free'},
        'shift_cycle': ['F'],
      },
      {
        'day_kinds': {'F': 'duty'},
        'shift_cycle': ['F', 'F'],
      },
      {
        'day_kinds': {'F': 'unknown'},
        'shift_cycle': <String>[],
      },
    ]) {
      expect(
        () =>
            DutyScheduleConfig.fromMap({...asset(), 'voice_queries': metadata}),
        throwsFormatException,
      );
    }
  });
}
