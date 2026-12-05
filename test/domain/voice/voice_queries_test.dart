import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/domain/entities/duty_schedule_config.dart';
import 'package:dienstplan/domain/entities/meta.dart';
import 'package:dienstplan/domain/entities/duty_type.dart';
import 'package:dienstplan/domain/entities/duty_group.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/failures/result.dart';
import 'package:dienstplan/domain/voice/voice_query.dart';
import 'package:dienstplan/domain/voice/voice_answer.dart';
import 'package:dienstplan/domain/voice/voice_query_source.dart';
import 'package:dienstplan/domain/voice/voice_query_context.dart';
import 'package:dienstplan/domain/voice/voice_schedule_metadata.dart';
import 'package:dienstplan/domain/use_cases/answer_voice_query_use_case.dart';

class Clock implements VoiceClock {
  Clock(this.day);
  final DateTime day;
  @override
  DateTime today() => day;
}

DutyScheduleConfig config(String name) => DutyScheduleConfig(
  version: '1',
  meta: Meta(
    name: name,
    description: '',
    startDate: DateTime(2026),
    startWeekDay: 'Monday',
    days: const [],
  ),
  dutyTypes: const {
    'F': DutyType(label: 'Frühdienst'),
    'S': DutyType(label: 'Spätdienst'),
    'N': DutyType(label: 'Nachtdienst'),
    '-': DutyType(label: 'Frei'),
    'A': DutyType(label: 'Ausbildung', isAllDay: true),
  },
  dutyTypeOrder: const ['F', 'S', 'N', '-'],
  rhythms: const {},
  dutyGroups: const [
    DutyGroup(id: 'a', name: 'A', rhythm: 'r', offsetWeeks: 0),
    DutyGroup(id: 'b', name: 'B', rhythm: 'r', offsetWeeks: 0),
  ],
  voiceMetadata: VoiceScheduleMetadata(
    dayKinds: {
      'F': VoiceDayKind.duty,
      'S': VoiceDayKind.duty,
      'N': VoiceDayKind.duty,
      'A': VoiceDayKind.duty,
      '-': VoiceDayKind.free,
    },
    shiftCycle: ['F', 'S', 'N'],
  ),
);

class Source implements VoiceQuerySource {
  Source({this.gap = false, this.allFree = false});
  final bool gap, allFree;
  final own = config('own'), partner = config('partner');
  @override
  Future<Result<VoiceQueryContext>> resolve(
    VoiceSubject subject, {
    String? groupId,
  }) async => Result.success(
    VoiceQueryContext(
      config: subject == VoiceSubject.partner ? partner : own,
      selectedGroupId: groupId ?? 'a',
      localeTag: 'de',
    ),
  );
  @override
  Future<Result<List<Schedule>>> readCompleteRange(
    VoiceQueryContext c,
    DateTime start,
    DateTime end,
  ) async {
    final rows = <Schedule>[];
    for (var d = start; !d.isAfter(end); d = voiceDay(d, 1)) {
      for (final g in c.config.dutyGroups) {
        if (gap && d == DateTime(2026, 12, 5) && g.id == 'a') continue;
        final isPartner = c.config.name == 'partner';
        final id = allFree
            ? '-'
            : g.id == 'b'
            ? 'S'
            : d.day == 4
            ? (isPartner ? 'S' : 'F')
            : d.day == 5
            ? (isPartner ? 'F' : '-')
            : d.day == 6
            ? (isPartner ? '-' : 'N')
            : '-';
        rows.add(
          Schedule(
            date: d,
            service: c.config.dutyTypes[id]!.label,
            dutyGroupId: g.id,
            dutyTypeId: id,
            dutyGroupName: g.name,
            configName: c.config.name,
          ),
        );
      }
    }
    return Result.success(rows);
  }
}

void main() {
  Future<VoiceAnswer> ask(VoiceQuery q, {Source? source, DateTime? today}) =>
      AnswerVoiceQueryUseCase(
        source ?? Source(),
        Clock(today ?? DateTime(2026, 12, 4)),
      ).execute(q);
  test('next duty starts tomorrow and reports today separately', () async {
    final a = await ask(const VoiceQuery(kind: VoiceQueryKind.nextDuty));
    expect(a.status, VoiceStatus.success);
    expect(a.todayDuties.single.dutyTypeId, 'F');
    expect(a.duties.single.date, DateTime(2026, 12, 6));
    expect(a.duties.single.dutyTypeId, 'N');
  });
  test('partner uses partner configuration', () async {
    final a = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.nextDuty,
        subject: VoiceSubject.partner,
      ),
    );
    expect(a.duties.single.date, DateTime(2026, 12, 5));
    expect(a.duties.single.configName, 'partner');
  });
  test('specific dates include today and past', () async {
    final a = await ask(
      VoiceQuery(
        kind: VoiceQueryKind.dutiesOnDate,
        date: DateTime(2026, 12, 4),
      ),
      today: DateTime(2026, 12, 8),
    );
    expect(a.duties.single.dutyTypeId, 'F');
  });
  test('next night skips today and monthly count excludes today', () async {
    final a = await ask(
      const VoiceQuery(kind: VoiceQueryKind.nextDuty, dutyTypeId: 'N'),
    );
    expect(a.duties.single.date, DateTime(2026, 12, 6));
    final b = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.countDuties,
        period: VoicePeriod.remainingMonth,
      ),
    );
    expect(b.count, 1);
  });
  test('group lookup and overview return actual groups', () async {
    final a = await ask(
      VoiceQuery(
        kind: VoiceQueryKind.groupsForShift,
        date: DateTime(2026, 12, 4),
        dutyTypeId: 'S',
      ),
    );
    expect(a.duties.single.groupId, 'b');
    final b = await ask(
      VoiceQuery(
        kind: VoiceQueryKind.dutiesOnDate,
        date: DateTime(2026, 12, 5),
        allGroups: true,
      ),
    );
    expect(b.duties.map((d) => d.groupId), ['b']);
  });
  test(
    'handover uses following shift on same date and previous date wrap',
    () async {
      final a = await ask(
        const VoiceQuery(
          kind: VoiceQueryKind.adjacentShift,
          direction: ShiftDirection.next,
        ),
      );
      expect(a.referenceDuty!.dutyTypeId, 'F');
      expect(a.duties.single.dutyTypeId, 'S');
      final b = await ask(
        const VoiceQuery(
          kind: VoiceQueryKind.adjacentShift,
          direction: ShiftDirection.previous,
        ),
      );
      expect(b.periodStart, DateTime(2026, 12, 3));
    },
  );
  test('next free and current free period count calendar days', () async {
    final a = await ask(const VoiceQuery(kind: VoiceQueryKind.nextFree));
    expect(a.periodStart, DateTime(2026, 12, 5));
    final b = await ask(
      const VoiceQuery(kind: VoiceQueryKind.freePeriod),
      today: DateTime(2026, 12, 5),
    );
    expect(b.count, 1);
    expect(b.duties.single.date, DateTime(2026, 12, 6));
  });
  test('common free intersects different plans', () async {
    final a = await ask(const VoiceQuery(kind: VoiceQueryKind.commonFree));
    expect(a.periodStart, DateTime(2026, 12, 7));
    expect(a.periodEnd, DateTime(2027, 1, 3));
    expect(a.continuesBeyondHorizon, isFalse);
  });
  test('missing row is incomplete data not free', () async {
    final a = await ask(
      const VoiceQuery(kind: VoiceQueryKind.nextFree),
      source: Source(gap: true),
    );
    expect(a.status, VoiceStatus.incompleteData);
  });
  test('open ended free period has no fabricated end or next duty', () async {
    final a = await ask(
      const VoiceQuery(kind: VoiceQueryKind.freePeriod),
      source: Source(allFree: true),
    );
    expect(a.count, 366);
    expect(a.duties, isEmpty);
    expect(a.continuesBeyondHorizon, isTrue);
    expect(a.searchedThrough, DateTime(2027, 12, 4));
  });
  test('last day of month has zero remaining duties', () async {
    final a = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.countDuties,
        period: VoicePeriod.remainingMonth,
      ),
      today: DateTime(2026, 12, 31),
    );
    expect(a.count, 0);
  });
  test('UTC stored dates behave as local calendar days', () async {
    final a = await ask(
      const VoiceQuery(kind: VoiceQueryKind.nextDuty),
      source: UtcSource(),
    );
    expect(a.status, VoiceStatus.success);
    expect(a.todayDuties.single.dutyTypeId, 'F');
    expect(a.duties.single.date, DateTime(2026, 12, 6));
  });
  test('two shift cycle wraps from late to early on the next day', () async {
    final a = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.adjacentShift,
        direction: ShiftDirection.next,
      ),
      source: ScenarioSource(
        ownDays: {4: 'S'},
        otherDays: {5: 'F'},
        cycle: ['F', 'S'],
      ),
    );
    expect(a.periodStart, DateTime(2026, 12, 5));
    expect(a.duties.single.groupId, 'b');
  });
  test('night successor wraps to early on the next day', () async {
    final a = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.adjacentShift,
        direction: ShiftDirection.next,
      ),
      source: ScenarioSource(ownDays: {4: 'N'}, otherDays: {5: 'F'}),
    );
    expect(a.periodStart, DateTime(2026, 12, 5));
    expect(a.duties.single.dutyTypeId, 'F');
  });
  test('special duty and unknown cycles never invent a successor', () async {
    for (final source in [
      ScenarioSource(ownDays: {4: 'A'}),
      ScenarioSource(cycle: []),
    ]) {
      final a = await ask(
        const VoiceQuery(
          kind: VoiceQueryKind.adjacentShift,
          direction: ShiftDirection.next,
        ),
        source: source,
      );
      expect(a.status, VoiceStatus.unsupportedSequence);
    }
  });
  test(
    'all matching groups are returned and training counts as duty',
    () async {
      final a = await ask(
        VoiceQuery(
          kind: VoiceQueryKind.groupsForShift,
          date: DateTime(2026, 12, 4),
          dutyTypeId: 'S',
        ),
        source: ScenarioSource(ownDays: {4: 'S'}),
      );
      expect(a.duties.map((d) => d.groupId), ['a', 'b']);
      final b = await ask(
        const VoiceQuery(
          kind: VoiceQueryKind.countDuties,
          period: VoicePeriod.remainingMonth,
        ),
        source: ScenarioSource(ownDays: {5: 'A'}),
      );
      expect(b.count, 2);
    },
  );
  test('free periods cross DST and leap days by calendar date', () async {
    final dst = await ask(
      const VoiceQuery(kind: VoiceQueryKind.freePeriod),
      today: DateTime(2027, 3, 27),
    );
    expect(dst.count, 8);
    expect(dst.duties.single.date, DateTime(2027, 4, 4));
    final leap = await ask(
      const VoiceQuery(kind: VoiceQueryKind.freePeriod),
      today: DateTime(2028, 2, 28),
    );
    expect(leap.count, 5);
    expect(leap.duties.single.date, DateTime(2028, 3, 4));
  });
  test('Sunday weekend includes Saturday and Sunday', () async {
    final a = await ask(
      const VoiceQuery(
        kind: VoiceQueryKind.dutiesInPeriod,
        period: VoicePeriod.weekend,
      ),
      today: DateTime(2026, 12, 6),
    );
    expect(a.periodStart, DateTime(2026, 12, 5));
    expect(a.periodEnd, DateTime(2026, 12, 6));
    expect(a.duties.length, 2);
  });
  test('night filter excludes a matching duty today', () async {
    final a = await ask(
      const VoiceQuery(kind: VoiceQueryKind.nextDuty, dutyTypeId: 'N'),
      source: ScenarioSource(ownDays: {4: 'N'}),
    );
    expect(a.todayDuties.single.dutyTypeId, 'N');
    expect(a.duties.single.date, DateTime(2026, 12, 6));
  });
  test(
    'legacy metadata is unnecessary for explicit date and type lookups',
    () async {
      final source = LegacySource();
      final day = await ask(
        VoiceQuery(
          kind: VoiceQueryKind.dutiesOnDate,
          date: DateTime(2026, 12, 4),
        ),
        source: source,
      );
      expect(day.status, VoiceStatus.success);
      final groups = await ask(
        VoiceQuery(
          kind: VoiceQueryKind.groupsForShift,
          date: DateTime(2026, 12, 4),
          dutyTypeId: 'S',
        ),
        source: source,
      );
      expect(groups.duties.single.groupId, 'b');
      final free = await ask(
        const VoiceQuery(kind: VoiceQueryKind.nextFree),
        source: source,
      );
      expect(free.status, VoiceStatus.incompleteData);
    },
  );
}

class UtcSource extends Source {
  @override
  Future<Result<List<Schedule>>> readCompleteRange(
    VoiceQueryContext c,
    DateTime start,
    DateTime end,
  ) async {
    final result = await super.readCompleteRange(c, start, end);
    return Result.success(
      result.value
          .map(
            (s) => s.copyWith(
              date: DateTime.utc(s.date.year, s.date.month, s.date.day),
            ),
          )
          .toList(),
    );
  }
}

class ScenarioSource extends Source {
  ScenarioSource({
    this.ownDays = const {},
    this.otherDays = const {},
    this.cycle = const ['F', 'S', 'N'],
  });
  final Map<int, String> ownDays, otherDays;
  final List<String> cycle;
  @override
  Future<Result<VoiceQueryContext>> resolve(
    VoiceSubject subject, {
    String? groupId,
  }) async {
    final c = (await super.resolve(subject, groupId: groupId)).value;
    return Result.success(
      VoiceQueryContext(
        config: c.config.copyWith(
          voiceMetadata: VoiceScheduleMetadata(
            dayKinds: c.config.voiceMetadata!.dayKinds,
            shiftCycle: cycle,
          ),
        ),
        selectedGroupId: c.selectedGroupId,
        localeTag: c.localeTag,
      ),
    );
  }

  @override
  Future<Result<List<Schedule>>> readCompleteRange(
    VoiceQueryContext c,
    DateTime start,
    DateTime end,
  ) async {
    final result = await super.readCompleteRange(c, start, end);
    return Result.success(
      result.value.map((s) {
        final id =
            (s.dutyGroupId == 'a' ? ownDays : otherDays)[s.date.day] ??
            s.dutyTypeId;
        return s.copyWith(
          dutyTypeId: id,
          service: c.config.dutyTypes[id]!.label,
          isAllDay: c.config.dutyTypes[id]!.isAllDay,
        );
      }).toList(),
    );
  }
}

class LegacySource extends Source {
  @override
  Future<Result<VoiceQueryContext>> resolve(
    VoiceSubject subject, {
    String? groupId,
  }) async {
    final c = (await super.resolve(subject, groupId: groupId)).value;
    return Result.success(
      VoiceQueryContext(
        config: c.config.copyWith(voiceMetadata: null),
        selectedGroupId: c.selectedGroupId,
        localeTag: c.localeTag,
      ),
    );
  }
}
