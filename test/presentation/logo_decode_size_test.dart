import 'dart:math' as math;

import 'package:dienstplan/core/utils/app_info.dart';
import 'package:dienstplan/presentation/widgets/screens/settings/components/dialogs/app_license_page.dart';
import 'package:flutter/foundation.dart';
import 'package:dienstplan/core/l10n/app_localizations.dart';
import 'package:dienstplan/core/l10n/app_localizations_delegates.dart';
import 'package:dienstplan/presentation/screens/about_screen.dart';
import 'package:dienstplan/presentation/state/partner/partner_notifier.dart';
import 'package:dienstplan/presentation/state/partner/partner_ui_state.dart';
import 'package:dienstplan/presentation/widgets/common/developer_brand_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/app_test_builder.dart';

void main() {
  setUp(() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    PackageInfo.setMockInitialValues(
      appName: 'Dienstplan',
      packageName: 'test',
      version: '0.21.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  for (final dpr in [1.0, 2.625, 3.75, 8.0]) {
    for (final compact in [true, false]) {
      testWidgets(
        'brand logo matches physical display size ($dpr, compact=$compact)',
        (tester) async {
          _setView(tester, dpr);
          await tester.pumpWidget(_host(DeveloperBrandLink(compact: compact)));
          final finder = find.byType(Image);
          final image = await _decodedImage(tester, finder);
          final logicalSize = compact ? 24.0 : 40.0;
          final target = math.min(256, (logicalSize * dpr).ceil());
          _measure('brand_$compact', dpr, image);
          expect(image.image!.width, target);
          expect(image.image!.height, target);
          expect(tester.getSize(finder), Size.square(logicalSize));
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }

    testWidgets('license app icon matches physical display size ($dpr)', (
      tester,
    ) async {
      LicenseRegistry.reset();
      LicenseRegistry.addLicense(
        () => Stream.value(
          const LicenseEntryWithLineBreaks(['fixture'], 'Fixture license'),
        ),
      );
      addTearDown(LicenseRegistry.reset);
      _setView(tester, dpr);
      await tester.pumpWidget(
        _host(const AppLicensePage(appIconPath: AppInfo.appIconPath)),
      );
      await tester.pumpAndSettle();
      final finder = find.byType(Image);
      final image = await _decodedImage(tester, finder);
      final target = math.min(1024, (44 * dpr).ceil());
      _measure('licenses', dpr, image);
      expect(image.image!.width, target);
      expect(image.image!.height, target);
      expect(tester.getSize(finder), const Size.square(44));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('about app icon matches physical display size ($dpr)', (
      tester,
    ) async {
      _setView(tester, dpr);
      await tester.pumpWidget(_host(const AboutScreen()));
      final finder = find.byWidgetPredicate(
        (widget) => widget is Image && widget.width == 80,
      );
      final image = await _decodedImage(tester, finder);
      final target = math.min(1024, (80 * dpr).ceil());
      _measure('about', dpr, image);
      expect(image.image!.width, target);
      expect(image.image!.height, target);
      expect(tester.getSize(finder), const Size.square(80));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

void _setView(WidgetTester tester, double dpr) {
  tester.view.devicePixelRatio = dpr;
  tester.view.physicalSize = Size(500 * dpr, 1000 * dpr);
  addTearDown(tester.view.reset);
}

Widget _host(Widget child) => ProviderScope(
  overrides: [partnerProvider.overrideWith(_Partner.new)],
  child: MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: appTestBuilder(),
    home: Scaffold(body: Center(child: child)),
  ),
);

Future<RawImage> _decodedImage(WidgetTester tester, Finder finder) async {
  final widget = tester.widget<Image>(finder);
  final context = tester.element(finder);
  await tester.runAsync(() => precacheImage(widget.image, context));
  await tester.pump();
  final raw = tester.widget<RawImage>(
    find.descendant(of: finder, matching: find.byType(RawImage)),
  );
  expect(raw.image, isNotNull);
  return raw;
}

void _measure(String name, double dpr, RawImage image) {
  final decoded = image.image!;
  debugPrint(
    'Image decode measured (case=$name, dpr=$dpr, '
    'size=${decoded.width}x${decoded.height}, '
    'rgbaBytes=${decoded.width * decoded.height * 4}, '
    'cacheBytes=${PaintingBinding.instance.imageCache.currentSizeBytes})',
  );
}

class _Partner extends PartnerNotifier {
  @override
  Future<PartnerUiState> build() async => PartnerUiState.initial();
}
