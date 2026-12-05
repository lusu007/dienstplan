import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dienstplan/data/voice/voice_config_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bundled and newer persisted snapshots load without writes', () async {
    final dir = await Directory.systemTemp.createTemp('voice-catalog');
    addTearDown(() => dir.delete(recursive: true));
    final map = jsonDecode(
      File('assets/schedules/esd_polizei_bremen.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    map['version'] = '99.0.0';
    final f = File('${dir.path}/custom.json');
    await f.writeAsString(jsonEncode(map));
    final before = await f.readAsString();
    final configs = await VoiceConfigCatalog(directory: dir).load();
    expect(
      configs.firstWhere((c) => c.name == (map['meta'] as Map)['name']).version,
      '99.0.0',
    );
    expect(await f.readAsString(), before);
    expect(await dir.list().length, 1);
  });
  test('broken persisted files do not hide healthy bundled plans', () async {
    final dir = await Directory.systemTemp.createTemp('voice-catalog');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/custom.json').writeAsString('{');
    await File('${dir.path}/esd_polizei_bremen.json').writeAsString('');
    final configs = await VoiceConfigCatalog(directory: dir).load();
    expect(configs.length, 5);
    expect(configs.any((c) => c.name == 'Einsatz- und Streifendienst'), isTrue);
  });
}
