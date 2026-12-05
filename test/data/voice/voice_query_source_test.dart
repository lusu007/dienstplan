import 'package:dienstplan/domain/use_cases/answer_voice_query_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/data/voice/voice_query_source_impl.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/repositories/settings_repository.dart';
import 'package:dienstplan/domain/voice/voice_query.dart';
import 'package:dienstplan/domain/voice/voice_answer.dart';
import 'package:dienstplan/domain/voice/voice_query_context.dart';

import '../../domain/voice/voice_queries_test.dart' as fixtures;

class SettingsRepo implements SettingsRepository {
  Settings? value = const Settings(
    activeConfigName: 'own',
    myDutyGroup: 'A',
    partnerConfigName: 'partner',
    partnerDutyGroup: 'A',
  );
  @override
  Future<Result<Settings?>> getSettings() async => Result.success(value);
  @override
  Future<Result<void>> saveSettings(Settings s) async => Result.success(null);
  @override
  Future<Result<void>> clearSettings() async => Result.success(null);
}

void main() {
  test('partner resolves its own configuration and settings refresh', () async {
    final settings = SettingsRepo();
    final s = VoiceQuerySourceImpl(
      settings: settings,
      loadConfigs: () async => [
        fixtures.config('own'),
        fixtures.config('partner'),
      ],
      readRange: (c, a, b) async => Result.success(<Schedule>[]),
      generate: (c, a, b) async => [],
    );
    expect(
      (await s.resolve(VoiceSubject.partner)).value.config.name,
      'partner',
    );
    settings.value = const Settings(activeConfigName: 'own', myDutyGroup: 'A');
    expect(
      ((await s.resolve(VoiceSubject.partner)).failure as VoiceQueryFailure)
          .status,
      VoiceStatus.needsPartner,
    );
    settings.value = null;
    expect(
      ((await s.resolve(VoiceSubject.self)).failure as VoiceQueryFailure)
          .status,
      VoiceStatus.needsSetup,
    );
  });
  test(
    'missing group row repairs from the generator rather than counts',
    () async {
      final c = fixtures.config('own'), day = DateTime(2026, 12, 4);
      var generated = false;
      final s = VoiceQuerySourceImpl(
        settings: SettingsRepo(),
        loadConfigs: () async => [c],
        readRange: (c, a, b) async => Result.success(<Schedule>[]),
        generate: (c, a, b) async {
          generated = true;
          return (await fixtures.Source().readCompleteRange(
            VoiceQueryContext(config: c, selectedGroupId: 'a', localeTag: 'de'),
            a,
            b,
          )).value;
        },
      );
      final context = (await s.resolve(VoiceSubject.self)).value;
      final result = await s.readCompleteRange(context, day, day);
      expect(generated, isTrue);
      expect(result.value.length, 2);
    },
  );
  test('common free uses a single settings and config snapshot', () async {
    final repository = SettingsRepo();
    var loads = 0;
    final source = VoiceQuerySourceImpl(
      settings: repository,
      loadConfigs: () async {
        loads++;
        return [fixtures.config('own'), fixtures.config('partner')];
      },
      readRange: (c, a, b) async => Result.success(<Schedule>[]),
      generate: (c, a, b) async {
        if (c.name == 'own') {
          repository.value = const Settings(
            activeConfigName: 'own',
            myDutyGroup: 'A',
            partnerConfigName: 'missing',
            partnerDutyGroup: 'A',
          );
        }
        return (await fixtures.Source().readCompleteRange(
          VoiceQueryContext(config: c, selectedGroupId: 'a', localeTag: 'de'),
          a,
          b,
        )).value;
      },
    );
    final answer = await AnswerVoiceQueryUseCase(
      source,
      fixtures.Clock(DateTime(2026, 12, 4)),
    ).execute(const VoiceQuery(kind: VoiceQueryKind.commonFree));
    expect(answer.status, VoiceStatus.success);
    expect(loads, 1);
  });
}
