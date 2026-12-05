import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/core/voice/voice_wire_codec.dart';
import 'package:dienstplan/domain/voice/voice_query.dart';

void main() {
  Map<String, Object?> request(Map<String, Object?> query) => {
    'version': 1,
    'requestId': 'one',
    'localeTag': 'de',
    'query': query,
  };
  test('preserves complete calendar dates and group overview', () {
    final parsed = VoiceWireCodec.decodeRequest(
      request({
        'kind': 'dutiesOnDate',
        'date': '2026-09-15',
        'allGroups': true,
      }),
    );
    expect(parsed.query.date, DateTime(2026, 9, 15));
    expect(parsed.query.allGroups, isTrue);
    expect(parsed.query.subject, VoiceSubject.self);
  });
  test('rejects unknown version, missing year and invalid calendar date', () {
    expect(
      () => VoiceWireCodec.decodeRequest({
        ...request({'kind': 'nextDuty'}),
        'version': 2,
      }),
      throwsFormatException,
    );
    for (final date in ['15.9.', '2026-02-30', '2026-09-15T00:00:00Z']) {
      expect(
        () => VoiceWireCodec.decodeRequest(
          request({'kind': 'dutiesOnDate', 'date': date}),
        ),
        throwsFormatException,
      );
    }
  });
  test('rejects unknown kinds and contradictory parameters', () {
    for (final query in <Map<String, Object?>>[
      {'kind': 'unknown'},
      {'kind': 'groupsForShift', 'date': '2026-09-15'},
      {'kind': 'nextDuty', 'subject': 'group'},
      {'kind': 'nextDuty', 'date': '2026-09-15'},
      {'kind': 'nextDuty', 'personalNotes': 'private'},
      {'kind': 'adjacentShift'},
      {'kind': 'nextDuty', 'allGroups': true},
    ]) {
      expect(
        () => VoiceWireCodec.decodeRequest(request(query)),
        throwsFormatException,
      );
    }
  });
}
