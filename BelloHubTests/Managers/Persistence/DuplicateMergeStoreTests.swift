//
//  DuplicateMergeStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// D211 on a real store: merging a copy of a service or tag into the one she keeps moves everything that pointed at
/// the copy, deletes the copy, and never rewrites a treatment record.
@Suite("Merging copies in the vault", .serialized)
@MainActor
struct DuplicateMergeStoreTests {
    private let clock = MutableClock()

    private func makeRepository() throws -> SwiftDataClientRecordRepository {
        let clock = self.clock
        return SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(storage: .inMemory),
            codec: VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256))), clock: { clock.now }
        )
    }

    @Test("Visits, plans, packages, add-ons and the template follow the kept service; records keep theirs")
    func mergeService() async throws {
        let repository = try makeRepository()
        let kept = makeService(name: "Brow design")
        let extra = makeService(name: "Brow design")
        let other = makeService(name: "Lash lift")
        let package = Service(id: UUID(), name: "Brows x4", durationMinutes: 45, kind: .package,
                              package: PackageTerms(serviceID: extra.id, sessions: 4, intervalWeeks: 3))
        for service in [kept, extra, other, package] { try await repository.save(service) }
        let client = makeClient()
        _ = try await repository.save(client)
        let past = makeAppointment(clientID: client.id, daysFromNow: -10, serviceID: extra.id)
        let ahead = makeAppointment(clientID: client.id, daysFromNow: 5, status: .confirmed, serviceID: extra.id)
        let untouched = makeAppointment(clientID: client.id, daysFromNow: 6, status: .confirmed, serviceID: other.id)
        for visit in [past, ahead, untouched] { try await repository.save(visit) }
        let plan = SessionPlan(clientID: client.id, name: "Brows", serviceID: extra.id, totalSessions: 4,
                               intervalWeeks: 3, startDate: TestClock.now, remindToRebook: true)
        try await repository.save(plan)
        let addOn = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0,
                          showsWithServiceIDs: [extra.id, kept.id, other.id], showsWithCategories: nil)
        try await repository.save(addOn)
        let field = RecordFieldSetting(profession: .esthetician, key: "custom-1", customName: "Shape", isOn: true,
                                       serviceIDs: [extra.id])
        try await repository.save(RecordTemplate(fields: [field], intake: [], updatedAt: TestClock.now))
        let record = TreatmentRecord(clientID: client.id, appointmentID: past.id, serviceID: extra.id,
                                     serviceName: "Brow design", createdAt: TestClock.now, status: .draft)
        try await repository.save(record)

        try await repository.mergeService(extra.id, into: kept.id)

        let services = try await repository.services()
        #expect(Set(services.map(\.id)) == [kept.id, other.id, package.id])
        #expect(services.first { $0.id == package.id }?.package?.serviceID == kept.id)
        #expect(try await repository.appointment(id: past.id)?.serviceID == kept.id)
        #expect(try await repository.appointment(id: ahead.id)?.serviceID == kept.id)
        #expect(try await repository.appointment(id: untouched.id)?.serviceID == other.id)
        #expect(try await repository.allSessionPlans().first?.serviceID == kept.id)
        #expect(try await repository.addOns().first?.showsWithServiceIDs == [kept.id, other.id])
        #expect(try await repository.recordTemplate()?.fields.first?.serviceIDs == [kept.id])
        #expect(try await repository.record(id: record.id)?.serviceID == extra.id, "nothing clinical is rewritten")
    }

    @Test("Clients with the copy carry the kept tag once, and the copy is gone")
    func mergeTag() async throws {
        let repository = try makeRepository()
        let kept = BelloHub.Tag(id: UUID(), name: "VIP", colorToken: "rose", position: 0)
        let extra = BelloHub.Tag(id: UUID(), name: "vip", colorToken: "sage", position: 1)
        try await repository.save([kept, extra])
        var both = makeClient(name: "Ana")
        both.tagIDs = [kept.id, extra.id]
        var onlyCopy = makeClient(name: "Bia")
        onlyCopy.tagIDs = [extra.id]
        let none = makeClient(name: "Carla")
        for client in [both, onlyCopy, none] { _ = try await repository.save(client) }

        let changed = try await repository.mergeTag(extra.id, into: kept.id)

        #expect(changed == 2)
        #expect(try await repository.tags().map(\.id) == [kept.id])
        let clients = try await repository.allClients()
        #expect(clients.first { $0.id == both.id }?.tagIDs == [kept.id])
        #expect(clients.first { $0.id == onlyCopy.id }?.tagIDs == [kept.id])
        #expect(clients.first { $0.id == none.id }?.tagIDs == [])
    }
}
