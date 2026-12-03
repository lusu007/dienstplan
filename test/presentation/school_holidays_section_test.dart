import '../support/app_test_builder.dart';

import 'package:dienstplan/presentation/widgets/common/app_glass_sheet.dart';

import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/sections/school_holidays_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_ui_state.dart';
import 'package:dienstplan/presentation/state/partner/partner_notifier.dart';
import 'package:dienstplan/presentation/state/partner/partner_ui_state.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_notifier.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_ui_state.dart';

class _Broken extends ScheduleCoordinatorNotifier {
  @override
  Future<ScheduleUiState> build() async =>
      throw StateError('Audit loading failure');
}

class _Settings extends SettingsNotifier {
  @override
  Future<SettingsUiState> build() async => SettingsUiState.initial();
}

class _Partner extends PartnerNotifier {
  @override
  Future<PartnerUiState> build() async => PartnerUiState.initial();
}

class _Holidays extends SchoolHolidaysNotifier {
  @override
  Future<SchoolHolidaysUiState> build() async =>
      SchoolHolidaysUiState.initial().copyWith(isEnabled: true);

  @override
  Future<void> setSelectedState(String? code) async {
    state = AsyncData(state.requireValue.copyWith(selectedStateCode: code));
  }
}

Widget app(Widget child, bool dark) => ProviderScope(
  overrides: [
    scheduleCoordinatorProvider.overrideWith(_Broken.new),
    settingsProvider.overrideWith(_Settings.new),
    partnerProvider.overrideWith(_Partner.new),
    schoolHolidaysProvider.overrideWith(_Holidays.new),
  ],
  child: MaterialApp(
    builder: appTestBuilder(),
    theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
void main() {
  for (final replaceSection in [false, true]) {
    testWidgets('state selection handles replaced section=$replaceSection', (
      tester,
    ) async {
      final sectionVersion = ValueNotifier(0);
      addTearDown(sectionVersion.dispose);
      final container = ProviderContainer.test(
        overrides: [
          settingsProvider.overrideWith(_Settings.new),
          partnerProvider.overrideWith(_Partner.new),
          schoolHolidaysProvider.overrideWith(_Holidays.new),
        ],
      );
      container.listen(schoolHolidaysProvider, (_, _) {});
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: appTestBuilder(
              builder: (_, child) => AppGlassSheetHost(child: child!),
            ),
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder<int>(
                valueListenable: sectionVersion,
                builder: (context, version, child) => SingleChildScrollView(
                  child: SchoolHolidaysSection(key: ValueKey(version)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final originalContext = tester.element(
        find.byType(SchoolHolidaysSection),
      );
      expect(
        await tester.runAsync(() => AppGlassSheetHost.prepare(originalContext)),
        isTrue,
      );
      await tester.tap(find.text('Bundesland'));
      await tester.pumpAndSettle();
      expect(find.text('Bremen'), findsOneWidget);
      expect(find.byType(RawImage), findsWidgets);
      if (replaceSection) {
        sectionVersion.value++;
        await tester.pump();
        expect(originalContext.mounted, isFalse);
        expect(
          find.byType(SchoolHolidaysSection, skipOffstage: false),
          findsOneWidget,
        );
      }
      await tester.ensureVisible(find.text('Bremen'));
      await tester.tap(find.text('Bremen'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        container.read(schoolHolidaysProvider).requireValue.selectedStateCode,
        'HB',
      );
      expect(find.text('Bremen'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final leavePage in [false, true]) {
    testWidgets(
      'selection preserves previous state when leaving page=$leavePage',
      (tester) async {
        final container = ProviderContainer.test(
          overrides: [
            settingsProvider.overrideWith(_Settings.new),
            partnerProvider.overrideWith(_Partner.new),
            schoolHolidaysProvider.overrideWith(_Holidays.new),
          ],
        );
        await container.read(schoolHolidaysProvider.future);
        await container
            .read(schoolHolidaysProvider.notifier)
            .setSelectedState('HH');
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              navigatorKey: navigator,
              builder: appTestBuilder(
                builder: (_, child) => AppGlassSheetHost(child: child!),
              ),
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: Text('Previous page')),
            ),
          ),
        );
        final page = MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: SingleChildScrollView(child: SchoolHolidaysSection()),
          ),
        );
        navigator.currentState!.push(page);
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(SchoolHolidaysSection));
        expect(
          await tester.runAsync(() => AppGlassSheetHost.prepare(context)),
          isTrue,
        );
        await tester.tap(find.text('Bundesland'));
        await tester.pumpAndSettle();
        if (leavePage) {
          navigator.currentState!.removeRoute(page);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Bremen'));
          await tester.tap(find.text('Bremen'));
        } else {
          navigator.currentState!.pop();
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          container.read(schoolHolidaysProvider).requireValue.selectedStateCode,
          'HH',
        );
        expect(
          find.text(leavePage ? 'Previous page' : 'Hamburg'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final dark in [false, true]) {
    testWidgets(
      'missing state explains disabled holiday actions in dark=$dark',
      (tester) async {
        await tester.pumpWidget(
          app(
            const SingleChildScrollView(child: SchoolHolidaysSection()),
            dark,
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(SchoolHolidaysSection)),
        );
        expect(find.text(l10n.selectFederalStateFirst), findsNWidgets(2));
      },
    );
  }
}
