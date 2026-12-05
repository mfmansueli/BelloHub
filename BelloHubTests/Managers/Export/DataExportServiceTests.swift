//
//  DataExportServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Export all my data (7.8, D18): read from the vault, built on the device into a protected temp file, deleted when
/// the screen is done. Nothing goes anywhere else.
@MainActor
@Suite("DataExportService")
struct DataExportServiceTests {
    private func makeRepository() async throws -> any ClientRecordRepository {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        try await repository.save(ProfessionalProfile(
            displayName: "Maria Silva", businessName: "Glow", regionCode: "BR", timeZoneID: "America/Sao_Paulo",
            currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now
        ))
        let ana = makeClient(name: "Ana Costa")
        _ = try await repository.save(ana)
        _ = try await repository.save(makeClient(name: "Bia Lima"))
        try await repository.save(makeAppointment(clientID: ana.id, daysFromNow: -3))
        try await repository.save(TreatmentRecord(
            clientID: ana.id, serviceName: "Glow Facial", createdAt: TestClock.days(-3), notes: "Sentinel-RECORD"
        ))
        return repository
    }

    @Test("Prepare writes a ZIP with the spreadsheets and the PDF into a protected temp file; discard removes it")
    func prepareAndDiscard() async throws {
        let repository = try await makeRepository()
        let service = DataExportService(vault: VaultService(repository: repository), now: { TestClock.now })
        let profile = try await repository.profile()

        let file = try #require(await service.prepare(
            contents: ExportContents(), locale: Locale(identifier: "en"), profile: profile
        ))

        #expect(service.errorMessage == nil)
        #expect(file.url.lastPathComponent.hasPrefix("bellohub-export-"))
        #expect(file.url.path.hasPrefix(FileManager.default.temporaryDirectory.path), "the app's own temp folder")
        #if !targetEnvironment(simulator)
        // The simulator stores no data-protection class; a device does.
        let attributes = try FileManager.default.attributesOfItem(atPath: file.url.path)
        #expect(attributes[.protectionKey] as? FileProtectionType == .complete)
        #endif
        let archive = try Data(contentsOf: file.url)
        let text = String(bytes: archive, encoding: .isoLatin1) ?? ""
        #expect(text.contains("clients.csv") && text.contains("appointments.csv") && text.contains("records.csv"))
        #expect(text.contains("summary.pdf"))
        #expect(text.contains("Ana Costa") && text.contains("Bia Lima"))
        #expect(text.contains("Sentinel-RECORD"))
        #expect(text.contains("%PDF"), "a real PDF was rendered")
        #expect(!text.contains("photos/"), "photos were not asked for")

        service.discard()

        #expect(service.file == nil)
        #expect(!FileManager.default.fileExists(atPath: file.url.path))
        #expect(!FileManager.default.fileExists(atPath: file.url.deletingLastPathComponent().path))
    }

    @Test("Export all holds the rest of her account too: health, consents, business and the message log (PRIV-04)")
    func holdsTheWholeAccount() async throws {
        let repository = try await makeRepository()
        let ana = try #require(try await repository.allClients().first { $0.name == "Ana Costa" })
        try await repository.save(HealthForm(
            id: UUID(), clientID: ana.id, formVersion: 1, filledBy: .client, isForMinor: false, signedAt: TestClock.now,
            importedFromItemID: nil, answers: ["notes": .text("Sentinel-ANSWER")], minorName: nil
        ))
        try await repository.save(makeConsentRecord(clientID: ana.id, note: "Sentinel-CONSENT"))
        try await repository.save(PatchTest(
            id: UUID(), clientID: ana.id, testedAt: TestClock.now, observedHours: 48, product: "Sentinel-PATCH",
            area: nil, result: .noReaction, notes: nil
        ))
        try await repository.save(Incident(
            id: UUID(), clientID: ana.id, recordID: nil, occurredAt: TestClock.now, severity: .mild,
            lockedAt: TestClock.now, needsFollowUp: false, symptoms: "Sentinel-REACTION", area: nil, actionTaken: nil,
            followUp: nil
        ))
        try await repository.save(Product(name: "Sentinel-PRODUCT"))
        try await repository.save(Credential(title: "Sentinel-CREDENTIAL"))
        try await repository.save(SessionPlan(
            clientID: ana.id, name: "Legs", totalSessions: 6, intervalWeeks: 4, startDate: TestClock.days(-30),
            remindToRebook: true, notes: "Sentinel-PLAN"
        ))
        try await repository.save(MessageLog(
            id: UUID(), clientID: ana.id, channel: .whatsapp, template: "winBack", openedAt: TestClock.now
        ))
        let service = DataExportService(vault: VaultService(repository: repository), now: { TestClock.now })
        let file = try #require(await service.prepare(
            contents: ExportContents(), locale: Locale(identifier: "en"), profile: nil
        ))
        defer { service.discard() }
        let text = String(bytes: try Data(contentsOf: file.url), encoding: .isoLatin1) ?? ""
        for name in ["health_forms.csv", "consents.csv", "patch_tests.csv", "reactions.csv", "treatment_plans.csv",
                     "services.csv", "products.csv", "credentials.csv", "messages.csv"] {
            #expect(text.contains(name), "\(name) is in the archive")
        }
        for sentinel in ["Sentinel-ANSWER", "Sentinel-CONSENT", "Sentinel-PATCH", "Sentinel-REACTION",
                         "Sentinel-PRODUCT", "Sentinel-CREDENTIAL", "Sentinel-PLAN", "winBack"] {
            #expect(text.contains(sentinel), "\(sentinel) is exported")
        }
    }

    @Test("What she remembers about a client, and her own fields, are read from the vault into the archive")
    func aboutClientsIsExported() async throws {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        var ana = makeClient(id: makeID(500), name: "Ana Costa")
        ana.rememberedLines = [RememberedLine(text: "Sentinel-LINE", since: formsNow)]
        ana.fieldEntries = [makeFieldEntry(value: "Sentinel-FIELD")]
        _ = try await repository.save(ana)
        var record = makeRecord(clientID: ana.id)
        record.fieldEntries = [makeFieldEntry(name: "Skin today", value: "Sentinel-VISIT")]
        try await repository.save(record)
        _ = try await repository.save(makeSkinForm())
        var answer = makeAnswer(reviewedAnswers, clientID: ana.id)
        answer.fieldUpdates = [FormFieldUpdate(
            before: makeFieldEntry(value: "Sentinel-BEFORE"), after: makeFieldEntry(value: "Sentinel-AFTER"),
            at: formsNow
        )]
        _ = try await repository.importFormResponse(answer)
        let service = DataExportService(vault: VaultService(repository: repository), now: { formsNow })
        let file = try #require(await service.prepare(
            contents: ExportContents(), locale: Locale(identifier: "en"), profile: nil
        ))
        defer { service.discard() }
        let text = String(bytes: try Data(contentsOf: file.url), encoding: .isoLatin1) ?? ""
        for sentinel in ["Sentinel-LINE", "Sentinel-FIELD", "Sentinel-VISIT", "Sentinel-BEFORE", "Sentinel-AFTER"] {
            #expect(text.contains(sentinel), "\(sentinel) is exported")
        }
    }

    @Test("Her forms, drafts, links and answers are read from the vault into the archive")
    func formsAreExported() async throws {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        let ana = makeClient(id: makeID(500), name: "Ana Costa")
        _ = try await repository.save(ana)
        _ = try await repository.save(makeSkinForm())
        try await repository.save(CustomFormDraft(
            form: CustomForm(formID: makeID(8), title: "Sentinel-DRAFT", createdAt: formsNow), baseVersion: nil,
            updatedAt: formsNow
        ))
        try await repository.save(makeFormLink(clientID: ana.id))
        var answer = makeAnswer(reviewedAnswers, clientID: ana.id)
        answer.note = "Sentinel-NOTE"
        _ = try await repository.importFormResponse(answer)
        let service = DataExportService(vault: VaultService(repository: repository), now: { formsNow })
        let file = try #require(await service.prepare(
            contents: ExportContents(), locale: Locale(identifier: "en"), profile: nil
        ))
        defer { service.discard() }
        let text = String(bytes: try Data(contentsOf: file.url), encoding: .isoLatin1) ?? ""
        for expected in ["form_questions.csv", "Around the mouth", "Sentinel-DRAFT", "Link created", "Tight and flaky",
                         "Sentinel-NOTE"] {
            #expect(text.contains(expected), "\(expected) is exported")
        }
    }

    @Test("A second prepare replaces the first file, and the vault being unavailable gives a message")
    func replaceAndUnavailable() async throws {
        let repository = try await makeRepository()
        let service = DataExportService(vault: VaultService(repository: repository), now: { TestClock.now })
        let first = try #require(await service.prepare(contents: ExportContents(), locale: Locale(identifier: "en"),
                                                        profile: nil))
        let second = try #require(await service.prepare(contents: ExportContents(), locale: Locale(identifier: "en"),
                                                         profile: nil))
        #expect(!FileManager.default.fileExists(atPath: first.url.path))
        #expect(FileManager.default.fileExists(atPath: second.url.path))
        service.discard()

        let closed = DataExportService(vault: VaultService(repository: nil))
        let none = await closed.prepare(contents: ExportContents(), locale: Locale(identifier: "en"), profile: nil)
        #expect(none == nil)
        #expect(closed.errorMessage != nil)
    }
}
