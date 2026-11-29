import 'package:material_ui/material_ui.dart';
import 'package:dienstplan/presentation/widgets/common/developer_brand_link.dart';
import 'package:auto_route/auto_route.dart';
import 'package:dienstplan/core/constants/glass_tokens.dart';
import 'package:dienstplan/core/routing/app_router.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';

class SettingsFooter extends StatefulWidget {
  const SettingsFooter({super.key});

  @override
  State<SettingsFooter> createState() => _SettingsFooterState();
}

class _SettingsFooterState extends State<SettingsFooter> {
  int _footerTapCount = 0;
  DateTime? _lastTapTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextStyle? footerStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: colorScheme.onSurfaceVariant);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DeveloperBrandLink(compact: true),
        const SizedBox(height: glassSpacingSm),
        GestureDetector(
          onTap: _handleFooterTap,
          behavior: HitTestBehavior.opaque,
          child: Text(l10n.weLoveOss, style: footerStyle),
        ),
      ],
    );
  }

  void _handleFooterTap() {
    final DateTime now = DateTime.now();
    if (_lastTapTime != null && now.difference(_lastTapTime!).inSeconds > 3) {
      _footerTapCount = 0;
    }
    _footerTapCount++;
    _lastTapTime = now;
    if (_footerTapCount >= 7) {
      _footerTapCount = 0;
      if (mounted) context.router.push(DebugRoute());
    }
  }
}
