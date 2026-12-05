import '../entities/duty_schedule_config.dart';
import '../failures/failure.dart';
import 'voice_answer.dart';

class VoiceQueryContext {
  const VoiceQueryContext({
    required this.config,
    required this.selectedGroupId,
    required this.localeTag,
  });
  final DutyScheduleConfig config;
  final String selectedGroupId, localeTag;
}

class VoiceQueryFailure extends Failure {
  const VoiceQueryFailure(this.status, String reason)
    : super(code: FailureCode.validation, technicalMessage: reason);
  final VoiceStatus status;
}

class VoiceQueryException implements Exception {
  const VoiceQueryException(this.status, this.reason);
  final VoiceStatus status;
  final String reason;
}
