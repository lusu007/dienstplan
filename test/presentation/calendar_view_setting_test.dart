import 'package:dienstplan/core/constants/prefs_keys.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_split_layout_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_ui_state.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/sections/appearance_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_test_builder.dart';

class _Settings extends SettingsNotifier {
  @override
  Future<SettingsUiState> build() async => SettingsUiState.initial();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'calendar view setting selects and restores both modes ($brightness)',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final container = ProviderContainer(
          overrides: [settingsProvider.overrideWith(_Settings.new)],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              builder: appTestBuilder(),
              theme: ThemeData(brightness: brightness),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: SingleChildScrollView(child: AppearanceSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Monatskalender'), findsOneWidget);
        for (final split in [true, false]) {
          await tester.tap(find.text('Kalenderansicht'));
          await tester.pumpAndSettle();
          await tester.tap(
            find
                .text(split ? 'Kalender mit Tagesliste' : 'Monatskalender')
                .last,
          );
          await tester.pumpAndSettle();
          expect(container.read(calendarSplitLayoutProvider), split);
          expect(
            find.text(split ? 'Kalender mit Tagesliste' : 'Monatskalender'),
            findsOneWidget,
          );
          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool(kPrefsKeyCalendarSplitLayout), split);
          final restored = ProviderContainer();
          await restored
              .read(calendarSplitLayoutProvider.notifier)
              .hydrateFromPrefs();
          expect(restored.read(calendarSplitLayoutProvider), split);
          restored.dispose();
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
