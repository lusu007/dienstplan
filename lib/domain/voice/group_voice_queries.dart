import 'voice_query.dart';
import 'voice_answer.dart';
import 'voice_query_context.dart';
import 'voice_query_session.dart';

class GroupVoiceQueries {
  Future<VoiceAnswer> execute(VoiceQuerySession s) async {
    final q = s.query, c = await s.resolve();
    if (q.kind != VoiceQueryKind.adjacentShift) {
      final rows = await s.load(c, q.date!, q.date!);
      return s.answer(
        rows: rows
            .where(
              (r) => q.allGroups ? !s.free(r, c) : r.dutyTypeId == q.dutyTypeId,
            )
            .toList(),
        start: q.date,
        end: q.date,
      );
    }
    final rows = s
        .selected(await s.load(c, s.today, voiceDay(s.today, 366)), c)
        .where((r) => !s.free(r, c));
    if (rows.isEmpty) {
      return s.answer(
        status: VoiceStatus.notFound,
        searched: voiceDay(s.today, 366),
      );
    }
    final reference = rows.first, cycle = c.config.voiceMetadata!.shiftCycle;
    final index = cycle.indexOf(reference.dutyTypeId);
    if (index < 0) {
      throw const VoiceQueryException(
        VoiceStatus.unsupportedSequence,
        'missingShiftCycle',
      );
    }
    final next = q.direction == ShiftDirection.next;
    final target = (index + (next ? 1 : -1) + cycle.length) % cycle.length;
    final delta = next ? (target == 0 ? 1 : 0) : (index == 0 ? -1 : 0);
    final date = voiceDay(reference.date, delta);
    final all = await s.load(c, date, date);
    return s.answer(
      rows: all.where((r) => r.dutyTypeId == cycle[target]).toList(),
      reference: reference,
      start: date,
      end: date,
    );
  }
}
