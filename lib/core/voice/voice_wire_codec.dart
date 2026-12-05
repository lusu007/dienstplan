import '../../domain/voice/voice_query.dart';
import '../../domain/voice/voice_answer.dart';

class VoiceWireRequest {
  const VoiceWireRequest(this.requestId, this.localeTag, this.query);
  final String requestId, localeTag;
  final VoiceQuery query;
}

class VoiceWireCodec {
  static T _enum<T extends Enum>(List<T> values, Object? raw) =>
      values.firstWhere(
        (v) => v.name == raw,
        orElse: () => throw const FormatException('Unknown enum value'),
      );
  static VoiceWireRequest decodeRequest(Map<String, Object?> data) {
    if (data['version'] != 1 ||
        data['requestId'] is! String ||
        (data['requestId'] as String).isEmpty ||
        data['query'] is! Map) {
      throw const FormatException('Invalid voice request');
    }
    final q = Map<String, Object?>.from(data['query'] as Map);
    const keys = {
      'kind',
      'subject',
      'allGroups',
      'date',
      'period',
      'dutyTypeId',
      'groupId',
      'direction',
    };
    if (q.keys.any((k) => !keys.contains(k))) {
      throw const FormatException('Unknown parameter');
    }
    final kind = _enum(VoiceQueryKind.values, q['kind']);
    final subject = _enum(VoiceSubject.values, q['subject'] ?? 'self');
    final period = q['period'] == null
        ? null
        : _enum(VoicePeriod.values, q['period']);
    final direction = q['direction'] == null
        ? null
        : _enum(ShiftDirection.values, q['direction']);
    DateTime? date;
    if (q['date'] != null) {
      final raw = q['date'];
      if (raw is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
        throw const FormatException('Complete date required');
      }
      date = DateTime.tryParse(raw);
      if (date == null || voiceDate(date) != raw || date.year < 1) {
        throw const FormatException('Invalid calendar date');
      }
    }
    for (final key in ['dutyTypeId', 'groupId']) {
      if (q[key] != null &&
          (q[key] is! String || (q[key] as String).trim().isEmpty)) {
        throw const FormatException('Invalid identifier');
      }
    }
    if (q['allGroups'] != null && q['allGroups'] is! bool) {
      throw const FormatException('Invalid group overview');
    }
    final all = q['allGroups'] == true;
    final onDate =
        kind == VoiceQueryKind.dutiesOnDate ||
        kind == VoiceQueryKind.groupsForShift;
    final inPeriod =
        kind == VoiceQueryKind.dutiesInPeriod ||
        kind == VoiceQueryKind.countDuties;
    if (onDate != (date != null) ||
        inPeriod != (period != null) ||
        (kind == VoiceQueryKind.adjacentShift) != (direction != null) ||
        (subject == VoiceSubject.group) != (q['groupId'] != null) ||
        (all &&
            (kind != VoiceQueryKind.dutiesOnDate ||
                subject != VoiceSubject.self)) ||
        (kind == VoiceQueryKind.groupsForShift && q['dutyTypeId'] == null) ||
        (q['dutyTypeId'] != null &&
            ![
              VoiceQueryKind.nextDuty,
              VoiceQueryKind.groupsForShift,
            ].contains(kind)) ||
        (kind == VoiceQueryKind.commonFree && subject != VoiceSubject.self)) {
      throw const FormatException('Invalid parameter combination');
    }
    final locale = data['localeTag'] ?? 'de';
    if (locale is! String) throw const FormatException('Invalid locale');
    return VoiceWireRequest(
      data['requestId'] as String,
      locale,
      VoiceQuery(
        kind: kind,
        subject: subject,
        allGroups: all,
        date: date,
        period: period,
        dutyTypeId: q['dutyTypeId'] as String?,
        groupId: q['groupId'] as String?,
        direction: direction,
      ),
    );
  }

  static Map<String, Object?> encodeResponse(
    VoiceWireRequest request,
    VoiceAnswer answer,
    String spokenText,
  ) => {
    'version': 1,
    'requestId': request.requestId,
    'answer': answer.toMap(),
    'spokenText': spokenText,
  };
}
