import '../entities/schedule.dart';
import 'voice_query.dart';

enum VoiceStatus {
  success,
  notFound,
  needsSetup,
  needsPartner,
  needsClarification,
  incompleteData,
  unsupportedSequence,
  failed,
}

class VoiceDuty {
  const VoiceDuty({
    required this.date,
    required this.dutyTypeId,
    required this.dutyLabel,
    required this.groupId,
    required this.groupName,
    required this.configName,
  });
  factory VoiceDuty.fromSchedule(Schedule s) => VoiceDuty(
    date: s.date,
    dutyTypeId: s.dutyTypeId,
    dutyLabel: s.service,
    groupId: s.dutyGroupId,
    groupName: s.dutyGroupName,
    configName: s.configName,
  );
  final DateTime date;
  final String dutyTypeId, dutyLabel, groupId, groupName, configName;
  Map<String, Object?> toMap() => {
    'date': voiceDate(date),
    'dutyTypeId': dutyTypeId,
    'dutyLabel': dutyLabel,
    'groupId': groupId,
    'groupName': groupName,
    'configName': configName,
  };
}

class VoiceAnswer {
  VoiceAnswer({
    required this.status,
    required this.kind,
    this.subject = VoiceSubject.self,
    this.allGroups = false,
    this.subjectName,
    this.asOfDate,
    this.direction,
    this.period,
    List<VoiceDuty> todayDuties = const [],
    List<VoiceDuty> duties = const [],
    this.referenceDuty,
    this.periodStart,
    this.periodEnd,
    this.searchedThrough,
    this.count,
    this.reasonCode,
    this.continuesBeyondHorizon = false,
  }) : todayDuties = List.unmodifiable(todayDuties),
       duties = List.unmodifiable(duties);
  final VoiceStatus status;
  final VoiceQueryKind kind;
  final VoiceSubject subject;
  final bool allGroups;
  final String? subjectName;
  // Frozen query context for phrasing; the structured wire answer stays unchanged.
  final DateTime? asOfDate;
  final ShiftDirection? direction;
  final VoicePeriod? period;
  final List<VoiceDuty> todayDuties, duties;
  final VoiceDuty? referenceDuty;
  final DateTime? periodStart, periodEnd, searchedThrough;
  final int? count;
  final String? reasonCode;
  final bool continuesBeyondHorizon;
  Map<String, Object?> toMap() => {
    'status': status.name,
    'kind': kind.name,
    'subject': subject.name,
    'allGroups': allGroups,
    if (subjectName != null) 'subjectName': subjectName,
    'todayDuties': todayDuties.map((d) => d.toMap()).toList(),
    'duties': duties.map((d) => d.toMap()).toList(),
    if (referenceDuty != null) 'referenceDuty': referenceDuty!.toMap(),
    if (periodStart != null) 'periodStart': voiceDate(periodStart!),
    if (periodEnd != null) 'periodEnd': voiceDate(periodEnd!),
    if (searchedThrough != null) 'searchedThrough': voiceDate(searchedThrough!),
    if (count != null) 'count': count,
    if (reasonCode != null) 'reasonCode': reasonCode,
    'continuesBeyondHorizon': continuesBeyondHorizon,
  };
}
