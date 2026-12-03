import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/domain/entities/settings.dart';
import 'package:dienstplan/presentation/widgets/common/cards/selection_card.dart';
import 'package:dienstplan/presentation/widgets/screens/setup/steps/theme_step_component.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_test_builder.dart';

void main() {
  for (final initialTheme in ThemePreference.values) {
    testWidgets('setup retains $initialTheme when selected again', (
      tester,
    ) async {
      final controller = ScrollController();
      var selectedTheme = initialTheme;
      late AppLocalizations l10n;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: appTestBuilder(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  l10n = AppLocalizations.of(context);
                  return ThemeStepComponent(
                    selectedTheme: selectedTheme,
                    scrollController: controller,
                    onThemeChanged: (theme) =>
                        setState(() => selectedTheme = theme),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      String label(ThemePreference theme) => switch (theme) {
        ThemePreference.light => l10n.themeModeLight,
        ThemePreference.dark => l10n.themeModeDark,
        ThemePreference.system => l10n.themeModeSystem,
      };

      // Reselect the initial choice, then exercise explicit changes and repeats.
      for (final choice in [initialTheme, ...ThemePreference.values]) {
        final option = find.text(label(choice));
        await tester.ensureVisible(option);
        for (var tap = 0; tap < 2; tap++) {
          await tester.tap(option);
          await tester.pumpAndSettle();
          expect(selectedTheme, choice);
          final selectedCards = tester
              .widgetList<SelectionCard>(find.byType(SelectionCard))
              .where((card) => card.isSelected);
          expect(selectedCards, hasLength(1));
          expect(selectedCards.single.title, label(choice));
        }
      }

      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    });
  }
}
