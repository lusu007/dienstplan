import '../entities/schedule.dart';
import 'voice_query.dart';
import 'voice_answer.dart';
import 'voice_query_session.dart';

class FreeTimeVoiceQueries {
  Future<VoiceAnswer> execute(VoiceQuerySession s) async {
    final q = s.query, c = await s.resolve(), t = s.today;
    final from = q.kind == VoiceQueryKind.freePeriod ? t : voiceDay(t, 1);
    final end = voiceDay(from, 365);
    final rows = s.selected(await s.load(c, t, end), c);
    final map = {for (final r in rows) voiceDate(r.date): r};
    Map<String, Schedule>? partner;
    if (q.kind == VoiceQueryKind.commonFree) {
      final p = await s.resolve(VoiceSubject.partner);
      partner = {
        for (final r in s.selected(await s.load(p, t, end), p))
          voiceDate(r.date): r,
      };
      // Classifications belong to their own plan, not to the user's plan.
      final own = map;
      final merged = <String, bool>{
        for (final key in own.keys)
          key: s.free(own[key]!, c) && s.free(partner[key]!, p),
      };
      return _period(
        s,
        rows,
        from,
        end,
        (r) => merged[voiceDate(r.date)] == true,
      );
    }
    return _period(s, rows, from, end, (r) => s.free(r, c));
  }

  VoiceAnswer _period(
    VoiceQuerySession s,
    List<Schedule> rows,
    DateTime from,
    DateTime end,
    bool Function(Schedule) free,
  ) {
    final today = rows.where((r) => r.date == s.today && free(r)).toList();
    final candidates = rows.where((r) => !r.date.isBefore(from)).toList();
    final first = candidates.indexWhere(free);
    if (first < 0) {
      return s.answer(
        status: VoiceStatus.notFound,
        todayRows: today,
        searched: end,
      );
    }
    var after = first;
    while (after < candidates.length && free(candidates[after])) {
      after++;
    }
    final continues = after == candidates.length;
    // For common-free the end of overlap is not necessarily the user's next duty.
    final next = s.query.kind == VoiceQueryKind.commonFree
        ? <Schedule>[]
        : candidates.skip(after).take(1).toList();
    return s.answer(
      todayRows: today,
      rows: next,
      start: candidates[first].date,
      end: candidates[after - 1].date,
      count: after - first,
      continues: continues,
      searched: end,
    );
  }
}
