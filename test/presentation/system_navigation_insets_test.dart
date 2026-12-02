import '../support/app_test_builder.dart';

import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_split_layout_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/calendar_view/day_schedules_list_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_ui_state.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_notifier.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_ui_state.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/calendar_view/calendar_view.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/glass_action_bar.dart';
import 'package:dienstplan/presentation/widgets/screens/calendar/components/table_calendar.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/presentation/state/partner/partner_notifier.dart';
import 'package:dienstplan/presentation/state/partner/partner_ui_state.dart';
import 'package:dienstplan/presentation/widgets/common/glass_bottom_sheet.dart';
import 'package:dienstplan/presentation/widgets/common/glass_dialog_surface.dart';
import 'package:dienstplan/presentation/widgets/common/glass_screen_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scenario in [
    (
      name: 'portrait cutout',
      size: const Size(400, 850),
      insets: const EdgeInsets.only(top: 44, bottom: 24),
    ),
    (
      name: 'landscape left cutout',
      size: const Size(850, 400),
      insets: const EdgeInsets.fromLTRB(44, 24, 0, 24),
    ),
    (
      name: 'landscape right cutout',
      size: const Size(850, 400),
      insets: const EdgeInsets.fromLTRB(0, 24, 44, 24),
    ),
  ]) {
    for (final brightness in Brightness.values) {
      for (final keyboardInset in [0.0, 180.0]) {
        testWidgets(
          '${scenario.name} keeps header and input visible ($brightness, keyboard: $keyboardInset)',
          (tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = scenario.size;
            addTearDown(tester.view.reset);
            const inputKey = Key('edge-input');
            await tester.pumpWidget(
              ProviderScope(
                overrides: [partnerProvider.overrideWith(_Partner.new)],
                child: _host(
                  bottomInset: scenario.insets.bottom,
                  systemInsets: scenario.insets,
                  keyboardInset: keyboardInset,
                  brightness: brightness,
                  child: const GlassScreenScaffold(
                    title: 'Edge test',
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: TextField(key: inputKey),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final input = tester.getRect(find.byKey(inputKey));
            final title = tester.getRect(find.text('Edge test'));
            expect(title.top, greaterThanOrEqualTo(scenario.insets.top));
            expect(input.left, closeTo(scenario.insets.left, 0.01));
            expect(
              input.right,
              closeTo(scenario.size.width - scenario.insets.right, 0.01),
            );
            expect(
              input.bottom,
              closeTo(
                scenario.size.height -
                    (keyboardInset > 0
                        ? keyboardInset
                        : scenario.insets.bottom),
                0.01,
              ),
            );
            expect(input.top, greaterThanOrEqualTo(title.bottom));
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  for (final bottomInset in <double>[0, 24, 48]) {
    testWidgets('screen content clears a $bottomInset navigation inset', (
      tester,
    ) async {
      const contentKey = Key('content');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [partnerProvider.overrideWith(_Partner.new)],
          child: _host(
            bottomInset: bottomInset,
            child: const GlassScreenScaffold(
              title: 'Settings',
              child: SizedBox.expand(key: contentKey),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(contentKey)).bottom, 600 - bottomInset);
      expect(tester.takeException(), isNull);
    });

    for (final size in [const Size(400, 850), const Size(850, 400)]) {
      testWidgets(
        'calendar clears its action bar with a $bottomInset navigation inset at $size',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                partnerProvider.overrideWith(_Partner.new),
                scheduleCoordinatorProvider.overrideWith(_Schedule.new),
                settingsProvider.overrideWith(_Settings.new),
                schoolHolidaysProvider.overrideWith(_Holidays.new),
              ],
              child: _host(
                bottomInset: bottomInset,
                child: const Scaffold(
                  resizeToAvoidBottomInset: false,
                  body: CalendarView(),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final calendarBottom = tester
              .getRect(find.byType(CalendarTable))
              .bottom;
          final fieldTop = tester
              .getRect(
                find.descendant(
                  of: find.byType(GlassActionBar),
                  matching: find.byType(TextField),
                ),
              )
              .top;
          expect(calendarBottom, lessThanOrEqualTo(fieldTop));
          expect(tester.takeException(), isNull);
          SharedPreferences.setMockInitialValues({});
          final container = ProviderScope.containerOf(
            tester.element(find.byType(CalendarView)),
          );
          await container
              .read(calendarSplitLayoutProvider.notifier)
              .setSplitLayout(true);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(find.byType(DaySchedulesListPanel)).bottom,
            lessThanOrEqualTo(fieldTop),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
    for (final shrinkToContent in [false, true]) {
      testWidgets(
        'modal sheet clears a $bottomInset navigation inset (shrink: $shrinkToContent)',
        (tester) async {
          await tester.pumpWidget(
            _host(
              bottomInset: bottomInset,
              child: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => GlassBottomSheet(
                      shrinkToContent: shrinkToContent,
                      children: const [
                        SizedBox(height: 100, child: Text('Content')),
                      ],
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(
            tester.getRect(find.byType(GlassDialogSurface)).bottom,
            lessThanOrEqualTo(600 - bottomInset),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

Widget _host({
  required double bottomInset,
  required Widget child,
  EdgeInsets? systemInsets,
  double keyboardInset = 0,
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  theme: ThemeData(brightness: brightness),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: appTestBuilder(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: (systemInsets ?? EdgeInsets.only(bottom: bottomInset))
            .copyWith(bottom: keyboardInset > 0 ? 0 : bottomInset),
        viewPadding: systemInsets ?? EdgeInsets.only(bottom: bottomInset),
        viewInsets: EdgeInsets.only(bottom: keyboardInset),
      ),
      child: child!,
    ),
  ),
  home: child,
);

class _Partner extends PartnerNotifier {
  @override
  Future<PartnerUiState> build() async => PartnerUiState.initial();
}

class _Schedule extends ScheduleCoordinatorNotifier {
  @override
  Future<ScheduleUiState> build() async => ScheduleUiState.initial();
}

class _Settings extends SettingsNotifier {
  @override
  Future<SettingsUiState> build() async => SettingsUiState.initial();
}

class _Holidays extends SchoolHolidaysNotifier {
  @override
  Future<SchoolHolidaysUiState> build() async =>
      SchoolHolidaysUiState.initial();
}
