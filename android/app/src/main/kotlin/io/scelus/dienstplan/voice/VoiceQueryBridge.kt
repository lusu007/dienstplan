package io.scelus.dienstplan.voice

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout

internal class VoiceBridgeException(val reason: String) : Exception(reason)

internal class VoiceQueryBridge(private val context: Context) {
  suspend fun execute(query: Map<String, Any?>): Map<String, Any?> = call("query", query)

  suspend fun catalog(): Map<String, Any?> = call("catalog", emptyMap())

  private suspend fun call(method: String, query: Map<String, Any?>): Map<String, Any?> =
    withTimeout(10_000L) {
      withContext(Dispatchers.Main.immediate) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context.applicationContext)
        loader.ensureInitializationComplete(context.applicationContext, null)
        val engine = FlutterEngine(context.applicationContext)
        try {
          val ready = CompletableDeferred<Unit>()
          val channel =
            MethodChannel(engine.dartExecutor.binaryMessenger, "io.scelus.dienstplan/voice/v1")
          channel.setMethodCallHandler { call, result ->
            if (call.method == "ready") {
              ready.complete(Unit)
              result.success(null)
            } else result.notImplemented()
          }
          engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
              loader.findAppBundlePath(),
              "package:dienstplan/voice_entrypoint.dart",
              "voiceMain",
            )
          )
          ready.await()
          val id = UUID.randomUUID().toString()
          val envelope =
            mapOf("version" to 1, "requestId" to id, "localeTag" to "de", "query" to query)
          suspendCancellableCoroutine { continuation ->
            channel.invokeMethod(
              method,
              envelope,
              object : MethodChannel.Result {
                override fun success(result: Any?) {
                  if (!continuation.isActive) return
                  val raw = result as? Map<*, *>
                  if (raw == null || (method == "query" && raw["requestId"] != id)) {
                    continuation.resumeWithException(VoiceBridgeException("invalidResponse"))
                    return
                  }
                  val response = raw.entries.associate { (key, value) -> key.toString() to value }
                  continuation.resume(response)
                }

                override fun error(code: String, message: String?, details: Any?) {
                  if (continuation.isActive)
                    continuation.resumeWithException(VoiceBridgeException(code))
                }

                override fun notImplemented() {
                  if (continuation.isActive)
                    continuation.resumeWithException(VoiceBridgeException("unavailable"))
                }
              },
            )
          }
        } finally {
          engine.destroy()
        }
      }
    }
}
