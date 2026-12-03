import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/settings_section.dart';
import 'package:dienstplan/presentation/widgets/common/cards/navigation_card.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/components/bottomsheets/theme_mode_bottomsheet.dart';
import 'package:dienstplan/presentation/state/calendar/calendar_split_layout_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/components/bottomsheets/selection_bottomsheet.dart';
import 'package:dienstplan/domain/entities/settings.dart' show ThemePreference;

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final settingsState = ref.watch(settingsProvider);
    final isSplitLayout = ref.watch(calendarSplitLayoutProvider);

    // Use settings preference directly, fallback to light mode
    final ThemePreference effectivePref =
        settingsState.value?.themePreference ?? ThemePreference.system;

    return SettingsSection(
      title: l10n.settingsAppearance,
      cards: [
        NavigationCard(
          modalTrigger: true,
          icon: Icons.calendar_view_month_outlined,
          title: l10n.calendarView,
          subtitle: isSplitLayout
              ? l10n.calendarViewWithDayList
              : l10n.calendarViewMonth,
          onTap: () => SelectionBottomsheet.show(
            context: context,
            title: l10n.calendarView,
            items: [
              SelectionItem(title: l10n.calendarViewMonth, value: 'month'),
              SelectionItem(
                title: l10n.calendarViewWithDayList,
                value: 'split',
              ),
            ],
            selectedValue: isSplitLayout ? 'split' : 'month',
            onItemSelected: (value) {
              if (value == null) return;
              ref
                  .read(calendarSplitLayoutProvider.notifier)
                  .setSplitLayout(value == 'split');
              Navigator.of(context).pop();
            },
          ),
        ),
        NavigationCard(
          modalTrigger: true,
          icon: Icons.color_lens_outlined,
          title: l10n.themeMode,
          subtitle: _themeSubtitle(l10n, effectivePref),
          trailing: _buildThemeIndicator(context, effectivePref),
          onTap: () => ThemeModeBottomsheet.show(context, ref),
        ),
      ],
    );
  }

  String _themeSubtitle(AppLocalizations l10n, ThemePreference pref) {
    switch (pref) {
      case ThemePreference.light:
        return l10n.themeModeLight;
      case ThemePreference.dark:
        return l10n.themeModeDark;
      case ThemePreference.system:
        return l10n.themeModeSystem;
    }
  }

  Widget _buildThemeIndicator(BuildContext context, ThemePreference pref) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    switch (pref) {
      case ThemePreference.light:
        return Icon(Icons.wb_sunny_outlined, color: colorScheme.secondary);
      case ThemePreference.dark:
        return Icon(Icons.nightlight_round, color: colorScheme.primary);
      case ThemePreference.system:
        return Icon(Icons.brightness_auto, color: colorScheme.onSurfaceVariant);
    }
  }
}
