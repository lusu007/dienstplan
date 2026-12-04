import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../l10n/app_localizations_de.dart';
import '../utils/logger.dart';
import '../../data/services/database_service.dart';
import '../../data/daos/settings_dao.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/voice/voice_config_catalog.dart';
import '../../data/voice/voice_query_source_impl.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/failures/result.dart';
import '../../domain/use_cases/answer_voice_query_use_case.dart';
import '../../domain/voice/voice_query.dart';
import '../../shared/utils/schedule_isolate.dart';
import 'voice_answer_formatter.dart';
import 'voice_wire_codec.dart';

class VoiceRuntime {
  VoiceRuntime(this.useCase);
  final AnswerVoiceQueryUseCase useCase;
  Future<void> _tail = Future.value();
  static Future<VoiceRuntime> create() async {
    WidgetsFlutterBinding.ensureInitialized();
    await AppLogger.initialize();
    final db = DatabaseService();
    final source = VoiceQuerySourceImpl(
      settings: SettingsRepositoryImpl(SettingsDao(db)),
      loadConfigs: const VoiceConfigCatalog().load,
      // Generate from the current immutable configuration, avoiding stale UI caches
      // and concurrent writes/invalidation when a voice engine starts first.
      readRange: (_, _, _) async => Result.success(<Schedule>[]),
      generate: (config, start, end) =>
          ScheduleGenerationIsolate.generateSchedules(
            config: config,
            startDate: start,
            endDate: end,
          ),
    );
    return VoiceRuntime(AnswerVoiceQueryUseCase(source, LocalVoiceClock()));
  }

  Future<Map<String, Object?>> handle(Map<String, Object?> data) {
    final result = Completer<Map<String, Object?>>();
    _tail = _tail.then((_) async {
      try {
        final request = VoiceWireCodec.decodeRequest(data);
        await initializeDateFormatting('de');
        final answer = await useCase.execute(request.query);
        final text = VoiceAnswerFormatter().format(
          answer,
          AppLocalizationsDe(),
        );
        result.complete(VoiceWireCodec.encodeResponse(request, answer, text));
      } catch (e, st) {
        result.completeError(e, st);
      }
    });
    return result.future;
  }

  Future<Map<String, Object?>> catalog() async {
    final own = await useCase.source.resolve(VoiceSubject.self);
    if (own.isFailure) return {'groups': <Object>[], 'dutyTypes': <Object>[]};
    final partner = await useCase.source.resolve(VoiceSubject.partner);
    final configs = [
      own.value.config,
      if (partner.isSuccess) partner.value.config,
    ];
    final types = <String, String>{};
    for (final config in configs) {
      for (final entry in config.dutyTypes.entries) {
        types.putIfAbsent(entry.key, () => entry.value.label);
      }
    }
    return {
      'groups': [
        for (final g in own.value.config.dutyGroups)
          {'id': g.id, 'name': g.name},
      ],
      'dutyTypes': [
        for (final e in types.entries) {'id': e.key, 'name': e.value},
      ],
    };
  }

  Future<void> dispose() async {
    await _tail;
  }
}
