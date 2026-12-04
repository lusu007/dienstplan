import Flutter
import Foundation

@MainActor
final class VoiceQueryBridge {
    static let shared = VoiceQueryBridge()
    enum BridgeError: LocalizedError {
        case unavailable, invalidRequest
        var errorDescription: String? {
            switch self {
            case .unavailable: return "Die Dienstplanabfrage ist derzeit nicht verfügbar."
            case .invalidRequest: return "Bitte gib vollständige und eindeutige Dienstplan-Parameter an."
            }
        }
    }

    func execute(query: [String: Any]) async throws -> [String: Any] {
        try await call(method: "query", query: query)
    }

    func catalog() async throws -> [String: Any] {
        try await call(method: "catalog", query: [:])
    }

    private final class Operation {
        var cancel: (() -> Void)?
    }

    private func call(method: String, query: [String: Any]) async throws -> [String: Any] {
        let engine = FlutterEngine(name: "dienstplan.voice.\(UUID().uuidString)")
        let operation = Operation()
        return try await withTaskCancellationHandler(operation: {
          try await withCheckedThrowingContinuation { continuation in
            let channel = FlutterMethodChannel(name: "io.scelus.dienstplan/voice/v1", binaryMessenger: engine.binaryMessenger)
            let id = UUID().uuidString
            var finished = false
            var started = false
            var handlerInstalled = false
            var timeout: Task<Void, Never>?
            func finish(_ result: Result<[String: Any], Error>) {
                guard !finished else { return }
                finished = true
                timeout?.cancel()
                operation.cancel = nil
                if handlerInstalled { channel.setMethodCallHandler(nil) }
                if started { engine.destroyContext() }
                continuation.resume(with: result)
            }
            operation.cancel = { finish(.failure(CancellationError())) }
            guard !Task.isCancelled else { finish(.failure(CancellationError())); return }
            timeout = Task { @MainActor in
                do { try await Task.sleep(nanoseconds: 10_000_000_000) }
                catch { return }
                finish(.failure(BridgeError.unavailable))
            }
            guard engine.run(withEntrypoint: "voiceMain", libraryURI: "package:dienstplan/voice_entrypoint.dart") else {
                finish(.failure(BridgeError.unavailable)); return
            }
            started = true
            GeneratedPluginRegistrant.register(with: engine)
            channel.setMethodCallHandler { call, result in
                guard call.method == "ready" else { result(FlutterMethodNotImplemented); return }
                result(nil)
                guard !finished else { return }
                channel.invokeMethod(method, arguments: ["version": 1, "requestId": id, "localeTag": "de", "query": query]) { raw in
                    if let error = raw as? FlutterError {
                        finish(.failure(error.code == "invalidRequest" ? BridgeError.invalidRequest : BridgeError.unavailable))
                    } else if let response = raw as? [String: Any], method != "query" || response["requestId"] as? String == id {
                        finish(.success(response))
                    } else { finish(.failure(BridgeError.unavailable)) }
                }
            }
            handlerInstalled = true

          }
        }, onCancel: {
            Task { @MainActor in operation.cancel?() }
        })
    }
}
