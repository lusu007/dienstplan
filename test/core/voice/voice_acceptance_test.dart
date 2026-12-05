import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/core/voice/voice_runtime.dart';
import 'package:dienstplan/domain/use_cases/answer_voice_query_use_case.dart';

import '../../domain/voice/voice_queries_test.dart' as fixtures;

void main() {
  final cases = jsonDecode(
    File('test/fixtures/voice_queries.json').readAsStringSync(),
  ) as List;
  for (final value in cases) {
    final c = value as Map;
    test('accepted question: ${c['name']}', () async {
      final runtime = VoiceRuntime(
        AnswerVoiceQueryUseCase(
          c['name'] == 'groupNextNight'
              ? fixtures.ScenarioSource(otherDays: {5: 'N'})
              : fixtures.Source(),
          fixtures.Clock(DateTime(2026, 12, 4)),
        ),
      );
      final wire = await runtime.handle({
        'version': 1,
        'requestId': c['name'],
        'localeTag': 'de',
        'query': Map<String, Object?>.from(c['query'] as Map),
      });
      final answer = wire['answer'] as Map;
      expect(answer['status'], c['status']);
      if (c['firstDutyDate'] != null) {
        expect(
          ((answer['duties'] as List).first as Map)['date'],
          c['firstDutyDate'],
        );
      }
      expect(
        wire['spokenText'],
        isA<String>().having((s) => s.length, 'nonempty', greaterThan(10)),
      );
      expect(wire['spokenText'], isNot(contains('Uhr')));
    });
  }
}
