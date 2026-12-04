import AppIntents
import Foundation

@available(iOS 16.0, *)
enum DienstplanQuestion: String, AppEnum {
    case nextDuty, dutiesOnDate, groupsForShift, adjacentShift, nextFree, freePeriod, commonFree, dutiesInPeriod, countDuties, groupOverview
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Dienstplan-Frage")
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .nextDuty: "Nächster Dienst", .dutiesOnDate: "Dienst an einem Datum", .groupsForShift: "Dienstgruppe einer Schicht",
        .adjacentShift: "Vorherige oder nächste Schicht", .nextFree: "Nächster freier Tag", .freePeriod: "Wie lange frei",
        .commonFree: "Gemeinsam frei", .dutiesInPeriod: "Wochen- oder Wochenendplan", .countDuties: "Verbleibende Dienste", .groupOverview: "Dienstgruppen an einem Datum"
    ]
}
@available(iOS 16.0, *)
enum DienstplanSubject: String, AppEnum {
    case myself, partner, group
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Planbezug")
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [.myself: "Ich", .partner: "Mein Partner", .group: "Dienstgruppe"]
}
@available(iOS 16.0, *)
enum DienstplanPeriod: String, AppEnum {
    case week, weekend, remainingMonth
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Zeitraum")
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [.week: "Diese Woche", .weekend: "Am Wochenende", .remainingMonth: "Diesen Monat noch"]
}
@available(iOS 16.0, *)
enum DienstplanDirection: String, AppEnum {
    case previous, next
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Schichtfolge")
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [.previous: "Vor mir", .next: "Nach mir"]
}

@available(iOS 16.0, *)
struct DienstplanGroup: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Dienstgruppe")
    static let defaultQuery = DienstplanGroupQuery()
    var id: String
    var name: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}
@available(iOS 16.0, *)
struct DienstplanGroupQuery: EntityStringQuery {
    @MainActor func suggestedEntities() async throws -> [DienstplanGroup] {
        let catalog = try await VoiceQueryBridge.shared.catalog()
        return (catalog["groups"] as? [[String: String]] ?? []).compactMap {
            guard let id = $0["id"], let name = $0["name"] else { return nil }
            return DienstplanGroup(id: id, name: name)
        }
    }
    func entities(for identifiers: [String]) async throws -> [DienstplanGroup] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }
    func entities(matching string: String) async throws -> [DienstplanGroup] {
        try await suggestedEntities().filter { $0.name.localizedCaseInsensitiveContains(string) || $0.id.caseInsensitiveCompare(string) == .orderedSame }
    }
}
@available(iOS 16.0, *)
struct DienstplanDutyType: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Diensttyp")
    static let defaultQuery = DienstplanDutyTypeQuery()
    var id: String
    var name: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}
@available(iOS 16.0, *)
struct DienstplanDutyTypeQuery: EntityStringQuery {
    @MainActor func suggestedEntities() async throws -> [DienstplanDutyType] {
        let catalog = try await VoiceQueryBridge.shared.catalog()
        return (catalog["dutyTypes"] as? [[String: String]] ?? []).compactMap {
            guard let id = $0["id"], let name = $0["name"] else { return nil }
            return DienstplanDutyType(id: id, name: name)
        }
    }
    func entities(for identifiers: [String]) async throws -> [DienstplanDutyType] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }
    func entities(matching string: String) async throws -> [DienstplanDutyType] {
        try await suggestedEntities().filter { $0.name.localizedCaseInsensitiveContains(string) || $0.id.caseInsensitiveCompare(string) == .orderedSame }
    }
}

@available(iOS 16.0, *)
struct AskDienstplanIntent: AppIntent {
    static let title: LocalizedStringResource = "Dienstplan fragen"
    static let description = IntentDescription("Fragen zu Diensten, Dienstgruppen und freien Tagen laut Gruppenplan. Ohne Uhrzeiten. Nächste Dienste werden ab morgen gesucht.")
    static let openAppWhenRun = false
    @Parameter(title: "Frage", default: .nextDuty) var question: DienstplanQuestion
    @Parameter(title: "Für wen", default: .myself) var subject: DienstplanSubject
    @Parameter(title: "Datum", kind: .date) var date: Date?
    @Parameter(title: "Diensttyp") var dutyType: DienstplanDutyType?
    @Parameter(title: "Dienstgruppe") var group: DienstplanGroup?
    @Parameter(title: "Zeitraum", default: .week) var period: DienstplanPeriod
    @Parameter(title: "Schichtfolge", default: .next) var direction: DienstplanDirection

    @MainActor func perform() async throws -> some IntentResult & ProvidesDialog {
        var query: [String: Any] = ["kind": question == .groupOverview ? "dutiesOnDate" : question.rawValue,
                                    "subject": subject == .myself ? "self" : subject.rawValue]
        if subject == .group {
            let selected: DienstplanGroup
            if let group { selected = group } else { selected = try await $group.requestValue("Welche Dienstgruppe meinst du?") }
            query["groupId"] = selected.id
        }
        switch question {
        case .dutiesOnDate, .groupsForShift, .groupOverview:
            let selected: Date
            if let date { selected = date } else { selected = try await $date.requestValue("Für welches vollständige Datum?") }
            query["date"] = Self.calendarDate(selected)
            if question == .groupOverview { query["allGroups"] = true; query["subject"] = "self"; query.removeValue(forKey: "groupId") }
            if question == .groupsForShift {
                let selectedType: DienstplanDutyType
                if let dutyType { selectedType = dutyType } else { selectedType = try await $dutyType.requestValue("Welchen Diensttyp meinst du?") }
                query["dutyTypeId"] = selectedType.id
            }
        case .nextDuty: if let dutyType { query["dutyTypeId"] = dutyType.id }
        case .adjacentShift: query["direction"] = direction.rawValue
        case .dutiesInPeriod: query["period"] = period.rawValue
        case .countDuties: query["period"] = "remainingMonth"
        case .commonFree: query["subject"] = "self"; query.removeValue(forKey: "groupId")
        case .nextFree, .freePeriod: break
        }
        let response = try await VoiceQueryBridge.shared.execute(query: query)
        guard let text = response["spokenText"] as? String else { throw VoiceQueryBridge.BridgeError.unavailable }
        return .result(dialog: "\(text)")
    }

    static func calendarDate(_ date: Date, calendar: Calendar = .current) -> String {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let parts = gregorian.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }
}
