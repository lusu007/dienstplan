import AppIntents

@available(iOS 16.0, *)
struct DienstplanShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AskDienstplanIntent(),
            phrases: [
                "\(.applicationName) fragen",
                "\(\.$question) in \(.applicationName)",
                "Frage \(.applicationName) nach \(\.$question)"
            ],
            shortTitle: "Dienstplan fragen",
            systemImageName: "calendar"
        )
    }
}
