import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/core/voice/voice_runtime.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('repeated headless catalogs preserve existing UI logs', () async {
    final dir = await Directory.systemTemp.createTemp('voice-logs');
    addTearDown(() => dir.delete(recursive: true));
    final logs = Directory('${dir.path}/logs')..createSync();
    for (var i = 0; i < 6; i++) {
      await File('${logs.path}/ui-$i.log').writeAsString('UI diagnostic $i');
    }
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => dir.path,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.tekartik.sqflite'),
      (call) async {
        if (call.method == 'getDatabasesPath') return dir.path;
        if (call.method == 'databaseExists') return false;
        return null;
      },
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.tekartik.sqflite'),
        null,
      );
    });
    for (var i = 0; i < 5; i++) {
      final runtime = await VoiceRuntime.create();
      await runtime.catalog();
      await runtime.dispose();
    }
    expect(await logs.list().length, 6);
    for (var i = 0; i < 6; i++) {
      expect(
        await File('${logs.path}/ui-$i.log').readAsString(),
        'UI diagnostic $i',
      );
    }
  });
}
