import '../entities/schedule.dart';
import 'voice_query.dart';
import 'voice_answer.dart';
import 'voice_query_context.dart';
import 'voice_query_source.dart';
import 'voice_schedule_metadata.dart';

class VoiceQuerySession {
  VoiceQuerySession(this.source, this.query, VoiceClock clock)
    : today = voiceDay(clock.today());
  final VoiceQuerySource source;
  final VoiceQuery query;
  final DateTime today;
  String? _subjectName;
  bool get _needsClassification =>
      query.allGroups ||
      [
        VoiceQueryKind.nextDuty,
        VoiceQueryKind.nextFree,
        VoiceQueryKind.freePeriod,
        VoiceQueryKind.commonFree,
        VoiceQueryKind.countDuties,
        VoiceQueryKind.adjacentShift,
      ].contains(query.kind);
  Future<VoiceQueryContext> resolve([VoiceSubject? subject]) async {
    final r = await source.resolve(
      subject ?? query.subject,
      groupId: query.groupId,
    );
    if (r.isFailure) {
      final f = r.failure;
      throw VoiceQueryException(
        f is VoiceQueryFailure ? f.status : VoiceStatus.failed,
        f.technicalMessage,
      );
    }
    final c = r.value;
    if (_needsClassification && c.config.voiceMetadata == null) {
      throw const VoiceQueryException(
        VoiceStatus.incompleteData,
        'missingClassification',
      );
    }
    if (query.dutyTypeId != null &&
        !c.config.dutyTypes.containsKey(query.dutyTypeId)) {
      throw const VoiceQueryException(
        VoiceStatus.needsClarification,
        'unknownDutyType',
      );
    }
    if (query.subject == VoiceSubject.group) {
      _subjectName = c.config.dutyGroups
          .firstWhere((g) => g.id == c.selectedGroupId)
          .name;
    }
    return c;
  }

  Future<List<Schedule>> load(
    VoiceQueryContext c,
    DateTime start,
    DateTime end,
  ) async {
    if (start.isAfter(end)) return [];
    if (start.isBefore(voiceDay(c.config.startDate))) {
      throw const VoiceQueryException(
        VoiceStatus.needsClarification,
        'beforePlanStart',
      );
    }
    final r = await source.readCompleteRange(c, start, end);
    if (r.isFailure) {
      throw const VoiceQueryException(
        VoiceStatus.incompleteData,
        'scheduleReadFailed',
      );
    }
    final rows = r.value
        .map((s) => s.copyWith(date: voiceDay(s.date)))
        .where(
          (s) =>
              !s.isUserDefined &&
              s.configName == c.config.name &&
              !s.date.isBefore(start) &&
              !s.date.isAfter(end),
        )
        .toList();
    final byKey = <String, List<Schedule>>{};
    for (final s in rows) {
      byKey
          .putIfAbsent('${voiceDate(s.date)}|${s.dutyGroupId}', () => [])
          .add(s);
    }
    for (var d = start; !d.isAfter(end); d = voiceDay(d, 1)) {
      for (final g in c.config.dutyGroups) {
        final matches = byKey['${voiceDate(d)}|${g.id}'];
        if (matches == null ||
            matches.length != 1 ||
            !c.config.dutyTypes.containsKey(matches.single.dutyTypeId) ||
            (_needsClassification &&
                c.config.voiceMetadata!.dayKinds[matches.single.dutyTypeId] ==
                    null)) {
          throw const VoiceQueryException(
            VoiceStatus.incompleteData,
            'incompleteCoverage',
          );
        }
      }
    }
    rows.sort((a, b) {
      final d = a.date.compareTo(b.date);
      return d != 0 ? d : a.dutyGroupName.compareTo(b.dutyGroupName);
    });
    return rows;
  }

  List<Schedule> selected(List<Schedule> rows, VoiceQueryContext c) =>
      rows.where((s) => s.dutyGroupId == c.selectedGroupId).toList();
  bool free(Schedule s, VoiceQueryContext c) =>
      c.config.voiceMetadata!.dayKinds[s.dutyTypeId] == VoiceDayKind.free;
  List<VoiceDuty> duties(Iterable<Schedule> rows) =>
      rows.map(VoiceDuty.fromSchedule).toList();
  VoiceAnswer answer({
    VoiceStatus status = VoiceStatus.success,
    List<Schedule> rows = const [],
    List<Schedule> todayRows = const [],
    Schedule? reference,
    DateTime? start,
    DateTime? end,
    DateTime? searched,
    int? count,
    bool continues = false,
  }) => VoiceAnswer(
    status: status,
    kind: query.kind,
    subject: query.subject,
    subjectName: _subjectName,
    asOfDate: today,
    direction: query.direction,
    period: query.period,
    allGroups: query.allGroups,
    duties: duties(rows),
    todayDuties: duties(todayRows),
    referenceDuty: reference == null ? null : VoiceDuty.fromSchedule(reference),
    periodStart: start,
    periodEnd: end,
    searchedThrough: searched,
    count: count,
    continuesBeyondHorizon: continues,
  );
}
