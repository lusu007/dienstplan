import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../../domain/voice/voice_answer.dart';
import '../../domain/voice/voice_query.dart';

class VoiceAnswerFormatter {
  String format(VoiceAnswer a, AppLocalizations l) {
    String date(DateTime d) => DateFormat('EEEE, d. MMMM yyyy', 'de').format(d);
    final partner = a.subject == VoiceSubject.partner;
    final group = a.subject == VoiceSubject.group;
    final prefix = group
        ? '${l.voicePlanPrefix} ${l.voiceGroupContext(a.subjectName ?? a.duties.firstOrNull?.groupName ?? a.todayDuties.firstOrNull?.groupName ?? '')}'
        : l.voicePlanPrefix;
    final parts = <String>[];
    final freeQuery = [
      VoiceQueryKind.nextFree,
      VoiceQueryKind.freePeriod,
      VoiceQueryKind.commonFree,
    ].contains(a.kind);
    for (final d in a.todayDuties) {
      parts.add(
        freeQuery
            ? (a.kind == VoiceQueryKind.commonFree
                  ? l.voiceTodayCommonFree
                  : group
                  ? l.voiceTodayGroupFree
                  : partner
                  ? l.voiceTodayPartnerFree
                  : l.voiceTodayFree)
            : group
            ? l.voiceTodayGroup(d.dutyLabel)
            : partner
            ? l.voiceTodayPartner(d.dutyLabel)
            : l.voiceTodayOwn(d.dutyLabel),
      );
    }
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
      case VoiceStatus.notFound:
        parts.add(l.voiceNoMatch(date(a.searchedThrough!)));
        return '$prefix ${parts.join(' ')}';
      case VoiceStatus.success:
        break;
    }
    if (a.referenceDuty case final ref?) {
      parts.add(l.voiceReference(date(ref.date), ref.dutyLabel));
    }
    if (freeQuery) {
      if (a.continuesBeyondHorizon) {
        parts.add(
          a.kind == VoiceQueryKind.commonFree
              ? l.voiceCommonOpenRange(
                  date(a.periodStart!),
                  a.count!,
                  date(a.periodEnd!),
                )
              : partner
              ? l.voicePartnerOpenFreeRange(
                  date(a.periodStart!),
                  a.count!,
                  date(a.periodEnd!),
                )
              : l.voiceOpenFreeRange(
                  date(a.periodStart!),
                  a.count!,
                  date(a.periodEnd!),
                ),
        );
        parts.add(l.voiceOpenRange);
      } else {
        parts.add(
          a.kind == VoiceQueryKind.commonFree
              ? l.voiceCommonRange(
                  date(a.periodStart!),
                  date(a.periodEnd!),
                  a.count!,
                )
              : partner
              ? l.voicePartnerFreeRange(
                  date(a.periodStart!),
                  date(a.periodEnd!),
                  a.count!,
                )
              : l.voiceFreeRange(
                  date(a.periodStart!),
                  date(a.periodEnd!),
                  a.count!,
                ),
        );
      }
      if (a.duties.isNotEmpty) {
        final d = a.duties.first;
        parts.add(
          group
              ? l.voiceNextGroup(date(d.date), d.dutyLabel)
              : partner
              ? l.voiceNextPartner(date(d.date), d.dutyLabel)
              : l.voiceNextOwn(date(d.date), d.dutyLabel),
        );
      }
    } else if (a.kind == VoiceQueryKind.countDuties) {
      parts.add(
        partner
            ? l.voicePartnerCount(date(a.periodEnd!), a.count!)
            : l.voiceCount(date(a.periodEnd!), a.count!),
      );
    } else if (a.kind == VoiceQueryKind.nextDuty) {
      final d = a.duties.single;
      parts.add(
        group
            ? l.voiceNextGroup(date(d.date), d.dutyLabel)
            : partner
            ? l.voiceNextPartner(date(d.date), d.dutyLabel)
            : l.voiceNextOwn(date(d.date), d.dutyLabel),
      );
    } else {
      if (a.duties.isEmpty) parts.add(l.voiceNoGroup);
      for (final d in a.duties) {
        parts.add(
          [
                    VoiceQueryKind.groupsForShift,
                    VoiceQueryKind.adjacentShift,
                  ].contains(a.kind) ||
                  a.allGroups ||
                  a.duties.length > 7
              ? l.voiceGroupLine(date(d.date), d.dutyLabel, d.groupName)
              : l.voiceDutyLine(date(d.date), d.dutyLabel),
        );
      }
    }
    return '$prefix ${parts.join(' ')}';
  }
}
