import '../voice/voice_query.dart';
import '../voice/voice_answer.dart';
import '../voice/voice_query_source.dart';
import '../voice/voice_query_context.dart';
import '../voice/voice_query_session.dart';
import '../voice/duty_voice_queries.dart';
import '../voice/free_time_voice_queries.dart';
import '../voice/group_voice_queries.dart';

class AnswerVoiceQueryUseCase {
  const AnswerVoiceQueryUseCase(this.source, this.clock);
  final VoiceQuerySource source;
  final VoiceClock clock;
  Future<VoiceAnswer> execute(VoiceQuery query) async {
    try {
      final frozen = source is VoiceQuerySnapshotSource
          ? await (source as VoiceQuerySnapshotSource).snapshot()
          : source;
      final s = VoiceQuerySession(frozen, query, clock);
      if (query.allGroups ||
          [
            VoiceQueryKind.groupsForShift,
            VoiceQueryKind.adjacentShift,
          ].contains(query.kind)) {
        return await GroupVoiceQueries().execute(s);
      }
      if ([
        VoiceQueryKind.nextFree,
        VoiceQueryKind.freePeriod,
        VoiceQueryKind.commonFree,
      ].contains(query.kind)) {
        return await FreeTimeVoiceQueries().execute(s);
      }
      return await DutyVoiceQueries().execute(s);
    } on VoiceQueryException catch (e) {
      return VoiceAnswer(
        status: e.status,
        kind: query.kind,
        subject: query.subject,
        reasonCode: e.reason,
      );
    } catch (_) {
      return VoiceAnswer(
        status: VoiceStatus.failed,
        kind: query.kind,
        subject: query.subject,
        reasonCode: 'queryFailed',
      );
    }
  }
}
