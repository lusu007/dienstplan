import 'package:dienstplan/presentation/widgets/common/app_glass_icon_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dienstplan/domain/entities/german_state.dart';
import 'package:dienstplan/presentation/state/school_holidays/school_holidays_notifier.dart';
import 'package:dienstplan/presentation/state/settings/settings_notifier.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/settings_section.dart';
import 'package:dienstplan/presentation/widgets/common/cards/navigation_card.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/components/bottomsheets/german_state_bottomsheet.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/components/bottomsheets/holiday_color_bottomsheet.dart';
import 'package:dienstplan/core/constants/accent_color_palette.dart';
import 'package:dienstplan/presentation/extensions/accent_color_extensions.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';

class SchoolHolidaysSection extends ConsumerWidget {
  const SchoolHolidaysSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holidaysState = ref.watch(schoolHolidaysProvider);
    final settingsState = ref.watch(settingsProvider).value;
    final l10n = AppLocalizations.of(context);

    return holidaysState.when(
      loading: () => SettingsSection(
        title: l10n.schoolHolidays,
        cards: [
          NavigationCard(
            icon: Icons.school_outlined,
            title: l10n.showSchoolHolidays,
            subtitle: l10n.loading,
            trailing: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            onTap: null,
          ),
        ],
      ),
      error: (error, stack) => SettingsSection(
        title: l10n.schoolHolidays,
        cards: [
          NavigationCard(
            icon: Icons.school_outlined,
            title: l10n.showSchoolHolidays,
            subtitle: l10n.errorLoading,
            trailing: const Switch(value: false, onChanged: null),
            onTap: null,
          ),
        ],
      ),
      data: (state) {
        final isEnabled = state.isEnabled;
        final needsStateHint = isEnabled && state.selectedStateCode == null;
        final selectedState = state.selectedStateCode != null
            ? GermanState.findByCode(state.selectedStateCode!)
            : null;

        return SettingsSection(
          title: l10n.schoolHolidays,
          cards: [
            NavigationCard(
              icon: Icons.school_outlined,
              title: l10n.showSchoolHolidays,
              subtitle: isEnabled ? l10n.enabled : l10n.disabled,
              trailing: Switch(
                value: isEnabled,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  ref
                      .read(schoolHolidaysProvider.notifier)
                      .toggleEnabled(value);
                },
              ),
              onTap: null,
            ),
            NavigationCard(
              modalTrigger: true,
              icon: Icons.location_on_outlined,
              title: l10n.federalState,
              subtitle: selectedState?.name ?? l10n.noFederalStateSelected,
              enabled: isEnabled,
              onTap: isEnabled
                  ? () async {
                      final container = ProviderScope.containerOf(
                        context,
                        listen: false,
                      );
                      final route = ModalRoute.of(context);
                      final selected = await GermanStateBottomsheet.show(
                        context,
                        state.selectedStateCode,
                      );

                      // Snapshot restoration can replace this section while
                      // its page and the app's provider scope remain alive.
                      if (!(route?.isActive ?? context.mounted)) return;
                      if (selected != null) {
                        await container
                            .read(schoolHolidaysProvider.notifier)
                            .setSelectedState(selected);
                      }
                    }
                  : null,
            ),
            // Show error message if there's an error
            if (state.error != null)
              NavigationCard(
                icon: Icons.error_outline,
                title: l10n.error,
                subtitle: state.getResolvedError(l10n) ?? l10n.errorLoading,
                trailing: AppGlassIconButton(
                  tooltip: l10n.close,
                  icon: Icons.close,
                  onPressed: () {
                    ref.read(schoolHolidaysProvider.notifier).clearError();
                  },
                ),
                onTap: null,
              ),
            NavigationCard(
              modalTrigger: true,
              icon: Icons.color_lens_outlined,
              title: l10n.holidayAccentColor,
              subtitle: needsStateHint
                  ? l10n.selectFederalStateFirst
                  : _getHolidayAccentColorName(settingsState, l10n),
              trailing: _buildHolidayAccentColorChip(
                context,
                settingsState?.holidayAccentColorValue,
              ),
              enabled: isEnabled && state.selectedStateCode != null,
              onTap: (isEnabled && state.selectedStateCode != null)
                  ? () => HolidayColorBottomsheet.show(
                      context,
                      heightPercentage: 0.6, // 60% like Duty Group accent color
                    )
                  : null,
            ),
            NavigationCard(
              icon: Icons.refresh_outlined,
              title: l10n.refreshHolidayData,
              subtitle: needsStateHint
                  ? l10n.selectFederalStateFirst
                  : state.lastRefreshTime != null
                  ? l10n.lastUpdated(
                      _formatLastUpdate(state.lastRefreshTime!, l10n),
                    )
                  : l10n.notUpdatedYet,
              enabled: isEnabled && state.selectedStateCode != null,
              onTap:
                  (isEnabled &&
                      state.selectedStateCode != null &&
                      !state.isRefreshing)
                  ? () {
                      ref
                          .read(schoolHolidaysProvider.notifier)
                          .refreshHolidays();
                    }
                  : null,
              trailing: state.isRefreshing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
          ],
        );
      },
    );
  }

  String _getHolidayAccentColorName(
    dynamic settingsState,
    AppLocalizations l10n,
  ) {
    final int value =
        settingsState?.holidayAccentColorValue ??
        AccentColorDefaults.holidayAccentColorValue;
    final AccentColor? match = AccentColor.fromValue(value);
    if (match != null) return match.toLabel(l10n);
    return '#${value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  Widget _buildHolidayAccentColorChip(BuildContext context, int? colorValue) {
    final int value = colorValue ?? AccentColorDefaults.holidayAccentColorValue;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Color(value),
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
    );
  }

  String _formatLastUpdate(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return l10n.justNow;
    } else if (difference.inMinutes < 60) {
      return l10n.minutesAgo(difference.inMinutes);
    } else if (difference.inHours < 24) {
      return l10n.hoursAgo(difference.inHours);
    } else {
      return l10n.daysAgo(difference.inDays);
    }
  }
}
