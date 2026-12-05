import AppIntents
import Foundation

@available(iOS 16.0, *)
enum DienstplanQuestion: String, AppEnum {
    case nextDuty, nextPartnerDuty, nextNightDuty, nextPartnerNightDuty, groupNextNight, dutiesOnDate, partnerDutiesOnDate, groupsForShift, nightGroupsToday, groupOverview, nextShift, previousShift, nextFree, partnerNextFree, freePeriod, partnerFreePeriod, commonFree, week, partnerWeek, weekend, partnerWeekend, countDuties, partnerCountDuties
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Dienstplan-Frage")
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .nextDuty: "Wann habe ich das nächste Mal Dienst",
        .nextPartnerDuty: "Wann hat mein Partner das nächste Mal Dienst",
        .nextNightDuty: "Wann habe ich das nächste Mal Nachtdienst",
        .nextPartnerNightDuty: "Wann hat mein Partner das nächste Mal Nachtdienst",
        .groupNextNight: "Wann hat eine Dienstgruppe das nächste Mal Nachtdienst",
        .dutiesOnDate: "Wie habe ich an einem Datum Dienst",
        .partnerDutiesOnDate: "Wie hat mein Partner an einem Datum Dienst",
        .groupsForShift: "Welche Dienstgruppe hatte an einem Datum eine Schicht",
        .nightGroupsToday: "Wer hat heute Nachtdienst",
        .groupOverview: "Welche Dienstgruppen haben an einem Datum Dienst",
        .nextShift: "Welche Dienstgruppe hat nach mir Dienst",
        .previousShift: "Welche Dienstgruppe hat vor mir Dienst",
        .nextFree: "Wann habe ich das nächste Mal frei",
        .partnerNextFree: "Wann hat mein Partner das nächste Mal frei",
        .freePeriod: "Wie lange habe ich jetzt frei",
        .partnerFreePeriod: "Wie lange hat mein Partner jetzt frei",
        .commonFree: "Wann haben wir gemeinsam frei",
        .week: "Wie arbeite ich diese Woche",
        .partnerWeek: "Wie arbeitet mein Partner diese Woche",
        .weekend: "Habe ich am Wochenende Dienst",
        .partnerWeekend: "Hat mein Partner am Wochenende Dienst",
        .countDuties: "Wie viele Dienste habe ich diesen Monat noch",
        .partnerCountDuties: "Wie viele Dienste hat mein Partner diesen Monat noch",
    ]

    // These are invocation presets, not duplicated schedule calculations.
    func parameters(nightDutyTypeId: String = "N") -> [String: Any] {
        switch self {
        case .nextDuty: return ["kind": "nextDuty"]
        case .nextPartnerDuty: return ["kind": "nextDuty", "subject": "partner"]
        case .nextNightDuty: return ["kind": "nextDuty", "dutyTypeId": nightDutyTypeId]
        case .nextPartnerNightDuty: return ["kind": "nextDuty", "subject": "partner", "dutyTypeId": nightDutyTypeId]
        case .groupNextNight: return ["kind": "nextDuty", "subject": "group", "dutyTypeId": nightDutyTypeId]
        case .dutiesOnDate: return ["kind": "dutiesOnDate"]
        case .partnerDutiesOnDate: return ["kind": "dutiesOnDate", "subject": "partner"]
        case .groupsForShift, .nightGroupsToday: return ["kind": "groupsForShift"]
        case .groupOverview: return ["kind": "dutiesOnDate", "subject": "self", "allGroups": true]
        case .nextShift: return ["kind": "adjacentShift", "direction": "next"]
        case .previousShift: return ["kind": "adjacentShift", "direction": "previous"]
        case .nextFree: return ["kind": "nextFree"]
        case .partnerNextFree: return ["kind": "nextFree", "subject": "partner"]
        case .freePeriod: return ["kind": "freePeriod"]
        case .partnerFreePeriod: return ["kind": "freePeriod", "subject": "partner"]
        case .commonFree: return ["kind": "commonFree", "subject": "self"]
        case .week: return ["kind": "dutiesInPeriod", "period": "week"]
        case .partnerWeek: return ["kind": "dutiesInPeriod", "subject": "partner", "period": "week"]
        case .weekend: return ["kind": "dutiesInPeriod", "period": "weekend"]
        case .partnerWeekend: return ["kind": "dutiesInPeriod", "subject": "partner", "period": "weekend"]
        case .countDuties: return ["kind": "countDuties", "period": "remainingMonth"]
        case .partnerCountDuties: return ["kind": "countDuties", "subject": "partner", "period": "remainingMonth"]
        }
    }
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

    @MainActor func perform() async throws -> some IntentResult & ProvidesDialog {
        let nightQuestions: [DienstplanQuestion] = [.nextNightDuty, .nextPartnerNightDuty, .groupNextNight, .nightGroupsToday]
        var nightType: DienstplanDutyType?
        if nightQuestions.contains(question) {
            if let dutyType { nightType = dutyType }
            else {
                let matches = try await DienstplanDutyTypeQuery().entities(matching: "Nachtdienst")
                if matches.count == 1 { nightType = matches[0] }
                else { nightType = try await $dutyType.requestValue("Welcher Diensttyp ist der Nachtdienst in deinem Plan?") }
            }
        }
        var query = question.parameters(nightDutyTypeId: nightType?.id ?? "N")
        if query["subject"] == nil { query["subject"] = subject == .myself ? "self" : subject.rawValue }
        if query["subject"] as? String == "group" {
            let selected: DienstplanGroup
            if let group { selected = group } else { selected = try await $group.requestValue("Welche Dienstgruppe meinst du?") }
            query["groupId"] = selected.id
        }
        let kind = query["kind"] as? String
        if kind == "dutiesOnDate" || kind == "groupsForShift" {
            let selected: Date
            if question == .nightGroupsToday { selected = Date() }
            else if let date { selected = date }
            else { selected = try await $date.requestValue("Für welches vollständige Datum?") }
            query["date"] = Self.calendarDate(selected)
        }
        if kind == "groupsForShift" {
            let selected: DienstplanDutyType
            if let nightType { selected = nightType }
            else if let dutyType { selected = dutyType }
            else { selected = try await $dutyType.requestValue("Welchen Diensttyp meinst du?") }
            query["dutyTypeId"] = selected.id
        } else if kind == "nextDuty", query["dutyTypeId"] == nil, let dutyType {
            query["dutyTypeId"] = dutyType.id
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
