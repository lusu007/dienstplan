import 'package:dienstplan/core/l10n/app_localizations_de.dart';
import 'package:dienstplan/core/voice/voice_answer_formatter.dart';
import 'package:dienstplan/domain/voice/voice_answer.dart';
import 'package:dienstplan/domain/voice/voice_query.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));
  final today = DateTime(2026, 12, 5);
  VoiceDuty duty(
    DateTime date, {
    String group = 'Dienstgruppe 1',
    String label = 'Nachtdienst',
  }) => VoiceDuty(
    date: date,
    dutyTypeId: 'N',
    dutyLabel: label,
    groupId: group,
    groupName: group,
    configName: 'Testplan',
  );
  String speak(VoiceAnswer answer) =>
      VoiceAnswerFormatter().format(answer, AppLocalizationsDe());

  test('next duty sounds conversational and keeps today separate', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.nextDuty,
        asOfDate: today,
        duties: [duty(DateTime(2026, 12, 6))],
        todayDuties: [duty(today, label: 'Frühdienst')],
      ),
    );
    expect(
      text,
      'Du hast morgen laut Plan wieder Nachtdienst. Heute hast du Frühdienst.',
    );
    expect(text, isNot(contains('2026')));
    expect(text, isNot(contains(':')));
  });

  test('partner remains distinct from own plan', () {
    expect(
      speak(
        VoiceAnswer(
          status: VoiceStatus.success,
          kind: VoiceQueryKind.nextDuty,
          subject: VoiceSubject.partner,
          asOfDate: today,
          duties: [duty(DateTime(2026, 12, 7))],
        ),
      ),
      'Dein Partner hat übermorgen laut Plan wieder Nachtdienst.',
    );
  });

  test('explicit group answers use a group rather than you', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.nextDuty,
        subject: VoiceSubject.group,
        subjectName: 'Dienstgruppe 2',
        asOfDate: today,
        duties: [duty(DateTime(2026, 12, 6), group: 'Dienstgruppe 2')],
      ),
    );
    expect(text, 'Dienstgruppe 2 hat morgen laut Plan wieder Nachtdienst.');
    expect(text, isNot(contains('Du hast')));
  });

  test('one free day does not repeat a range or use plural', () {
    expect(
      speak(
        VoiceAnswer(
          status: VoiceStatus.success,
          kind: VoiceQueryKind.commonFree,
          asOfDate: today,
          periodStart: DateTime(2026, 12, 6),
          periodEnd: DateTime(2026, 12, 6),
          count: 1,
        ),
      ),
      'Ihr habt morgen laut Plan gemeinsam frei.',
    );
  });

  test('free ranges are sentences and still include both boundaries', () {
    expect(
      speak(
        VoiceAnswer(
          status: VoiceStatus.success,
          kind: VoiceQueryKind.commonFree,
          asOfDate: today,
          periodStart: DateTime(2026, 12, 6),
          periodEnd: DateTime(2026, 12, 7),
          count: 2,
        ),
      ),
      'Ihr habt von morgen bis übermorgen laut Plan gemeinsam frei. Das sind 2 Tage.',
    );
  });

  test('matching groups are joined into one sentence', () {
    expect(
      speak(
        VoiceAnswer(
          status: VoiceStatus.success,
          kind: VoiceQueryKind.groupsForShift,
          asOfDate: today,
          duties: [
            duty(today),
            duty(today, group: 'Dienstgruppe 2'),
          ],
        ),
      ),
      'Dienstgruppe 1 und Dienstgruppe 2 haben heute laut Plan Nachtdienst.',
    );
  });

  test('specific-date partner answer stays personal', () {
    expect(
      speak(
        VoiceAnswer(
          status: VoiceStatus.success,
          kind: VoiceQueryKind.dutiesOnDate,
          subject: VoiceSubject.partner,
          asOfDate: today,
          duties: [duty(today)],
        ),
      ),
      'Dein Partner hat heute laut Plan Nachtdienst.',
    );
  });

  test('single remaining duty has correct singular', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.countDuties,
        period: VoicePeriod.remainingMonth,
        asOfDate: today,
        periodEnd: DateTime(2026, 12, 31),
        count: 1,
      ),
    );
    expect(text, 'Ab morgen hast du diesen Monat laut Plan noch einen Dienst.');
  });

  test('dates in another year retain their year', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.nextDuty,
        asOfDate: today,
        duties: [duty(DateTime(2027, 1, 15))],
      ),
    );
    expect(text, contains('am Freitag, 15. Januar 2027'));
  });

  test('open free horizon preserves a minimum and verified end', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.freePeriod,
        asOfDate: today,
        periodStart: today,
        periodEnd: DateTime(2026, 12, 7),
        count: 3,
        continuesBeyondHorizon: true,
      ),
    );
    expect(text, contains('mindestens 3'));
    expect(text, contains('übermorgen'));
    expect(text, contains('kann ich dir noch nicht sagen'));
    expect(text, isNot(contains('insgesamt')));
  });
  test('relative days use calendar boundaries rather than elapsed hours', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.nextDuty,
        asOfDate: DateTime(2026, 3, 28, 23, 30),
        duties: [duty(DateTime(2026, 3, 29))],
      ),
    );
    expect(text, contains('morgen'));
    expect(text, isNot(contains('heute')));
  });

  test('no match for a named group still identifies that group', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.notFound,
        kind: VoiceQueryKind.nextDuty,
        subject: VoiceSubject.group,
        subjectName: 'B',
        asOfDate: today,
        searchedThrough: DateTime(2027, 12, 6),
      ),
    );
    expect(text, contains('Gruppe B'));
    expect(text, contains('2027'));
  });

  test('preceding shift does not become a following shift', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.adjacentShift,
        direction: ShiftDirection.previous,
        asOfDate: today,
        referenceDuty: duty(today),
        duties: [duty(today, group: 'Dienstgruppe 2', label: 'Spätdienst')],
      ),
    );
    expect(text, contains('Direkt davor'));
    expect(text, isNot(contains('danach')));
    expect(text, contains('Dienstgruppe 2'));
  });

  test('week summaries join days instead of repeating field-like rows', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.dutiesInPeriod,
        asOfDate: today,
        duties: [
          duty(today),
          duty(DateTime(2026, 12, 6)),
          duty(DateTime(2026, 12, 7), label: 'Frei'),
        ],
      ),
    );
    expect(
      text,
      'Du hast heute und morgen laut Plan Nachtdienst. Du hast übermorgen laut Plan frei.',
    );
  });
  test(
    'missing common free days describe the overlap, not a missing own plan',
    () {
      final text = speak(
        VoiceAnswer(
          status: VoiceStatus.notFound,
          kind: VoiceQueryKind.commonFree,
          asOfDate: today,
          searchedThrough: DateTime(2027, 12, 6),
        ),
      );
      expect(text, contains('keinen gemeinsamen freien Tag'));
      expect(text, isNot(contains('keinen Eintrag')));
    },
  );

  test('empty remaining month still has a spoken answer', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.dutiesInPeriod,
        period: VoicePeriod.remainingMonth,
        asOfDate: DateTime(2026, 12, 31),
        periodStart: DateTime(2027, 1, 1),
        periodEnd: DateTime(2026, 12, 31),
        count: 0,
      ),
    );
    expect(
      text,
      'Nach heute hast du diesen Monat laut Plan keinen Dienst mehr.',
    );
  });

  test('week count clearly includes the whole week', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.countDuties,
        period: VoicePeriod.week,
        asOfDate: today,
        periodStart: DateTime(2026, 11, 30),
        periodEnd: DateTime(2026, 12, 6),
        count: 5,
      ),
    );
    expect(text, 'Diese Woche hast du laut Plan insgesamt 5 Dienste.');
  });

  test('past and future days are not joined under a present-tense verb', () {
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.dutiesInPeriod,
        asOfDate: today,
        duties: [duty(DateTime(2026, 12, 4)), duty(DateTime(2026, 12, 6))],
      ),
    );
    expect(
      text,
      'Du hattest gestern laut Plan Nachtdienst. Du hast morgen laut Plan Nachtdienst.',
    );
  });

  test('past groups use plural past tense', () {
    final yesterday = DateTime(2026, 12, 4);
    final text = speak(
      VoiceAnswer(
        status: VoiceStatus.success,
        kind: VoiceQueryKind.groupsForShift,
        asOfDate: today,
        duties: [
          duty(yesterday),
          duty(yesterday, group: 'Dienstgruppe 2'),
        ],
      ),
    );
    expect(
      text,
      'Dienstgruppe 1 und Dienstgruppe 2 hatten gestern laut Plan Nachtdienst.',
    );
  });
}
