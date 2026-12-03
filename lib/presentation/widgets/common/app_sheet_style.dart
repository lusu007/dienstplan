import 'package:material_ui/material_ui.dart';
import 'package:dienstplan/core/constants/glass_tokens.dart';

/// Readable content fill shared by the app and package modal adapters.
Color appModalContentColor(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final surface = isDark
      ? Color.alphaBlend(
          theme.colorScheme.primary.withValues(alpha: glassDialogAccentMixDark),
          theme.colorScheme.surfaceContainerHigh,
        )
      : theme.colorScheme.surface;
  return surface.withValues(
    alpha: isDark ? glassDialogContentAlphaDark : glassDialogContentAlphaLight,
  );
}

/// Restricts the inner Light material recipe to modal content.
class AppModalSurfaceScope extends InheritedWidget {
  const AppModalSurfaceScope({super.key, required super.child});

  static bool isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light &&
      context.dependOnInheritedWidgetOfExactType<AppModalSurfaceScope>() !=
          null;

  @override
  bool updateShouldNotify(AppModalSurfaceScope oldWidget) => false;
}

/// Light shell rules. Dark keeps the existing geometry and white handle.
abstract final class AppSheetStyle {
  static double radius(bool isDark) =>
      isDark ? glassSurfaceRadiusLg + glassSpacingSm / 2 : glassSurfaceRadiusXl;
  static EdgeInsets margin(BuildContext context) => EdgeInsets.fromLTRB(
    glassSpacingSm + MediaQuery.paddingOf(context).left,
    0,
    glassSpacingSm + MediaQuery.paddingOf(context).right,
    glassSpacingSm + MediaQuery.paddingOf(context).bottom,
  );
}

class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      button: true,
      onTap: () => Navigator.maybePop(context),
      child: Padding(
        padding: EdgeInsets.only(
          top: isDark ? glassDragHandleTopGap : glassSpacingLg,
        ),
        child: Center(
          child: Container(
            width: glassDragHandleWidth,
            height: glassDragHandleHeight,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: glassDragHandleAlphaDark)
                  : theme.colorScheme.onSurface.withValues(
                      alpha: glassModalHandleAlphaLight,
                    ),
              borderRadius: BorderRadius.circular(glassSpacingXs / 2),
            ),
          ),
        ),
      ),
    );
  }
}
