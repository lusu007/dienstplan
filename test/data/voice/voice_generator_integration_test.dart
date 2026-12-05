import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/data/voice/voice_config_catalog.dart';
import 'package:dienstplan/data/voice/voice_query_source_impl.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/use_cases/answer_voice_query_use_case.dart';
import 'package:dienstplan/domain/voice/voice_query.dart';
import 'package:dienstplan/domain/voice/voice_answer.dart';
import 'package:dienstplan/shared/utils/schedule_isolate.dart';

import 'voice_query_source_test.dart' as settings;
import '../../domain/voice/voice_queries_test.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('every bundled plan answers a next duty from its real rhythm', () async {
    final dir = await Directory.systemTemp.createTemp('voice-generator');
    addTearDown(() => dir.delete(recursive: true));
    addTearDown(ScheduleGenerationIsolate.dispose);
    final configs = await VoiceConfigCatalog(directory: dir).load();
    for (final config in configs) {
      final repository = settings.SettingsRepo()
        ..value = Settings(
          activeConfigName: config.name,
          myDutyGroup: config.dutyGroups.first.name,
        );
      final source = VoiceQuerySourceImpl(
        settings: repository,
        loadConfigs: () async => configs,
        readRange: (c, a, b) async => Result.success(<Schedule>[]),
        generate: (c, a, b) => ScheduleGenerationIsolate.generateSchedules(
          config: c,
          startDate: a,
          endDate: b,
        ),
      );
      final answer = await AnswerVoiceQueryUseCase(
        source,
        fixtures.Clock(DateTime(2026, 12, 4)),
      ).execute(const VoiceQuery(kind: VoiceQueryKind.nextDuty));
      expect(answer.status, VoiceStatus.success, reason: config.name);
      expect(answer.duties.single.date.isAfter(DateTime(2026, 12, 4)), isTrue);
      expect(answer.duties.single.configName, config.name);
    }
  });
}
