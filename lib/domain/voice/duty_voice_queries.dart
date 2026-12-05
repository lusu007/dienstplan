import 'voice_query.dart';
import 'voice_answer.dart';
import 'voice_query_session.dart';

class DutyVoiceQueries {
  Future<VoiceAnswer> execute(VoiceQuerySession s) async {
    final q = s.query, c = await s.resolve(), t = s.today;
    if (q.kind == VoiceQueryKind.dutiesOnDate) {
      return s.answer(rows: s.selected(await s.load(c, q.date!, q.date!), c));
    }
    if (q.kind == VoiceQueryKind.nextDuty) {
      final end = voiceDay(t, 366);
      final rows = s.selected(await s.load(c, t, end), c);
      final current = rows.where((r) => r.date == t && !s.free(r, c)).toList();
      final next = rows.where(
        (r) =>
            r.date.isAfter(t) &&
            !s.free(r, c) &&
            (q.dutyTypeId == null || r.dutyTypeId == q.dutyTypeId),
      );
      return s.answer(
        status: next.isEmpty ? VoiceStatus.notFound : VoiceStatus.success,
        rows: next.take(1).toList(),
        todayRows: current,
        searched: end,
      );
    }
    late DateTime start, end;
    switch (q.period!) {
      case VoicePeriod.week:
        start = voiceDay(t, 1 - t.weekday);
        end = voiceDay(start, 6);
      case VoicePeriod.weekend:
        start = voiceDay(t, t.weekday <= 6 ? 6 - t.weekday : -1);
        end = voiceDay(start, 1);
      case VoicePeriod.remainingMonth:
        start = voiceDay(t, 1);
        end = DateTime(t.year, t.month + 1, 0);
    }
    final rows = s.selected(await s.load(c, start, end), c);
    final today = q.kind == VoiceQueryKind.countDuties
        ? s
              .selected(await s.load(c, t, t), c)
              .where((r) => !s.free(r, c))
              .toList()
        : <Never>[];
    return s.answer(
      rows: q.kind == VoiceQueryKind.countDuties
          ? rows.where((r) => !s.free(r, c)).toList()
          : rows,
      todayRows: today,
      start: start,
      end: end,
      count: q.kind == VoiceQueryKind.countDuties
          ? rows.where((r) => !s.free(r, c)).length
          : null,
    );
  }
}
