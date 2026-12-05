//
//  RecordBoardsUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The example day of the approved boards (Marina, Júlia and Renata), so `BoardsRecordsUITests` can take a picture of
/// each screen in the board's state. All names are made up. `-uiBoards` takes words, comma-separated: `today` (a visit
/// of Marina already registered today), `old` (her visit of 20 days ago had a reaction), `many` (a lot to remember),
/// `draft` (a visit she has not finished), `fieldOff` (a field about the client switched off) and `required`.
enum RecordBoardsUITestSeeding {
    static let argument = "-uiBoards"
    static let marina = fixed(1)
    static let julia = fixed(2)
    static let renata = fixed(3)
    static let marinaVisit = fixed(0x101)
    static let juliaVisit = fixed(0x102)
    static let renataVisit = fixed(0x103)
    static let oldRecord = fixed(0x201)
    static let todayRecord = fixed(0x202)
    static let draftRecord = fixed(0x203)
    static let skinField = RecordFieldSetting.customKeyPrefix + "boards-skin"
    static let routineField = RecordFieldSetting.customKeyPrefix + "boards-routine"
    static let feelingField = RecordFieldSetting.customKeyPrefix + "boards-feeling"
    static let serviceName = "Limpeza de pele profunda"

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard let flag = arguments.firstIndex(of: argument), arguments.indices.contains(flag + 1),
              let repository = dependencies.vault.repository else { return }
        let words = Set(arguments[flag + 1].split(separator: ",").map(String.init))
        await seed(into: repository, words: words, now: Date())
        VaultWriteTestHook.armIfRequested(arguments: arguments)
    }

    private static func seed(into repository: any ClientRecordRepository, words: Set<String>, now: Date) async {
        await useAfternoon(repository, now: now)
        await addFields(repository, words: words, now: now)
        let deep = Service(name: serviceName, durationMinutes: 75, followUpWeeks: 4)
        // The onboarding already made a "Glow Facial": a second one would show twice in "Appears in" (8Q).
        let existing = (try? await repository.services()) ?? []
        let glow = existing.first { $0.name == "Glow Facial" } ?? Service(name: "Glow Facial", durationMinutes: 60)
        try? await repository.save(deep)
        try? await repository.save(glow)
        for client in clients(words: words, now: now) { _ = try? await repository.save(client) }
        for visit in visits(deep: deep, glow: glow, words: words, now: now) { try? await repository.save(visit) }
        for record in records(service: deep, words: words, now: now) { try? await repository.save(record) }
    }

    // MARK: - Pieces

    /// The boards are drawn at half past three: her business is in the zone where it is now the middle of the
    /// afternoon, so today's later visits are still today whatever time the test runs.
    private static func useAfternoon(_ repository: any ClientRecordRepository, now: Date) async {
        guard var profile = try? await repository.profile() else { return }
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        let ahead = (15 - utc.component(.hour, from: now) + 36) % 24 - 12
        // "Etc/GMT-3" is three hours ahead of Greenwich: the sign is the other way round.
        profile.timeZoneID = ahead == 0 ? "Etc/GMT" : "Etc/GMT\(ahead > 0 ? "-" : "+")\(abs(ahead))"
        profile.displayName = "Luana Ribeiro"
        try? await repository.save(profile)
    }

    private static func addFields(_ repository: any ClientRecordRepository, words: Set<String>, now: Date) async {
        guard var template = try? await repository.recordTemplate() else { return }
        if words.contains("required") {
            for index in template.fields.indices where template.fields[index].isOn && index < 2 {
                template.fields[index].isRequired = true
            }
        }
        template.fields += [
            RecordFieldSetting(
                profession: .esthetician, key: skinField, customName: "Tipo de pele",
                isOn: !words.contains("fieldOff"), kind: .choice, options: ["Mista", "Oleosa", "Seca"],
                place: .client, showsInImportant: true
            ),
            RecordFieldSetting(
                profession: .esthetician, key: routineField, customName: "Rotina em casa", isOn: true, kind: .text,
                place: .client
            )
        ]
        if words.contains("draft") {
            template.fields.append(RecordFieldSetting(
                profession: .esthetician, key: feelingField, customName: "Sensação relatada", isOn: true, kind: .text
            ))
        }
        template.updatedAt = now
        try? await repository.save(template)
    }

    private static func clients(words: Set<String>, now: Date) -> [Client] {
        let many = words.contains("many")
        var marinaClient = Client(
            id: marina, name: "Marina Costa", phoneE164: "+5511955550001", createdAt: day(-270, now),
            importantNote: "Pele fina nas bochechas", allergies: many ? ["Fragrância", "Látex"] : ["Fragrância"],
            sensitivities: ["Ácidos acima de 20%"], preferences: ["Prefere fim da tarde", "Água morna na limpeza"]
                + (many ? ["Música baixa", "Sem conversa"] : []),
            recurringRequests: ["Extração só na zona T"]
        )
        marinaClient.fieldEntries = [
            RecordFieldEntry(key: skinField, name: "Tipo de pele", kind: .choice, value: "Mista"),
            RecordFieldEntry(
                key: routineField, name: "Rotina em casa", kind: .text,
                value: "Sabonete suave e protetor solar todo dia"
            )
        ]
        if words.contains("line") {
            marinaClient.rememberedLines = [
                RememberedLine(
                    id: fixed(0x301), text: "Sensação relatada: Leve ardência", since: day(-20, now),
                    recordID: oldRecord
                )
            ]
        }
        return [
            marinaClient,
            Client(id: julia, name: "Júlia Mendes", phoneE164: "+5511955550002", createdAt: day(-120, now)),
            Client(id: renata, name: "Renata Alves", phoneE164: "+5511955550003", createdAt: day(-1, now))
        ]
    }

    private static func visits(deep: Service, glow: Service, words: Set<String>, now: Date) -> [Appointment] {
        // With a draft, Marina's visit is over and only waits to be finished (10M, 10Q).
        let marinaStart = now.addingTimeInterval((words.contains("draft") ? -80 : 25) * 60)
        func visit(_ id: UUID, _ client: UUID, _ service: Service, _ start: Date, _ status: AppointmentStatus)
            -> Appointment {
            Appointment(
                id: id, clientID: client, serviceID: service.id, serviceName: service.name, startsAt: start,
                endsAt: start.addingTimeInterval(TimeInterval(service.durationMinutes * 60)), status: status,
                createdAt: min(now, start).addingTimeInterval(-86_400)
            )
        }
        return [
            visit(marinaVisit, marina, deep, marinaStart, .confirmed),
            visit(juliaVisit, julia, glow, now.addingTimeInterval(115 * 60), .confirmed),
            visit(renataVisit, renata, deep, now.addingTimeInterval(175 * 60), .booked),
            visit(fixed(0x104), julia, glow, day(-58, now), .completed)
        ]
    }

    private static func records(service: Service, words: Set<String>, now: Date) -> [TreatmentRecord] {
        let before = TreatmentRecord(
            id: oldRecord, clientID: marina, serviceID: service.id, serviceName: service.name,
            createdAt: day(-20, now), performedAt: day(-20, now), result: .good,
            technique: "Limpeza de pele profunda, Extração, LED", productsUsed: ["Ácido mandélico", "Niacinamida"],
            resultDetail: "Pele mais calma", reaction: "Leve ardência",
            nextVisitReminder: words.contains("reminder") ? "Testar LED azul" : nil
        )
        var found = [before]
        if words.contains("today") {
            found.append(TreatmentRecord(
                id: todayRecord, clientID: marina, serviceID: service.id, serviceName: service.name,
                createdAt: now.addingTimeInterval(-600), performedAt: now.addingTimeInterval(-600), result: .good,
                technique: "Limpeza de pele profunda, Extração", productsUsed: ["Ácido mandélico", "Niacinamida"],
                resultDetail: "Pele mais calma", reaction: "Leve ardência"
            ))
        }
        if words.contains("draft") {
            found.append(draft(service: service, now: now))
        }
        return found
    }

    /// What she felt is a field of hers here, as on the board: the app's own "Reaction" would add its two steps.
    private static func draft(service: Service, now: Date) -> TreatmentRecord {
        let start = now.addingTimeInterval(-80 * 60)
        return TreatmentRecord(
            id: draftRecord, clientID: marina, appointmentID: marinaVisit, serviceID: service.id,
            serviceName: service.name, createdAt: start, performedAt: start, status: .draft,
            technique: "Limpeza de pele profunda, Extração", productsUsed: ["Ácido mandélico", "Niacinamida"],
            resultDetail: "Pele mais calma",
            fieldEntries: [
                RecordFieldEntry(
                    key: feelingField, name: "Sensação relatada", kind: .text, value: "Leve ardência"
                )
            ]
        )
    }

    private static func day(_ days: Int, _ now: Date) -> Date { now.addingTimeInterval(TimeInterval(days * 86_400)) }

    private static func fixed(_ number: Int) -> UUID {
        UUID(uuidString: String(format: "B0A2D500-0000-4000-8000-%012X", number)) ?? UUID()
    }
}
#endif
