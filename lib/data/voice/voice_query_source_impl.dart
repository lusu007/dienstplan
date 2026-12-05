import '../../domain/entities/settings.dart';
import '../../domain/entities/duty_schedule_config.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/failures/result.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/voice/voice_query.dart';
import '../../domain/voice/voice_answer.dart';
import '../../domain/voice/voice_query_context.dart';
import '../../domain/voice/voice_query_source.dart';

class VoiceQuerySourceImpl
    implements VoiceQuerySource, VoiceQuerySnapshotSource {
  const VoiceQuerySourceImpl({
    required this.settings,
    required this.loadConfigs,
    required this.readRange,
    required this.generate,
    this.settingsSnapshot,
    this.configSnapshot,
  });
  final Result<Settings?>? settingsSnapshot;
  final List<DutyScheduleConfig>? configSnapshot;
  final SettingsRepository settings;
  final Future<List<DutyScheduleConfig>> Function() loadConfigs;
  final Future<Result<List<Schedule>>> Function(
    DutyScheduleConfig,
    DateTime,
    DateTime,
  )
  readRange;
  final Future<List<Schedule>> Function(DutyScheduleConfig, DateTime, DateTime)
  generate;
  @override
  Future<VoiceQuerySource> snapshot() async {
    final selected = await settings.getSettings();
    final configs = selected.isSuccess && selected.valueIfSuccess != null
        ? List<DutyScheduleConfig>.unmodifiable(await loadConfigs())
        : <DutyScheduleConfig>[];
    return VoiceQuerySourceImpl(
      settings: settings,
      loadConfigs: loadConfigs,
      readRange: readRange,
      generate: generate,
      settingsSnapshot: selected,
      configSnapshot: configs,
    );
  }

  @override
  Future<Result<VoiceQueryContext>> resolve(
    VoiceSubject subject, {
    String? groupId,
  }) async {
    Result<VoiceQueryContext> fail(VoiceStatus s, String reason) =>
        Result.createFailure(VoiceQueryFailure(s, reason));
    final result = settingsSnapshot ?? await settings.getSettings();
    if (result.isFailure) return Result.createFailure(result.failure);
    final s = result.valueIfSuccess;
    if (s == null || s.activeConfigName == null || s.myDutyGroup == null) {
      return fail(VoiceStatus.needsSetup, 'setupRequired');
    }
    final partner = subject == VoiceSubject.partner;
    if (partner &&
        (s.partnerConfigName == null || s.partnerDutyGroup == null)) {
      return fail(VoiceStatus.needsPartner, 'partnerRequired');
    }
    final name = partner ? s.partnerConfigName : s.activeConfigName;
    final configs = configSnapshot ?? await loadConfigs();
    final matches = configs.where((c) => c.name == name).toList();
    if (matches.length != 1) {
      return fail(VoiceStatus.incompleteData, 'configMissing');
    }
    final c = matches.single;
    final selected = subject == VoiceSubject.group
        ? groupId
        : partner
        ? s.partnerDutyGroup
        : s.myDutyGroup;
    final groups = c.dutyGroups
        .where(
          (g) => subject == VoiceSubject.group
              ? g.id == selected
              : (g.id == selected || g.name == selected),
        )
        .toList();
    if (groups.length != 1) {
      return fail(VoiceStatus.needsClarification, 'unknownGroup');
    }
    return Result.success(
      VoiceQueryContext(
        config: c,
        selectedGroupId: groups.single.id,
        localeTag: s.language ?? 'de',
      ),
    );
  }

  @override
  Future<Result<List<Schedule>>> readCompleteRange(
    VoiceQueryContext context,
    DateTime start,
    DateTime end,
  ) async {
    final result = await readRange(context.config, start, end);
    if (result.isFailure) return result;
    final expected = <String>{
      for (var d = start; !d.isAfter(end); d = voiceDay(d, 1))
        for (final g in context.config.dutyGroups) '${voiceDate(d)}|${g.id}',
    };
    final keys = result.value
        .where((r) => r.configName == context.config.name && !r.isUserDefined)
        .map((r) => '${voiceDate(r.date)}|${r.dutyGroupId}')
        .toSet();
    if (!keys.containsAll(expected)) {
      return Result.success(await generate(context.config, start, end));
    }
    return result;
  }
}
