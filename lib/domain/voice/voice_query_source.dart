import '../entities/schedule.dart';
import '../failures/result.dart';
import 'voice_query.dart';
import 'voice_query_context.dart';

abstract interface class VoiceQuerySource {
  Future<Result<VoiceQueryContext>> resolve(
    VoiceSubject subject, {
    String? groupId,
  });
  Future<Result<List<Schedule>>> readCompleteRange(
    VoiceQueryContext context,
    DateTime start,
    DateTime end,
  );
}

/// Captures settings and configuration once for the complete multi-plan request.
abstract interface class VoiceQuerySnapshotSource {
  Future<VoiceQuerySource> snapshot();
}
