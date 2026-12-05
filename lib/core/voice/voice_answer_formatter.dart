import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../../domain/voice/voice_answer.dart';
import '../../domain/voice/voice_query.dart';

class VoiceAnswerFormatter {
  String format(VoiceAnswer a, AppLocalizations l) {
    switch (a.status) {
      case VoiceStatus.needsSetup:
        return l.voiceNeedsSetup;
      case VoiceStatus.needsPartner:
        return l.voiceNeedsPartner;
      case VoiceStatus.needsClarification:
        return l.voiceClarify;
      case VoiceStatus.incompleteData:
        return l.voiceIncomplete;
      case VoiceStatus.unsupportedSequence:
        return l.voiceUnsupported;
      case VoiceStatus.failed:
        return l.voiceFailed;
      case VoiceStatus.success:
      case VoiceStatus.notFound:
        break;
    }

    int? distance(DateTime d) {
      final today = a.asOfDate;
      if (today == null) return null;
      // Calendar days stay correct across daylight-saving changes.
      return DateTime.utc(
        d.year,
        d.month,
        d.day,
      ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    }

    String? relative(DateTime d) => switch (distance(d)) {
      -1 => l.voiceDateYesterday,
      0 => l.voiceDateToday,
      1 => l.voiceDateTomorrow,
      2 => l.voiceDateDayAfterTomorrow,
      _ => null,
    };
    String date(DateTime d) {
      final near = relative(d);
      if (near != null) return near;
      final delta = distance(d);
      if (d.year == a.asOfDate?.year &&
          delta != null &&
          delta >= 3 &&
          delta <= 6) {
        return DateFormat('EEEE', 'de').format(d);
      }
      final year = d.year == a.asOfDate?.year ? '' : ' yyyy';
      return DateFormat('EEEE, d. MMMM$year', 'de').format(d);
    }

    String when(DateTime d) => relative(d) ?? l.voiceOnDate(date(d));
    String until(DateTime d) => relative(d) ?? l.voiceUntilDate(date(d));
    String groupName(String name) =>
        RegExp(r'gruppe|zug|züge', caseSensitive: false).hasMatch(name)
        ? name
        : l.voiceGroupContext(name);
    String dutyLabel(VoiceDuty d) => d.dutyLabel.toLowerCase() == 'frei'
        ? d.dutyLabel.toLowerCase()
        : d.dutyLabel;
    String join(List<String> values) => values.length == 1
        ? values.single
        : l.voiceJoinNames(
            values.take(values.length - 1).join(', '),
            values.last,
          );

    final partner = a.subject == VoiceSubject.partner;
    final group = a.subject == VoiceSubject.group;
    final selectedGroup = groupName(
      a.subjectName ??
          a.duties.firstOrNull?.groupName ??
          a.todayDuties.firstOrNull?.groupName ??
          '',
    );
    bool isPast(DateTime d) => (distance(d) ?? 0) < 0;
    String dutyLine(String day, String label, {bool past = false}) {
      if (group) {
        return past
            ? l.voiceGroupPastDutyLine(selectedGroup, day, label)
            : l.voiceGroupDutyLine(selectedGroup, day, label);
      }
      if (partner) {
        return past
            ? l.voicePartnerPastDutyLine(day, label)
            : l.voicePartnerDutyLine(day, label);
      }
      return past
          ? l.voicePastDutyLine(day, label)
          : l.voiceDutyLine(day, label);
    }

    String nextDuty(VoiceDuty d) => group
        ? l.voiceNextGroup(selectedGroup, when(d.date), dutyLabel(d))
        : partner
        ? l.voiceNextPartner(when(d.date), dutyLabel(d))
        : l.voiceNextOwn(when(d.date), dutyLabel(d));

    final parts = <String>[];
    final freeQuery = [
      VoiceQueryKind.nextFree,
      VoiceQueryKind.freePeriod,
      VoiceQueryKind.commonFree,
    ].contains(a.kind);
    final emptyRemainingMonth =
        a.period == VoicePeriod.remainingMonth &&
        a.asOfDate != null &&
        a.asOfDate!.day ==
            DateTime(a.asOfDate!.year, a.asOfDate!.month + 1, 0).day;
    if (a.status == VoiceStatus.notFound) {
      parts.add(
        a.kind == VoiceQueryKind.commonFree
            ? l.voiceNoCommonFreeDays(until(a.searchedThrough!))
            : group
            ? l.voiceGroupNoMatch(until(a.searchedThrough!), selectedGroup)
            : partner
            ? l.voicePartnerNoMatch(until(a.searchedThrough!))
            : l.voiceNoMatch(until(a.searchedThrough!)),
      );
    } else if (emptyRemainingMonth &&
        [
          VoiceQueryKind.countDuties,
          VoiceQueryKind.dutiesInPeriod,
        ].contains(a.kind)) {
      parts.add(
        group
            ? l.voiceGroupNoRemainingMonth(selectedGroup)
            : partner
            ? l.voicePartnerNoRemainingMonth
            : l.voiceNoRemainingMonth,
      );
    } else if (freeQuery) {
      final start = a.periodStart!, end = a.periodEnd!, count = a.count!;
      final common = a.kind == VoiceQueryKind.commonFree;
      if (a.continuesBeyondHorizon) {
        parts.add(
          common
              ? l.voiceCommonOpenRange(date(start), count, until(end))
              : group
              ? l.voiceGroupOpenFreeRange(
                  selectedGroup,
                  date(start),
                  count,
                  until(end),
                )
              : partner
              ? l.voicePartnerOpenFreeRange(date(start), count, until(end))
              : l.voiceOpenFreeRange(date(start), count, until(end)),
        );
        parts.add(l.voiceOpenRange);
      } else if (voiceDate(start) == voiceDate(end)) {
        parts.add(
          common
              ? l.voiceCommonFreeDay(when(start))
              : group
              ? l.voiceGroupFreeDay(selectedGroup, when(start))
              : partner
              ? l.voicePartnerFreeDay(when(start))
              : l.voiceFreeDay(when(start)),
        );
      } else {
        parts.add(
          common
              ? l.voiceCommonRange(date(start), date(end), count)
              : group
              ? l.voiceGroupFreeRange(
                  selectedGroup,
                  date(start),
                  date(end),
                  count,
                )
              : partner
              ? l.voicePartnerFreeRange(date(start), date(end), count)
              : l.voiceFreeRange(date(start), date(end), count),
        );
      }
      if (a.duties.isNotEmpty) parts.add(nextDuty(a.duties.first));
    } else if (a.kind == VoiceQueryKind.countDuties) {
      if (a.period == VoicePeriod.remainingMonth) {
        parts.add(
          group
              ? l.voiceGroupRemainingMonthCount(selectedGroup, a.count!)
              : partner
              ? l.voicePartnerRemainingMonthCount(a.count!)
              : l.voiceRemainingMonthCount(a.count!),
        );
      } else if (a.period == VoicePeriod.week) {
        parts.add(
          group
              ? l.voiceGroupWeekCount(selectedGroup, a.count!)
              : partner
              ? l.voicePartnerWeekCount(a.count!)
              : l.voiceWeekCount(a.count!),
        );
      } else if (a.period == VoicePeriod.weekend) {
        parts.add(
          group
              ? l.voiceGroupWeekendCount(selectedGroup, a.count!)
              : partner
              ? l.voicePartnerWeekendCount(a.count!)
              : l.voiceWeekendCount(a.count!),
        );
      } else {
        parts.add(
          group
              ? l.voiceGroupCount(until(a.periodEnd!), selectedGroup, a.count!)
              : partner
              ? l.voicePartnerCount(until(a.periodEnd!), a.count!)
              : l.voiceCount(until(a.periodEnd!), a.count!),
        );
      }
    } else if (a.kind == VoiceQueryKind.nextDuty) {
      parts.add(nextDuty(a.duties.single));
    } else if ([
          VoiceQueryKind.groupsForShift,
          VoiceQueryKind.adjacentShift,
        ].contains(a.kind) ||
        a.allGroups) {
      if (a.referenceDuty case final ref?) {
        parts.add(
          dutyLine(when(ref.date), dutyLabel(ref), past: isPast(ref.date)),
        );
      }
      if (a.duties.isEmpty) parts.add(l.voiceNoGroup);
      final shifts = <(String, String, String), List<VoiceDuty>>{};
      for (final d in a.duties) {
        shifts
            .putIfAbsent((
              voiceDate(d.date),
              d.dutyTypeId,
              d.dutyLabel,
            ), () => [])
            .add(d);
      }
      for (final rows in shifts.values) {
        final d = rows.first;
        final names = rows.map((r) => groupName(r.groupName)).toSet().toList();
        final namesText = join(names);
        parts.add(
          a.kind == VoiceQueryKind.adjacentShift && a.direction != null
              ? a.direction == ShiftDirection.next
                    ? (isPast(d.date)
                          ? l.voiceAfterPastGroupLine
                          : l.voiceAfterGroupLine)(
                        names.length,
                        namesText,
                        when(d.date),
                        dutyLabel(d),
                      )
                    : (isPast(d.date)
                          ? l.voiceBeforePastGroupLine
                          : l.voiceBeforeGroupLine)(
                        names.length,
                        namesText,
                        when(d.date),
                        dutyLabel(d),
                      )
              : (isPast(d.date) ? l.voicePastGroupLine : l.voiceGroupLine)(
                  namesText,
                  names.length,
                  when(d.date),
                  dutyLabel(d),
                ),
        );
      }
    } else if (a.kind == VoiceQueryKind.dutiesInPeriod) {
      final kinds = <(String, String, bool), List<VoiceDuty>>{};
      for (final d in a.duties) {
        kinds
            .putIfAbsent((d.dutyTypeId, d.dutyLabel, isPast(d.date)), () => [])
            .add(d);
      }
      for (final rows in kinds.values) {
        parts.add(
          dutyLine(
            join(rows.map((d) => when(d.date)).toList()),
            dutyLabel(rows.first),
            past: isPast(rows.first.date),
          ),
        );
      }
    } else {
      for (final d in a.duties) {
        parts.add(dutyLine(when(d.date), dutyLabel(d), past: isPast(d.date)));
      }
    }

    // Keep today's separate information, without repeating a free period that includes it.
    if (!(a.kind == VoiceQueryKind.freePeriod &&
        a.status == VoiceStatus.success)) {
      for (final d in a.todayDuties) {
        parts.add(
          freeQuery
              ? a.kind == VoiceQueryKind.commonFree
                    ? l.voiceTodayCommonFree
                    : group
                    ? l.voiceTodayGroupFree(selectedGroup)
                    : partner
                    ? l.voiceTodayPartnerFree
                    : l.voiceTodayFree
              : group
              ? l.voiceTodayGroup(selectedGroup, dutyLabel(d))
              : partner
              ? l.voiceTodayPartner(dutyLabel(d))
              : l.voiceTodayOwn(dutyLabel(d)),
        );
      }
    }
    return parts.join(' ');
  }
}
