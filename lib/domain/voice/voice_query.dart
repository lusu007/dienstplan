enum VoiceQueryKind {
  nextDuty,
  dutiesOnDate,
  groupsForShift,
  adjacentShift,
  nextFree,
  freePeriod,
  commonFree,
  dutiesInPeriod,
  countDuties,
}

enum VoiceSubject { self, partner, group }

enum VoicePeriod { week, weekend, remainingMonth }

enum ShiftDirection { previous, next }

class VoiceQuery {
  const VoiceQuery({
    required this.kind,
    this.subject = VoiceSubject.self,
    this.allGroups = false,
    this.date,
    this.period,
    this.dutyTypeId,
    this.groupId,
    this.direction,
  });
  final VoiceQueryKind kind;
  final VoiceSubject subject;
  final bool allGroups;
  final DateTime? date;
  final VoicePeriod? period;
  final String? dutyTypeId;
  final String? groupId;
  final ShiftDirection? direction;
}

abstract interface class VoiceClock {
  DateTime today();
}

class LocalVoiceClock implements VoiceClock {
  @override
  DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}

DateTime voiceDay(DateTime d, [int offset = 0]) =>
    DateTime(d.year, d.month, d.day + offset);
String voiceDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
