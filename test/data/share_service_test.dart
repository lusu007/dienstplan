import 'dart:io';
import 'dart:ui' as ui;

import 'package:dienstplan/core/l10n/app_localizations_de.dart';
import 'package:dienstplan/data/services/share_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final failToSave in [false, true]) {
    test(
      'sharing releases native graphics resources when saving ${failToSave ? 'fails' : 'succeeds'}',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'dienstplan-share-',
        );
        final images = <ui.Image>{};
        final pictures = <ui.Picture>{};
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final decodedSizes = <ui.Size>[];
        var sharedImage = false;
        var createdImages = 0;
        int? imagesAtShare;
        int? picturesAtShare;
        ui.Image.onCreate = (image) {
          createdImages++;
          decodedSizes.add(
            ui.Size(image.width.toDouble(), image.height.toDouble()),
          );
          images.add(image);
        };
        ui.Image.onDispose = images.remove;
        ui.Picture.onCreate = pictures.add;
        ui.Picture.onDispose = pictures.remove;
        addTearDown(() async {
          ui.Image.onCreate = null;
          ui.Image.onDispose = null;
          ui.Picture.onCreate = null;
          ui.Picture.onDispose = null;
          messenger.setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
          messenger.setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/share'),
            null,
          );
          await directory.delete(recursive: true);
        });
        PackageInfo.setMockInitialValues(
          appName: 'Dienstplan',
          packageName: 'test',
          version: '0.21.0',
          buildNumber: '1',
          buildSignature: '',
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async {
            if (failToSave) {
              throw PlatformException(code: 'temporary_directory_unavailable');
            }
            return directory.path;
          },
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/share'),
          (call) async {
            imagesAtShare = images.length;
            picturesAtShare = pictures.length;
            final arguments = Map<String, dynamic>.from(call.arguments as Map);
            final paths = arguments['paths'] as List?;
            if (paths != null && paths.isNotEmpty) {
              final bytes = await File(paths.single as String).readAsBytes();
              expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
              final header = ByteData.sublistView(bytes);
              expect(header.getUint32(16), 1080);
              expect(header.getUint32(20), 1920);
              sharedImage = true;
            }
            return 'dev.fluttercommunity.plus/share/unavailable';
          },
        );

        await ShareService().shareApp(AppLocalizationsDe());

        expect(sharedImage, !failToSave);
        expect(createdImages, greaterThanOrEqualTo(2));
        expect(decodedSizes, contains(const ui.Size(480, 480)));
        expect(decodedSizes, isNot(contains(const ui.Size(1024, 1024))));
        expect(imagesAtShare, 0);
        expect(picturesAtShare, 0);
        expect(
          images,
          isEmpty,
          reason: 'Generated images must release native memory',
        );
        expect(
          pictures,
          isEmpty,
          reason: 'Recorded pictures must release native memory',
        );
      },
    );
  }
}
