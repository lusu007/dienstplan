enum VoiceDayKind { duty, free }

class VoiceScheduleMetadata {
  VoiceScheduleMetadata({
    required Map<String, VoiceDayKind> dayKinds,
    required List<String> shiftCycle,
  }) : dayKinds = Map.unmodifiable(dayKinds),
       shiftCycle = List.unmodifiable(shiftCycle) {
    if (shiftCycle.toSet().length != shiftCycle.length ||
        shiftCycle.any((id) => dayKinds[id] != VoiceDayKind.duty)) {
      throw const FormatException('Invalid voice shift cycle');
    }
  }
  factory VoiceScheduleMetadata.fromMap(Map<String, dynamic> map) {
    final kinds = map['day_kinds'];
    final cycle = map['shift_cycle'];
    if (kinds is! Map || cycle is! List || cycle.any((v) => v is! String)) {
      throw const FormatException('Invalid voice metadata');
    }
    return VoiceScheduleMetadata(
      dayKinds: kinds.map(
        (k, v) => MapEntry(
          k as String,
          VoiceDayKind.values.firstWhere(
            (e) => e.name == v,
            orElse: () =>
                throw const FormatException('Invalid day classification'),
          ),
        ),
      ),
      shiftCycle: cycle.cast<String>(),
    );
  }
  final Map<String, VoiceDayKind> dayKinds;
  final List<String> shiftCycle;
  Map<String, Object?> toMap() => {
    'day_kinds': dayKinds.map((k, v) => MapEntry(k, v.name)),
    'shift_cycle': shiftCycle,
  };
}
