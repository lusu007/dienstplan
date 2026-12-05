import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/core/voice/voice_runtime.dart';
import 'package:dienstplan/domain/use_cases/answer_voice_query_use_case.dart';

import '../../domain/voice/voice_queries_test.dart' as fixtures;

void main() {
  test('runtime preserves request identities and speaks next duty without clock times', () async {
    final runtime = VoiceRuntime(
      AnswerVoiceQueryUseCase(
        fixtures.Source(),
        fixtures.Clock(DateTime(2026, 12, 4)),
      ),
    );
    final responses = await Future.wait([
      for (final id in ['a', 'b'])
        runtime.handle({
          'version': 1,
          'requestId': id,
          'localeTag': 'de',
          'query': {'kind': 'nextDuty'},
        }),
    ]);
    expect(responses.map((r) => r['requestId']), ['a', 'b']);
    final text = responses.first['spokenText'] as String;
    expect(text, contains('Heute'));
    expect(text, contains('Frühdienst'));
    expect(text, contains('Nachtdienst'));
    expect(text, contains('morgen'));
    expect(text.toLowerCase(), contains('laut'));
    expect(text, isNot(contains('Uhr')));
    expect((responses.first['answer'] as Map)['duties'], isNotEmpty);
  });
  test(
    'runtime rejects malformed inputs without poisoning following request',
    () async {
      final runtime = VoiceRuntime(
        AnswerVoiceQueryUseCase(
          fixtures.Source(),
          fixtures.Clock(DateTime(2026, 12, 4)),
        ),
      );
      expect(
        () => runtime.handle({
          'version': 1,
          'requestId': 'bad',
          'query': {'kind': 'dutiesOnDate', 'date': '15.9.'},
        }),
        throwsFormatException,
      );
      final response = await runtime.handle({
        'version': 1,
        'requestId': 'ok',
        'query': {'kind': 'nextDuty', 'subject': 'partner'},
      });
      expect(response['spokenText'], contains('Partner'));
      expect(response['requestId'], 'ok');
    },
  );
  test(
    'catalog exposes configured names and group overview names groups',
    () async {
      final runtime = VoiceRuntime(
        AnswerVoiceQueryUseCase(
          fixtures.Source(),
          fixtures.Clock(DateTime(2026, 12, 4)),
        ),
      );
      final catalog = await runtime.catalog();
      expect((catalog['groups'] as List).map((g) => (g as Map)['id']), [
        'a',
        'b',
      ]);
      final answer = await runtime.handle({
        'version': 1,
        'requestId': 'groups',
        'query': {
          'kind': 'dutiesOnDate',
          'allGroups': true,
          'date': '2026-12-04',
        },
      });
      expect(answer['spokenText'], contains('Gruppe A'));
      expect(answer['spokenText'], contains('Gruppe B'));
    },
  );
  test('explicit group answer names the group rather than the user', () async {
    final runtime = VoiceRuntime(
      AnswerVoiceQueryUseCase(
        fixtures.Source(),
        fixtures.Clock(DateTime(2026, 12, 4)),
      ),
    );
    final answer = await runtime.handle({
      'version': 1,
      'requestId': 'group-hit',
      'query': {
        'kind': 'nextDuty',
        'subject': 'group',
        'groupId': 'b',
        'dutyTypeId': 'S',
      },
    });
    expect(answer['spokenText'], contains('Gruppe B'));
    expect(answer['spokenText'], isNot(contains('Dein nächster')));
  });
  test('open free horizon reports only a verified lower bound', () async {
    final runtime = VoiceRuntime(
      AnswerVoiceQueryUseCase(
        fixtures.Source(allFree: true),
        fixtures.Clock(DateTime(2026, 12, 4)),
      ),
    );
    final answer = await runtime.handle({
      'version': 1,
      'requestId': 'open',
      'query': {'kind': 'freePeriod'},
    });
    expect(answer['spokenText'], contains('mindestens 366'));
    expect(answer['spokenText'], isNot(contains('geht über')));
    expect(answer['spokenText'], isNot(contains('insgesamt')));
  });
  test('disposed runtimes reject late requests and catalogs', () async {
    final runtime = VoiceRuntime(
      AnswerVoiceQueryUseCase(
        fixtures.Source(),
        fixtures.Clock(DateTime(2026, 12, 4)),
      ),
    );
    await runtime.dispose();
    expect(
      runtime.handle({
        'version': 1,
        'requestId': 'late',
        'query': {'kind': 'nextDuty'},
      }),
      throwsStateError,
    );
    expect(runtime.catalog(), throwsStateError);
  });
}
