//
//  VisitDetailViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("VisitDetailViewModel", .serialized)
struct VisitDetailViewModelTests {
    private struct World {
        let repository: any ClientRecordRepository
        let model: VisitDetailViewModel
        let client: Client
        let clock: MutableClock
    }

    private func makeWorld(
        toasts: SettingsToastProbe? = nil, _ record: (UUID) -> TreatmentRecord
    ) async throws -> World {
        let clock = MutableClock()
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository(clock: { clock.now })
        let vault = VaultService(repository: repository)
        let profile = ProfileService(vault: vault)
        let client = makeClient()
        try await repository.save(client)
        let stored = record(client.id)
        try await repository.save(stored)
        let model = VisitDetailViewModel(
            recordID: stored.id, vault: vault, profile: profile, toasts: toasts?.service ?? ToastService(),
            now: { clock.now }
        )
        await model.loadAsync()
        return World(repository: repository, model: model, client: client, clock: clock)
    }

    @Test("An open record is completed directly; a template field added later reads as an answer")
    func completeOpenRecord() async throws {
        let world = try await makeWorld { TreatmentRecord(clientID: $0, serviceName: "Glow", createdAt: TestClock.now) }
        world.model.beginCorrection(field: .standard(.reaction))
        world.model.draft?.newValue = "Slight redness"
        await world.model.saveCorrectionAsync()

        #expect(world.model.values?.value(.reaction) == "Slight redness")
        #expect(world.model.corrections.isEmpty, "an open record is edited, not corrected")
    }

    @Test("A locked record is corrected with a reason, and the original stays in the vault")
    func correctLockedRecord() async throws {
        let world = try await makeWorld {
            TreatmentRecord(clientID: $0, serviceName: "Glow", createdAt: TestClock.days(-3), aftercare: "Old")
        }
        world.model.beginCorrection(field: .standard(.aftercare))
        world.model.draft?.newValue = "New"
        await world.model.saveCorrectionAsync()
        #expect(world.model.draftProblem == .reasonMissing)

        world.model.draft?.reason = "Typo"
        await world.model.saveCorrectionAsync()

        #expect(world.model.values?.value(.aftercare) == "New")
        #expect(world.model.record?.aftercare == "Old")
        #expect(world.model.trail.contains { if case .correction = $0.kind { true } else { false } })
    }

    @Test("Linking a booking brings its service and add-ons; a service she chose on a locked record stays")
    func linkBrings() async throws {
        func booking(_ client: Client) -> Appointment {
            var booking = makeAppointment(clientID: client.id, daysFromNow: -3, serviceID: UUID(), serviceName: "Peel")
            booking.addOns = [AppointmentAddOn(addOnID: UUID(), name: "LED mask", minutes: 10)]
            return booking
        }
        let open = try await makeWorld {
            TreatmentRecord(clientID: $0, serviceID: UUID(), serviceName: "Glow", createdAt: TestClock.now)
        }
        #expect(await open.model.linkBooking(booking(open.client)))
        #expect(open.model.record?.serviceName == "Peel" && open.model.record?.addOns == ["LED mask"])

        let mine = UUID()
        let locked = try await makeWorld {
            TreatmentRecord(clientID: $0, serviceID: mine, serviceName: "Glow", createdAt: TestClock.days(-3))
        }
        #expect(await locked.model.linkBooking(booking(locked.client)))
        #expect(locked.model.record?.serviceID == mine && locked.model.record?.serviceName == "Glow")
        #expect(locked.model.record?.addOns == ["LED mask"])
    }

    @Test("A line kept from the details is said once, without a name, and Undo takes it out of About only")
    func rememberedLater() async throws {
        let probe = SettingsToastProbe()
        let world = try await makeWorld(toasts: probe) {
            TreatmentRecord(clientID: $0, serviceName: "Glow", createdAt: TestClock.days(-40), reaction: "Stinging")
        }
        let record = try #require(world.model.record)
        let noted = RememberedLines.adding(
            "Stinging", since: record.createdAt, recordID: record.id, id: UUID(), to: world.client
        )
        _ = try await world.repository.save(noted)
        world.model.remembered(nil)
        #expect(probe.current == nil)

        world.model.remembered(noted.rememberedLines?.first)
        #expect(await Wait.untilMain { probe.message == ClientRecordToast.remembered.message })
        #expect(probe.actionTitle == .undo)
        probe.tapAction()
        #expect(await Wait.untilMain { probe.message == ClientRecordToast.forgotten.message })
        #expect(try await world.repository.client(id: world.client.id)?.rememberedLines == nil)
        #expect(try await world.repository.record(id: record.id) == record)
    }

    @Test("Undo still takes the line out after she left the visit's details")
    func undoAfterLeaving() async throws {
        let probe = SettingsToastProbe()
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository(clock: { TestClock.now })
        let vault = VaultService(repository: repository)
        let record = TreatmentRecord(clientID: UUID(), serviceName: "Glow", createdAt: TestClock.days(-40))
        let client = Client(id: record.clientID, name: "Ana Costa", createdAt: TestClock.now)
        let noted = RememberedLines.adding(
            "Stinging", since: record.createdAt, recordID: record.id, id: UUID(), to: client
        )
        try await repository.save(noted)
        try await repository.save(record)
        var model: VisitDetailViewModel? = VisitDetailViewModel(
            recordID: record.id, vault: vault, profile: ProfileService(vault: vault), toasts: probe.service,
            now: { TestClock.now }
        )
        await model?.loadAsync()
        model?.remembered(noted.rememberedLines?.first)
        // The page is gone, with the only owner of its model.
        model = nil
        #expect(await Wait.untilMain { probe.message == ClientRecordToast.remembered.message })
        probe.tapAction()
        #expect(await Wait.untilMain { probe.message == ClientRecordToast.forgotten.message })
        #expect(try await repository.client(id: client.id)?.rememberedLines == nil)
    }

    @Test("An old record gets a visit day by a logged correction, never by guessing")
    func visitDayOnLockedRecord() async throws {
        let world = try await makeWorld {
            TreatmentRecord(clientID: $0, serviceName: "Glow", createdAt: TestClock.days(-30))
        }
        #expect(world.model.visitDate?.source == .writtenOnly)
        let day = TestClock.days(-32)

        #expect(world.model.visitDayProblem(day: day, reason: "") == .reasonMissing)
        #expect(world.model.visitDayProblem(day: TestClock.days(2), reason: "x") == .inFuture)
        #expect(await world.model.saveVisitDay(day, reason: "Wrote it two days late"))

        #expect(world.model.visitDate == RecordVisitDate(date: day, source: .recorded))
        #expect(world.model.record?.performedAt == nil, "the stored record is untouched")
        let mark = try #require(try await world.repository.recordMarks().first)
        #expect(mark.visitDate == day, "Home and the reminders read the corrected day too (FT-03)")
    }

    @Test("A draft's visit day is stored on the record directly")
    func visitDayOnDraft() async throws {
        let world = try await makeWorld {
            TreatmentRecord(clientID: $0, serviceName: "Glow", createdAt: TestClock.now, status: .draft)
        }
        let day = TestClock.days(-1)
        #expect(!world.model.visitDayNeedsReason)
        #expect(await world.model.saveVisitDay(day, reason: ""))

        #expect(world.model.record?.performedAt == day)
        #expect(world.model.state == .draft)
    }

    @Test("Reusing a visit starts a new one for the same client and service, with the chosen parts")
    func reuse() async throws {
        let world = try await makeWorld {
            TreatmentRecord(clientID: $0, appointmentID: UUID(), serviceName: "Glow", createdAt: TestClock.days(-9),
                            technique: "Peel")
        }
        let request = try #require(world.model.reuseRequest(parts: [.technique]))

        #expect(request.clientID == world.client.id)
        #expect(request.appointmentID == nil)
        #expect(request.recordID == nil)
        #expect(request.base == VisitReuse(recordID: world.model.recordID, parts: [.technique]))
    }
}
