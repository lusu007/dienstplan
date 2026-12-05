import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'core/voice/voice_runtime.dart';

@pragma('vm:entry-point')
void voiceMain() {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.scelus.dienstplan/voice/v1');
  final runtime = VoiceRuntime.create();
  channel.setMethodCallHandler((call) async {
    if (call.method == 'catalog') return (await runtime).catalog();
    if (call.method != 'query') throw MissingPluginException();
    try {
      final data = Map<String, Object?>.from(call.arguments as Map);
      final current = await runtime;
      try {
        return await current.handle(data);
      } finally {
        await current.dispose();
      }
    } on FormatException {
      throw PlatformException(
        code: 'invalidRequest',
        message: 'Invalid voice query parameters',
      );
    } catch (_) {
      throw PlatformException(
        code: 'queryFailed',
        message: 'Voice query failed',
      );
    }
  });
  unawaited(channel.invokeMethod<void>('ready'));
}
