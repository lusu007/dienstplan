import 'package:dienstplan/core/utils/app_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperBrandLink extends StatelessWidget {
  const DeveloperBrandLink({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final subtle = Theme.of(context).colorScheme.onSurfaceVariant;
    final textTheme = Theme.of(context).textTheme;
    final captionStyle = textTheme.bodySmall?.copyWith(color: subtle);
    return Semantics(
      link: true,
      child: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: () => launchUrl(
          Uri.parse(AppInfo.developerWebsite),
          mode: LaunchMode.externalApplication,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppInfo.developerLogoPath,
              width: compact ? 24 : 40,
              height: compact ? 24 : 40,
              cacheWidth: compact ? 24 : 40,
              useLogicalCacheSize: true,
              excludeFromSemantics: true,
            ),
            SizedBox(width: compact ? 8 : 12),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scelus Development',
                    style: compact ? captionStyle : textTheme.titleMedium,
                  ),
                  Text(
                    '© ${DateTime.now().year} Lukas Jost',
                    style: compact
                        ? captionStyle
                        : textTheme.bodyMedium?.copyWith(color: subtle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
