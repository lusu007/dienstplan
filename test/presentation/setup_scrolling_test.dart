import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/domain/entities/duty_schedule_config.dart';
import 'package:dienstplan/domain/entities/meta.dart';
import 'package:dienstplan/domain/entities/duty_group.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_coordinator_notifier.dart';
import 'package:dienstplan/presentation/state/schedule/schedule_ui_state.dart';
import 'package:dienstplan/presentation/widgets/screens/setup/components/step_header.dart';
import 'package:dienstplan/presentation/screens/setup_screen.dart';
import 'package:dienstplan/presentation/state/partner/partner_notifier.dart';
import 'package:dienstplan/presentation/state/partner/partner_ui_state.dart';
import 'package:dienstplan/presentation/state/setup/setup_notifier.dart';
import 'package:dienstplan/presentation/state/setup/setup_ui_state.dart';
import 'package:dienstplan/presentation/widgets/common/step_indicator.dart';
import 'package:dienstplan/presentation/widgets/screens/setup/action_button.dart';
import 'package:dienstplan/presentation/widgets/screens/setup/components/police_authority_filter_chips.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_test_builder.dart';

class _Setup extends SetupNotifier {
  _Setup(this.initialState);
  final SetupUiState initialState;

  @override
  Future<SetupUiState> build() async => initialState;
}

class _Coordinator extends ScheduleCoordinatorNotifier {
  @override
  Future<ScheduleUiState> build() async => ScheduleUiState.initial();
}

class _Partner extends PartnerNotifier {
  @override
  Future<PartnerUiState> build() async => PartnerUiState.initial();
}

void main() {
  for (final size in [const Size(390, 844), const Size(800, 600)]) {
    for (final step in [2, 3, 4, 5]) {
      testWidgets('only schedule list scrolls in step $step at $size', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final configs = List.generate(
          30,
          (index) => DutyScheduleConfig(
            version: '1',
            meta: Meta(
              name: 'Plan $index',
              description: 'Dienstplan',
              policeAuthority: 'Bremen',
              startDate: DateTime(2026),
              startWeekDay: 'Monday',
              days: const [],
            ),
            dutyTypes: const {},
            dutyTypeOrder: const [],
            rhythms: const {},
            dutyGroups: List.generate(
              30,
              (i) => DutyGroup(
                id: '$i',
                name: 'DG $i',
                rhythm: 'test',
                offsetWeeks: 0,
              ),
            ),
          ),
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              scheduleCoordinatorProvider.overrideWith(_Coordinator.new),
              partnerProvider.overrideWith(_Partner.new),
              setupProvider.overrideWith(
                () => _Setup(
                  SetupUiState.initial().copyWith(
                    isLoading: false,
                    currentStep: step,
                    selectedConfig: configs.first,
                    selectedPartnerConfig: configs.first,
                    configs: configs,
                    filteredConfigs: configs,
                    availablePoliceAuthorities: {'Bremen'},
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              builder: appTestBuilder(),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SetupScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final fixedElements = [
          find.byType(StepIndicator),
          find.byType(StepHeader),
          if (step == 2 || step == 4) find.byType(PoliceAuthorityFilterChips),
          find.byType(ActionButton),
        ];
        final positions = fixedElements.map(tester.getTopLeft).toList();
        expect(
          tester.getBottomRight(fixedElements.last).dy,
          lessThan(size.height),
        );
        final list = find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down &&
              widget.controller != null,
        );
        expect(
          tester.getTopLeft(fixedElements.last).dy -
              tester.getBottomRight(list).dy,
          closeTo(16, 0.1),
          reason: 'The list fills the space above the fixed action buttons',
        );
        final scrollable = list;
        final position = tester.state<ScrollableState>(scrollable).position;
        await tester.drag(list, const Offset(0, -350));
        await tester.pumpAndSettle();
        expect(position.pixels, greaterThan(0));
        for (var index = 0; index < fixedElements.length; index++) {
          expect(tester.getTopLeft(fixedElements[index]), positions[index]);
        }
        await tester.scrollUntilVisible(
          find.text(step == 2 || step == 4 ? 'Plan 29' : 'DG 29'),
          250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(
          find.text(step == 2 || step == 4 ? 'Plan 29' : 'DG 29').hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
